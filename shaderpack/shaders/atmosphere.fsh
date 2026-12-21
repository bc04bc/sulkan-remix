#version 450
#include "shaders/common.glsl"
#include "shaders/palette.glsl"
#include "shaders/environment.glsl"
#include "shaders/ground-mist.glsl"
#include "shaders/surface-normal.glsl"
#include "shaders/surface-data.glsl"
#include "shaders/specular.glsl"
#include "shaders/held-light.glsl"
#include "shaders/include/native_shadows.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 hdr;
uniform sampler2D Scene;
uniform usampler2D Surface;
uniform sampler2D GiBleed;
uniform sampler2D GiSun;
uniform sampler2D Weather;
uniform sampler2D Depth;
uniform sampler2D HandDepth;
uniform sampler2D SkyLut;
#if CLOUD_QUALITY > 0
uniform sampler2D Clouds;
uniform sampler2D CloudDistance;
#endif
#if _SULKAN_ENABLED_AMBIENT_OCCLUSION || _SULKAN_ENABLED_SUN_SHAFTS || SHADOW_QUALITY > 0
uniform sampler2D Lighting;
#endif
#if WATER_ENABLED == 1 && WATER_REFLECTION_QUALITY > 0 && _SULKAN_ENABLED_WATER_REFLECTION_STRENGTH
#include "shaders/water-resolve.glsl"
#endif

vec3 sampleSkyLut(vec3 ray) {
    float phi = atan(ray.z, ray.x) * 0.15915494309 + 0.5;
    return texture(SkyLut, vec2(phi, clamp(ray.y, 0.0, 1.0))).rgb;
}

