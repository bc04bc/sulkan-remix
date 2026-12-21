#version 450
#include "shaders/common.glsl"
#include "shaders/surface-data.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 gi;
layout(location=1) out vec4 giSun;
uniform sampler2D Scene;
uniform usampler2D Surface;
uniform sampler2D Lighting;
void main() {
    ivec2 size = textureSize(Surface, 0);
    ivec2 base = clamp(ivec2(texCoord * vec2(size)), ivec2(0), size - 2);
    vec3 sumColor = vec3(0.0);
    float sumWeight = 0.0;
    vec3 sunColor = vec3(0.0);
    float sunWeight = 0.0;
    float shadow = texture(Lighting, texCoord).b;
    float day = smoothstep(-0.14, 0.12, SunDirectionAndRainBrightness.y);
    float rain = WorldTimeWeatherDimension.y;
    bool overworld = abs(WorldTimeWeatherDimension.w) < 0.5 && CameraPositionHighAndFogType.w < 0.5;
    float sunScale = (overworld && day > 0.02 && shadow > 0.25) ? (shadow * day * (1.0 - rain * 0.7)) : 0.0;
    vec3 sunDir = SunDirectionAndRainBrightness.xyz;

    for (int y = 0; y < 2; y++) {
        for (int x = 0; x < 2; x++) {
            ivec2 p = base + ivec2(x, y);
            uvec2 s = texelFetch(Surface, p, 0).rg;
            uint m = surfaceMaterialId(s);
            if (m >= 9u && m <= 11u) {
                vec3 col = toLinear(texelFetch(Scene, p, 0).rgb);
                float maxC = max(col.r, max(col.g, col.b));
                float minC = min(col.r, min(col.g, col.b));
                float sat = (maxC - minC) / max(maxC, 1e-4);
                // 过滤火把木棍等低亮度/低饱和杂色，聚焦火焰与发光核心
                float w = smoothstep(0.18, 0.55, maxC) * (0.25 + 0.75 * sat);
                sumColor += col * w;
                sumWeight += w;
            } else if (sunScale > 0.001 && m != 1u) {
                vec2 lightL = surfaceLightLevel(s);
                if (lightL.y > 0.25) {
                    vec3 n = surfaceNormal(s.x);
                    float ndl = max(dot(n, sunDir), 0.0);
                    if (ndl > 0.05) {
                        vec3 col = toLinear(texelFetch(Scene, p, 0).rgb);
                        float luma = dot(col, vec3(0.299, 0.587, 0.114));
                        float skyW = lightL.y * lightL.y;
                        float w = sunScale * ndl * skyW * smoothstep(0.02, 0.25, luma);
                        // 轻微提升色度让草地/砂岩/雪地的反弹色更通透
                        vec3 bounce = mix(vec3(luma), col, 1.25);
                        sunColor += max(bounce, vec3(0.0)) * w;
                        sunWeight += w;
                    }
                }
            }
        }
    }
    gi = vec4(sumColor * 0.25, sumWeight * 0.25);
    giSun = vec4(sunColor * 0.25, sunWeight * 0.25);
}
