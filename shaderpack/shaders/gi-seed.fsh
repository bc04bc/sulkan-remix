#version 450
#include "shaders/common.glsl"
#include "shaders/surface-data.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 gi;
uniform sampler2D Scene;
uniform usampler2D Surface;
void main() {
    ivec2 size = textureSize(Surface, 0);
    ivec2 base = clamp(ivec2(texCoord * vec2(size)), ivec2(0), size - 2);
    vec3 sumColor = vec3(0.0);
    float sumWeight = 0.0;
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
            }
        }
    }
    gi = vec4(sumColor * 0.25, sumWeight * 0.25);
}
