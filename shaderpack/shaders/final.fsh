#version 450
#include "shaders/common.glsl"
#include "shaders/tonemap.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Source;
#if AUTO_EXPOSURE == 1
uniform sampler2D Exposure;
#endif
#if _SULKAN_ENABLED_BLOOM_STRENGTH
uniform sampler2D Bloom;
#endif

// 快速单调 HDR 感知亮度（用于 FXAA 边缘检测与端点搜索，免除每采样 8x pow 的完整 Tonemap）
float fxaaHdrLuma(vec3 rawHdr, float expScale) {
    float l = max(dot(max(rawHdr, vec3(0.0)), vec3(0.299, 0.587, 0.114)) * expScale, 0.0);
    return sqrt(l / (1.0 + l));
}

// 将 HDR 源采样转换为 Tonemap 后的 LDR 颜色（全像素仅在中心与最终结果处最多调用 2 次）
vec3 toLdrSample(vec3 rawHdr, vec3 centerBloom, float expScale) {
    vec3 c = max(rawHdr, vec3(0.0));
#if _SULKAN_ENABLED_BLOOM_STRENGTH
    c += centerBloom * (1.0 / (1.0 + dot(c, vec3(0.299, 0.587, 0.114)) * 0.5));
#endif
    c *= expScale;
    DoCompTonemap(c);
    return clamp(c, 0.0, 1.0);
}