void main() {
    vec3 c = toLinear(texture(Scene, texCoord).rgb);
    // 使用逐像素精确差分 dFdxFine/dFdyFine，避免 2x2 Quad 粗导数在纹理上产生块状伪影
    float rawLuma = dot(c, vec3(0.299, 0.587, 0.114));
    vec2 lumaGrad = vec2(dFdxFine(rawLuma), dFdyFine(rawLuma));

    uvec2 surface = texture(Surface, texCoord).rg;
    vec2 lightL = surfaceLightLevel(surface);

    float depth = texture(Depth, texCoord).r;
    // 深度突变边缘抑制：防止方块轮廓处差分产生虚假高亮/阴影锯齿
    float depthGrad = max(abs(dFdxFine(depth)), abs(dFdyFine(depth)));
    float edgeSuppress = 1.0 - smoothstep(0.0005, 0.003, depthGrad);
    lumaGrad *= edgeSuppress;
    float handDepth = texture(HandDepth, texCoord).r;
    if (handDepth > 1e-7) {
        if (HandProjectionValid.x > 0.5 && abs(WorldTimeWeatherDimension.w) < 0.5 && CameraPositionHighAndFogType.w < 0.5) {
            vec3 position = mat3(InverseView) * viewPosition(texCoord, handDepth, InverseHandProjection);
            vec3 normal = mat3(InverseView) * depthSurfaceNormal(HandDepth, texCoord, InverseHandProjection);
            if (dot(normal, normal) > 0.5) {
                // 手持光源激活时，让手中物品的高亮部位（如火把火焰、灯笼芯）直接产生强烈的 HDR 自发光与 Bloom 光晕！
                float handEmit = smoothstep(0.35, 0.75, max(c.r, max(c.g, c.b))) * step(0.5, HeldLightPositionRadius.w);
                c += c * HeldLightColor.rgb * (handEmit * 3.2 * HELD_LIGHTING);
                c += (c + vec3(0.18)) * sulkanHeldLight(position, normal) * 0.85;
                float specular = sulkanSunSpecular(normal, normalize(-position), 0.55, 0.035);
                if (specular > 0.0) c += portLightPalette() * specular * sulkanDirectShadow(position, normal) * smoothstep(0.05, 0.65, CloudOffsetAndGameTime.z);
            }
        }
        hdr = vec4(c, 1.0); return;
    }

    bool nativeSurface = surfaceMatches(surface, depth);
    bool sky = depth <= 1e-7;
    vec3 ray = sulkanRay(texCoord);
    vec3 viewSurface = sky ? vec3(0) : viewPosition(texCoord, depth);
    vec3 position = sky ? vec3(0) : mat3(InverseView) * viewSurface;
    float distanceToScene = sky ? 60000.0 : min(length(viewSurface), 60000.0);
    bool overworld = abs(WorldTimeWeatherDimension.w) < 0.5;
    bool air = CameraPositionHighAndFogType.w < 0.5;

    // T2+Batch2: 深度平坦区与天空像素退化为单次硬件双线性上采样，仅在深度突变边缘跑 2x2 深度+法线双边滤波
#if SHADOW_QUALITY > 0
    vec4 light = vec4(1.0, 0.0, 1.0, 0.0);
#else
    vec4 light = vec4(1.0, 0.0, 1.0, 1.0);
#endif
    vec4 cloud = vec4(0.0);
#if _SULKAN_ENABLED_AMBIENT_OCCLUSION || _SULKAN_ENABLED_SUN_SHAFTS || SHADOW_QUALITY > 0 || CLOUD_QUALITY > 0
    if (sky) {
#if _SULKAN_ENABLED_SUN_SHAFTS
        light.y = texture(Lighting, texCoord).y;
#endif
#if CLOUD_QUALITY > 0
        cloud = texture(Clouds, texCoord);
#endif
    } else if (depthGrad < 0.0004) {
#if _SULKAN_ENABLED_AMBIENT_OCCLUSION || _SULKAN_ENABLED_SUN_SHAFTS || SHADOW_QUALITY > 0
        light = texture(Lighting, texCoord);
#endif
#if CLOUD_QUALITY > 0
        if (texture(CloudDistance, texCoord).r <= distanceToScene) {
            cloud = texture(Clouds, texCoord);
        }
#endif
    } else {
        vec2 size = ceil(ViewSizeAndInverse.xy * 0.5), q = texCoord * size - 0.5, f = fract(q);
        ivec2 origin = ivec2(floor(q));
        vec4 lightAcc = vec4(0.0); vec4 cloudAcc = vec4(0.0); float total = 0.0;
        float projZ2 = InverseProjection[2][3];
        float projZ3 = InverseProjection[3][3];
        float centerDenom = depth * projZ2 + projZ3;
        float centerLinZ = abs(1.0 / (abs(centerDenom) < 1e-6 ? 1e-6 : centerDenom));
        vec3 centerNorm = nativeSurface ? surfaceNormal(surface.x) : vec3(0.0);
        for (int y = 0; y < 2; y++) for (int x = 0; x < 2; x++) {
            ivec2 pixel = clamp(origin + ivec2(x, y), ivec2(0), ivec2(size) - 1);
            vec2 uv = (vec2(pixel) + 0.5) / size;
            float d = texture(Depth, uv).r;
            float sampleDenom = d * projZ2 + projZ3;
            float sampleLinZ = d <= 1e-7 ? 60000.0 : abs(1.0 / (abs(sampleDenom) < 1e-6 ? 1e-6 : sampleDenom));
            float weight = (x == 0 ? 1.0 - f.x : f.x) * (y == 0 ? 1.0 - f.y : f.y);
            float separation = abs(sampleLinZ - centerLinZ) / max(centerLinZ * 0.02, 0.3);
            weight *= 1.0 / (1.0 + separation * separation);
            if (nativeSurface) {
                uvec2 tapSurf = texture(Surface, uv).rg;
                if (surfaceMatches(tapSurf, d)) {
                    weight *= 0.25 + 0.75 * max(dot(centerNorm, surfaceNormal(tapSurf.x)), 0.0);
                }
            }
#if _SULKAN_ENABLED_AMBIENT_OCCLUSION || _SULKAN_ENABLED_SUN_SHAFTS || SHADOW_QUALITY > 0
            lightAcc += texelFetch(Lighting, pixel, 0) * weight;
#else
            lightAcc += vec4(1.0, 0.0, 1.0, 1.0) * weight;
#endif
#if CLOUD_QUALITY > 0
            vec4 sampleCloud = texelFetch(Clouds, pixel, 0);
            if (texture(CloudDistance, uv).r > distanceToScene) sampleCloud = vec4(0.0);
            cloudAcc += sampleCloud * weight;
#endif
            total += weight;
        }
        if (total > 1e-5) { light = lightAcc / total; cloud = cloudAcc / total; }
    }
#endif

    // =========================================================================
    // 延迟物理光照与材质质感引擎（Deferred Physically Based Lighting & Texturing）
    // =========================================================================
    if (!sky && nativeSurface && overworld && air) {
        vec3 albedo = c;
        vec3 normal = surfaceNormal(surface.x);
        vec3 toEye = normalize(sulkanCameraOffset() - position);
        uint matId = surfaceMaterialId(surface);
        bool isWater = (matId == 1u);
        bool isPlant = (matId >= 2u && matId <= 5u);
        bool isLeaves = (matId == 5u);
        bool isIce = (matId >= 12u && matId <= 14u);

        float daylight = sulkanDay();
        vec3 sunDirection = daylight > 0.5 ? SunDirectionAndRainBrightness.xyz : MoonDirectionAndPhase.xyz;
        float skyLight = lightL.y * lightL.y;
        // 陡峭天光衰减（与主流光影一致），拉开洞外强光与洞内深邃暗部的反差
        float skyAmbient = skyLight;

        // 1. 贴图微表面遮蔽（Micro-Occlusion）与轴向体素立体感（Voxel Axis Shading）
        float microOccl = isWater ? 1.0 : clamp(0.80 + (rawLuma - 0.35) * 0.50, 0.68, 1.18);
        float axisShade = 1.0 - 0.13 * abs(normal.x) - 0.06 * abs(normal.z) - 0.20 * max(-normal.y, 0.0);

        // 2. 屏幕空间免贴图凹凸微法线（Screen-Space Albedo Bump）：
        // 利用砖缝/木纹/矿石的明暗梯度偏转高光法线，距离超过 32 格平滑淡出防止摩尔纹！
        vec3 specNormal = normal;
        if (!isWater && !isPlant) {
            float bumpFade = (1.0 - smoothstep(8.0, 28.0, distanceToScene)) * smoothstep(0.15, 0.55, abs(dot(normal, toEye))) * MATERIAL_SHEEN;
            vec3 camRight = vec3(InverseView[0][0], InverseView[0][1], InverseView[0][2]);
            vec3 camUp    = vec3(InverseView[1][0], InverseView[1][1], InverseView[1][2]);
            vec3 bumpOffset = (camRight * lumaGrad.x + camUp * lumaGrad.y) * (1.0 * bumpFade);
            // 剥离法线方向分量，仅在切平面内扰动
            bumpOffset -= normal * dot(normal, bumpOffset);
            specNormal = normalize(normal - clamp(bumpOffset, vec3(-0.35), vec3(0.35)));
        }

        // 3. 半球天空环境光与暖色地面反弹光（6:1 太阳/天光比，保留阴影立体感）
        vec3 zenithSky = mix(vec3(0.008, 0.015, 0.036), vec3(0.22, 0.42, 0.78), daylight);
        vec3 groundBounce = portLightPalette() * vec3(0.46, 0.37, 0.25) * (0.4 + 0.6 * daylight);
        float hemiWeight = clamp(normal.y * 0.65 + 0.45, 0.0, 1.0);
        vec3 skyFill = mix(groundBounce * 0.25, zenithSky, hemiWeight) * axisShade;
        skyFill = mix(skyFill, vec3(dot(skyFill, vec3(0.299, 0.587, 0.114))), WorldTimeWeatherDimension.y * 0.65);

        // 4. 级联阴影（已迁移至半分辨率 lighting.fsh -> light.ba，全分辨率直接复用）
        float sunDot = dot(normal, sunDirection);
        float sunFacing = isPlant ? max(abs(sunDot), 0.35) : max(sunDot, 0.0);
        float shadow = light.b;
        float sunVisibility = light.a;

        vec3 lighting;
        if (isLeaves) {
            // 树叶专属：柔和包裹漫反射 + 逆光翡翠次表面散射 (Canopy SSS)
            float exposure = exp2(-3.5 * (1.0 - clamp(lightL.y, 0.0, 1.0)));
            vec3 leafSky = skyFill * 0.45 * mix(0.42, 1.0, exposure);
            float wrapFacing = clamp((sunDot + 0.45) / 1.45, 0.0, 1.0);
            vec3 direct = portLightPalette() * wrapFacing * shadow * microOccl * (1.0 - WorldTimeWeatherDimension.y * 0.65);
            
            float forwardDot = max(dot(-toEye, sunDirection), 0.0);
            float forwardScatter = forwardDot * forwardDot * forwardDot;
            float sss = (0.30 * wrapFacing + 0.70 * forwardScatter) * exposure * sunVisibility * daylight * (1.0 - WorldTimeWeatherDimension.y);
            vec3 leafGlow = pow(max(albedo, vec3(0.01)), vec3(0.75)) * portLightPalette() * (sss * 0.65);
            lighting = vec3(0.012, 0.017, 0.028) + skyAmbient * (leafSky * 0.85) + skyLight * (direct * 1.35 + leafGlow);
        } else {
            // 固体、草地与水体光照：压低天光环境光、抬高直射太阳光，拉开受光面与阴影面的层次
            float directFacing = isPlant ? sunFacing : smoothstep(-0.05, 0.95, sunFacing) * sunFacing;
            vec3 direct = portLightPalette() * directFacing * shadow * microOccl * (1.0 - WorldTimeWeatherDimension.y * 0.65);
            vec3 giFill = groundBounce * (1.0 - hemiWeight * 0.55) * smoothstep(0.10, 0.90, lightL.y) * 0.30;
            if (lightL.y > 0.08 && daylight > 0.02) {
                vec4 sunGi = texture(GiSun, texCoord);
                if (sunGi.a > 1e-4) {
                    vec3 bounceCol = sunGi.rgb / sunGi.a;
                    float bounceWeight = clamp(sunGi.a * 1.4, 0.0, 1.0) * (1.0 - shadow * 0.55) * smoothstep(0.08, 0.75, lightL.y);
                    giFill = mix(giFill, bounceCol * portLightPalette() * 0.38, bounceWeight * 0.85);
                }
            }
            lighting = vec3(0.010, 0.015, 0.028) + skyAmbient * (skyFill * 0.34 + giFill) + skyLight * (direct * 1.55);
        }

        // 晴天阴影冷色调瑞利染色（消除阴影发灰，提升通透对比度）
        float shadowContrast = (1.0 - shadow) * daylight * (1.0 - WorldTimeWeatherDimension.y);
        if (isPlant) shadowContrast *= max(sunDot, 0.25);
        lighting *= mix(vec3(1.0), vec3(0.62, 0.74, 0.94), shadowContrast * skyLight * 0.65);

        // 5. 非太阳光方向性阴影 + 彩色光源渲染 (Directional & Colored Block Lighting)
        float bl = lightL.x;
        float blockLight = bl * bl * bl * (bl * 1.8 + 0.2);

        // 结合 SSAO 深度强化角落接触阴影（避免对 8-bit 量化方块光求导产生等高线纹路）
        float blockContactShadow = mix(1.0, light.x * light.x, 0.65);

        // 基础普朗克色温（远端余烬红橙 -> 近端炽热金白） + 局部发光材质色彩注入
        vec3 torchPalette = mix(vec3(1.55, 0.26, 0.05), vec3(2.15, 1.55, 1.00), bl * bl);
        vec3 warmBlock = mix(vec3(1.0), torchPalette, clamp(LIGHT_WARMTH, 0.0, 1.5));
        if (matId >= 9u && matId <= 11u) {
            // 发光体自身及紧邻像素直接继承其贴图的纯粹色相（灵魂火把自动泛蓝光，红石泛红光！）
            vec3 chroma = albedo / max(rawLuma, 0.05);
            warmBlock = mix(warmBlock, chroma * 1.55, 0.85);
        }
        // T2+T6: 门控 GI 采样（无方块光区域直接跳过 GiBleed 纹理读取），并移除与 lighting.fsh 重复的 light.ba 溢色
        if (bl > 0.015) {
            vec4 giBleed = texture(GiBleed, texCoord);
            if (giBleed.a > 1e-4) {
                vec3 giHue = giBleed.rgb / max(max(giBleed.r, max(giBleed.g, giBleed.b)), 1e-4);
                giHue = max(giHue, vec3(0.0));
                giHue *= sqrt(giHue);
                float giStrength = clamp(giBleed.a * 4.2, 0.0, 1.0) * smoothstep(0.015, 0.20, bl);
                warmBlock = mix(warmBlock, giHue * 1.85, giStrength * 0.95);
            }
        }

        lighting += warmBlock * (blockLight * microOccl * blockContactShadow * 1.70);

        // 逆光边缘菲涅尔金边（Rim Light）：勾勒方块与树冠立体轮廓
        float rimN = 1.0 - max(dot(specNormal, toEye), 0.0);
        float rimS = max(dot(-toEye, sunDirection), 0.0);
        float rim = (rimN * rimN * rimN * rimN) * (rimS * rimS * rimS) * (1.0 - max(normal.y, 0.0));
        lighting += portLightPalette() * (rim * sunVisibility * skyLight * 0.32);

        float wet = (!isWater && !isPlant && matId < 9u)
            ? WET_SURFACES * WorldTimeWeatherDimension.y * smoothstep(0.88, 1.0, lightL.y) * smoothstep(0.0, 0.7, normal.y)
            : 0.0;
        float materialWeight = (matId >= 6u && matId <= 8u) ? MATERIAL_SHEEN : 0.0;
        float microRough = clamp(1.0 - (rawLuma - 0.35) * 0.75, 0.70, 1.30);
        float roughness = isWater ? 0.14 : (isIce ? 0.28 * microRough : mix(0.66, matId == 6u ? 0.20 : (matId == 8u ? 0.58 : 0.38), materialWeight) * microRough);
        if (!isWater) roughness = clamp(roughness + smoothstep(12.0, 64.0, distanceToScene) * 0.22, 0.14, 0.95);

        // 调用带 4-Step 屏幕空间动态遮挡阴影与高光的升级版手持光源（传入真实材质粗糙度）
        vec3 heldLight = sulkanHeldLightAdvanced(position, specNormal, toEye, mix(roughness, 0.20, wet), Depth);
        c = albedo * (lighting + heldLight);

        float nearSource = smoothstep(0.65, 1.0, lightL.x);
        c += warmBlock * (nearSource * nearSource * 0.05 * clamp(LIGHT_WARMTH, 0.0, 1.5));

        // 6. PBR 微表面高光、金属环境反射与水体波光
        if (isWater) {
            // 水体太阳波光高光（Glints）
            if (sunVisibility > 0.01) {
                c += portLightPalette() * sulkanSunSpecular(normal, toEye, 0.14, 0.025) * sunVisibility * skyLight;
            }
            // 洞穴/室内局部光源水面波光与菲涅尔光泽（让无阳光积水也有明显的波纹反光特征）
            float wNv = 1.0 - max(dot(normal, toEye), 0.0);
            float wNv2 = wNv * wNv;
            float wFresnel = 0.04 + 0.96 * (wNv2 * wNv2);
            float localGlint = pow(clamp(max(dot(reflect(-toEye, normal), vec3(0.0, 1.0, 0.0)), 0.0) * 0.65 + (1.0 - abs(normal.y - 1.0) * 4.0) * 0.35, 0.0, 1.0), 8.0);
            float rippleSparkle = smoothstep(0.02, 0.14, length(normal.xz));
            vec3 waterEnvLight = warmBlock * (blockLight * 0.45) + heldLight * 1.25;
            c += waterEnvLight * (wFresnel * (0.28 + 0.72 * localGlint) * (0.45 + 0.55 * rippleSparkle));
        } else if (!isPlant) {
            c *= (1.0 - 0.22 * wet);
            float reflectance = mix(0.038, 0.22, matId == 6u ? materialWeight : 0.0);
            if (isIce) { roughness = 0.28 * microRough; reflectance = 0.035; }

            if (sunVisibility > 0.01) {
                float highlight = sulkanSunSpecular(specNormal, toEye, mix(roughness, 0.20, wet), reflectance);
                // 金属高光带自身色泽（金块泛金光，铜块泛铜光）
                vec3 specTint = (matId == 6u) ? mix(vec3(1.0), albedo * 1.25, 0.60) : vec3(1.0);
                c += portLightPalette() * specTint * highlight * sunVisibility * skyLight;
            }
            float envReflect = max(wet, (matId == 6u ? 0.18 : (matId == 7u ? 0.04 : 0.0)) * materialWeight);
            if (envReflect > 0.001) {
                float nv = 1.0 - max(dot(specNormal, toEye), 0.0);
                float nv2 = nv * nv;
                float fresnel = reflectance + (1.0 - reflectance) * (nv2 * nv2 * nv);
                vec3 specTint = (matId == 6u) ? mix(vec3(1.0), albedo * 1.2, 0.65) : vec3(1.0);
                c += sampleSkyLut(reflect(-toEye, specNormal)) * specTint * envReflect * fresnel * skyLight * (1.0 - roughness * 0.5);
            }

            // 自发光方块与微光植物：保留边框材质明暗，只将最亮核心推入高 HDR 触发柔和光晕
            float emission = 0.0;
            if (matId == 9u) emission = smoothstep(0.18, 0.70, max(albedo.r, max(albedo.g, albedo.b)));
            if (matId == 10u) emission = smoothstep(0.12, 0.5, albedo.r) * 0.8;
            if (matId == 11u) emission = smoothstep(0.08, 0.4, albedo.r - max(albedo.g, albedo.b)) * 0.9;
            if (emission > 0.0) {
                float core = pow(emission, 1.8);
                vec3 emissiveColor = albedo * sqrt(max(albedo, vec3(0.01)));
                c = mix(c, emissiveColor * 1.15, clamp(core * 0.55 * EMISSIVE_ACCENTS, 0.0, 0.65));
                c += emissiveColor * (core * 2.2 * EMISSIVE_ACCENTS);
            }
        }
    }

#if WATER_ENABLED == 1 && WATER_REFLECTION_QUALITY > 0 && _SULKAN_ENABLED_WATER_REFLECTION_STRENGTH
    if (nativeSurface && surfaceReflective(surface) && air) {
        c = toLinear(resolveWaterReflection(texCoord, surface, position, sqrt(max(c, vec3(0.0)))));
    }
#endif

    // SSAO 接触阴影遮挡
    if (!sky && !(nativeSurface && surfaceTransparent(surface))) c *= light.x;

    // HDR Boost 阶梯倍增
    if (nativeSurface) {
        float boost = surfaceHdrBoost(surface);
        float luma = max(c.r, max(c.g, c.b));
        c *= mix(1.0, boost, smoothstep(0.2, 0.85, luma));
    }

    // 非地形表面（原版实体、掉落物、粒子）：补充太阳高光与升级版手持光
    if (!sky && !nativeSurface) {
        vec3 normal = normalize(mat3(InverseView) * depthSurfaceNormal(Depth, texCoord) + vec3(0, 1e-8, 0));
        if (overworld && air) {
            vec3 toEye = normalize(sulkanCameraOffset() - position);
            float specular = sulkanSunSpecular(normal, toEye, 0.55, 0.035);
            if (specular > 0.0) c += portLightPalette() * specular * sulkanDirectShadow(position, normal) * smoothstep(0.05, 0.65, CloudOffsetAndGameTime.z);
        }
        c += sqrt(max(c, vec3(0))) * sulkanHeldLight(position, normal) * 0.85;
    }

    // 大气透视、天空与丁达尔体积光
    if (overworld && air) {
        if (sky) c = sampleSkyLut(ray) + sulkanCelestials(ray);
        else {
            float distance = min(distanceToScene, 1500.0);
            float skyAccess = smoothstep(0.05, 0.65, CloudOffsetAndGameTime.z);
            if (nativeSurface) skyAccess = min(skyAccess, smoothstep(0.01, 0.5, surfaceSky(surface)));
            float fog = skyAccess > 0.002 ? sulkanGroundMist(ray, distance) * skyAccess : 0.0;
            if (nativeSurface) {
                float gbufFog = 1.0 - surfaceVisibility(surface);
                fog = max(fog, gbufFog);
            }
            if (fog > 0.002) {
                float towardSun = max(dot(ray, SunDirectionAndRainBrightness.xyz), 0.0);
                float horizon = 1.0 - smoothstep(0.0, 0.5, abs(ray.y));
                vec3 distanceTint = mix(vec3(0.88, 0.97, 1.10), vec3(1.12, 1.01, 0.88),
                    towardSun * towardSun * horizon);
                float distanceGrade = DISTANCE_COLOR * sulkanDay() * (1.0 - WorldTimeWeatherDimension.y);
                float ts2 = towardSun * towardSun;
                float mie = (ts2 * ts2 * towardSun) * (1.0 - WorldTimeWeatherDimension.y) * sulkanDay();
                vec3 mistColor = sampleSkyLut(normalize(vec3(ray.x, 0.25, ray.z))) * 0.70 + portLightPalette() * mie * 0.35;
                c = mix(c, mistColor * mix(vec3(1.0), distanceTint, distanceGrade * 0.5), fog);
            }
            // 洞穴/阴影深处轻量级空气深度雾（已关闭，便于对比无体积雾效果）
            /*
            float caveFactor = (1.0 - skyAccess) * smoothstep(16.0, 85.0, distance);
            if (caveFactor > 0.002) {
                float caveFog = (1.0 - exp(-max(distance - 16.0, 0.0) * 0.009)) * 0.16 * caveFactor;
                vec3 caveMistColor = vec3(0.010, 0.016, 0.028);
                c = mix(c, caveMistColor, caveFog);
            }
            */
        }
        c = c * (1.0 - cloud.a) + cloud.rgb;
        c += portLightPalette() * light.y * SUN_SHAFTS * 0.8;
    }

    vec4 weather = texture(Weather, texCoord);
    float weatherAlpha = clamp(weather.a, 0.0, 1.0);
    vec3 weatherColor = toLinear(weather.rgb / max(weatherAlpha, 1e-5));
    c = c * (1.0 - weatherAlpha) + weatherColor * weatherAlpha;
    hdr = vec4(max(c, vec3(0.0)), 1.0);
}