// FXAA 3.11 Quality（HDR 廉价单调亮度搜索 + Tonemap 后置 LDR 输出，边缘像素 Tonemap 从 ~34x 降至 <= 2x）
vec3 fxaa311Quality(vec2 uv, vec3 centerBloom, float expScale) {
    vec3 rawM = texture(Source, uv).rgb;
#if ANTIALIASING == 1
    vec2 pixel = 1.0 / vec2(textureSize(Source, 0));

    // 1. 十字 4 邻域采样并计算局部对比度（纯 HDR 廉价亮度）
    float lumaM = fxaaHdrLuma(rawM, expScale);
    float lumaN = fxaaHdrLuma(texture(Source, uv + vec2( 0.0, -pixel.y)).rgb, expScale);
    float lumaS = fxaaHdrLuma(texture(Source, uv + vec2( 0.0,  pixel.y)).rgb, expScale);
    float lumaW = fxaaHdrLuma(texture(Source, uv + vec2(-pixel.x,  0.0)).rgb, expScale);
    float lumaE = fxaaHdrLuma(texture(Source, uv + vec2( pixel.x,  0.0)).rgb, expScale);

    float rangeMin = min(lumaM, min(min(lumaN, lumaS), min(lumaW, lumaE)));
    float rangeMax = max(lumaM, max(max(lumaN, lumaS), max(lumaW, lumaE)));
    float range = rangeMax - rangeMin;

    // 更敏感的暗部/中灰边缘阈值，专治方块轮廓锯齿
    const float EDGE_THRESHOLD_MIN = 0.0312;
    const float EDGE_THRESHOLD = 0.0833;
    if (range < max(EDGE_THRESHOLD_MIN, rangeMax * EDGE_THRESHOLD)) {
        return toLdrSample(rawM, centerBloom, expScale);
    }

    // 2. 对角 4 邻域采样
    float lumaNW = fxaaHdrLuma(texture(Source, uv + vec2(-pixel.x, -pixel.y)).rgb, expScale);
    float lumaNE = fxaaHdrLuma(texture(Source, uv + vec2( pixel.x, -pixel.y)).rgb, expScale);
    float lumaSW = fxaaHdrLuma(texture(Source, uv + vec2(-pixel.x,  pixel.y)).rgb, expScale);
    float lumaSE = fxaaHdrLuma(texture(Source, uv + vec2( pixel.x,  pixel.y)).rgb, expScale);

    // 3. 亚像素抗锯齿权重（克制模糊，保留贴图细节）
    float lumaNS = lumaN + lumaS;
    float lumaWE = lumaW + lumaE;
    float lumaNWC = lumaNW + lumaSW;
    float lumaNEC = lumaNE + lumaSE;
    float lumaNWS = lumaNW + lumaNE;
    float lumaSWS = lumaSW + lumaSE;

    float subpixA = (lumaNS + lumaWE) * 2.0 + (lumaNWS + lumaSWS);
    float subpixB = clamp(abs(subpixA * (1.0 / 12.0) - lumaM) / max(range, 1e-4), 0.0, 1.0);
    float subpixC = (-2.0 * subpixB + 3.0) * subpixB * subpixB;
    const float SUBPIX_QUALITY = 0.50;
    float subpixOffset = subpixC * subpixC * SUBPIX_QUALITY;

    // 4. 判定边缘方向（水平 vs 垂直）
    float edgeH = abs(-2.0 * lumaW + lumaNWC) + abs(-2.0 * lumaM + lumaNS) * 2.0 + abs(-2.0 * lumaE + lumaNEC);
    float edgeV = abs(-2.0 * lumaN + lumaNWS) + abs(-2.0 * lumaM + lumaWE) * 2.0 + abs(-2.0 * lumaS + lumaSWS);
    bool isHorizontal = (edgeH >= edgeV);

    float luma1 = isHorizontal ? lumaN : lumaW;
    float luma2 = isHorizontal ? lumaS : lumaE;
    float gradient1 = luma1 - lumaM;
    float gradient2 = luma2 - lumaM;
    bool is1Steepest = abs(gradient1) >= abs(gradient2);
    float gradientScaled = 0.25 * max(abs(gradient1), abs(gradient2));

    float stepLength = isHorizontal ? pixel.y : pixel.x;
    float lumaLocalAvg = 0.0;
    if (is1Steepest) {
        stepLength = -stepLength;
        lumaLocalAvg = 0.5 * (luma1 + lumaM);
    } else {
        lumaLocalAvg = 0.5 * (luma2 + lumaM);
    }

    vec2 currentUv = uv;
    if (isHorizontal) {
        currentUv.y += stepLength * 0.5;
    } else {
        currentUv.x += stepLength * 0.5;
    }

    // 5. 沿边缘切线双向搜索端点（FXAA 3.11 Quality 步进序列）
    vec2 offset = isHorizontal ? vec2(pixel.x, 0.0) : vec2(0.0, pixel.y);
    vec2 uv1 = currentUv - offset;
    vec2 uv2 = currentUv + offset;

    float lumaEnd1 = fxaaHdrLuma(texture(Source, uv1).rgb, expScale) - lumaLocalAvg;
    float lumaEnd2 = fxaaHdrLuma(texture(Source, uv2).rgb, expScale) - lumaLocalAvg;
    bool reached1 = abs(lumaEnd1) >= gradientScaled;
    bool reached2 = abs(lumaEnd2) >= gradientScaled;
    bool reachedBoth = reached1 && reached2;

    if (!reached1) uv1 -= offset;
    if (!reached2) uv2 += offset;

    if (!reachedBoth) {
        const float QUALITY[11] = float[11](1.0, 1.0, 1.0, 1.0, 1.5, 2.0, 2.0, 2.0, 2.0, 4.0, 8.0);
        for (int i = 0; i < 11; i++) {
            float q = QUALITY[i];
            if (!reached1) {
                lumaEnd1 = fxaaHdrLuma(texture(Source, uv1).rgb, expScale) - lumaLocalAvg;
                reached1 = abs(lumaEnd1) >= gradientScaled;
            }
            if (!reached2) {
                lumaEnd2 = fxaaHdrLuma(texture(Source, uv2).rgb, expScale) - lumaLocalAvg;
                reached2 = abs(lumaEnd2) >= gradientScaled;
            }
            if (reached1 && reached2) break;
            if (!reached1) uv1 -= offset * q;
            if (!reached2) uv2 += offset * q;
        }
    }

    // 6. 计算到最近端点的距离与最终混合偏移
    float distance1 = isHorizontal ? (uv.x - uv1.x) : (uv.y - uv1.y);
    float distance2 = isHorizontal ? (uv2.x - uv.x) : (uv2.y - uv.y);
    bool isDirection1 = distance1 < distance2;
    float distanceFinal = min(distance1, distance2);
    float edgeThickness = distance1 + distance2;

    float pixelOffset = -distanceFinal / max(edgeThickness, 1e-6) + 0.5;
    bool isLumaCenterSmaller = lumaM < lumaLocalAvg;
    bool correctVariation = ((isDirection1 ? lumaEnd1 : lumaEnd2) < 0.0) != isLumaCenterSmaller;
    float finalOffset = correctVariation ? pixelOffset : 0.0;
    finalOffset = max(finalOffset, subpixOffset);

    vec2 finalUv = uv;
    if (isHorizontal) {
        finalUv.y += finalOffset * stepLength;
    } else {
        finalUv.x += finalOffset * stepLength;
    }

    return toLdrSample(texture(Source, finalUv).rgb, centerBloom, expScale);
#else
    return toLdrSample(rawM, centerBloom, expScale);
#endif
}

void main() {
    vec3 centerBloom = vec3(0.0);
#if _SULKAN_ENABLED_BLOOM_STRENGTH
    // T4: 将顶层 bloom-up-1 并入 final（对 bloom.u2 做 4-tap 双线性 Tent 滤波，省去 1 个 0.5x Pass 与 Barrier）
    vec2 bHalfPx = 0.5 / vec2(textureSize(Bloom, 0));
    vec3 bloomRaw = (
        texture(Bloom, texCoord + vec2(-bHalfPx.x, -bHalfPx.y)).rgb +
        texture(Bloom, texCoord + vec2( bHalfPx.x, -bHalfPx.y)).rgb +
        texture(Bloom, texCoord + vec2(-bHalfPx.x,  bHalfPx.y)).rgb +
        texture(Bloom, texCoord + vec2( bHalfPx.x,  bHalfPx.y)).rgb
    ) * 0.25;
    centerBloom = BLOOM_STRENGTH * bloomRaw;
#endif
    float expScale = 1.0;
#if AUTO_EXPOSURE == 1
    expScale = texelFetch(Exposure, ivec2(0), 0).r;
#endif
    vec3 c = fxaa311Quality(texCoord, centerBloom, expScale);
    float luminance = dot(c, vec3(0.2126, 0.7152, 0.0722));
    float day = smoothstep(-0.14, 0.12, SunDirectionAndRainBrightness.y);
    float overworld = 1.0 - step(0.5, abs(WorldTimeWeatherDimension.w));
    if (COLOR_GRADE > 0.0 && COLOR_GRADE < 0.5) {
        c = mix(vec3(luminance), c, 0.96);
    } else if (COLOR_GRADE >= 0.5) {
        DoBSLColorSaturation(c);
        if (COLOR_GRADE > 0.5) {
            float luma = dot(c, vec3(0.2126, 0.7152, 0.0722));
            float chroma = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
            c = mix(vec3(luma), c, 1.0 + 0.20 * (1.0 - clamp(chroma, 0.0, 1.0)));
            c = c + 0.12 * c * (1.0 - c) * (2.0 * c - 1.0);
            luminance = dot(c, vec3(0.2126, 0.7152, 0.0722));
        } else {
            luminance = dot(c, vec3(0.2126, 0.7152, 0.0722));
        }
    }
    luminance = clamp(luminance, 0.0, 1.0);
    float grade = COLOR_GRADE >= 0.5 ? (COLOR_GRADE > 0.5 ? 0.65 : 0.5) * overworld : 0.0;
    vec3 tone = mix(vec3(-0.025, 0.005, 0.035), vec3(0.04, 0.012, -0.025) * day,
        smoothstep(0.15, 0.8, luminance));
    c += tone * (4.0 * luminance * (1.0 - luminance)) * grade;
    float finalDither = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) - 0.5;
    color = vec4(clamp(c + finalDither / 255.0, 0.0, 1.0), 1.0);
}
