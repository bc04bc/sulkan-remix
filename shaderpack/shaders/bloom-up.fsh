#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Low;
uniform sampler2D High;

// Dual Kawase 升采样 + 金字塔层级混合（8 次双线性采样，平滑指数衰减）
void main() {
    vec2 halfPx = 0.5 / vec2(textureSize(Low, 0));
    vec3 up = texture(Low, texCoord + vec2(-halfPx.x * 2.0, 0.0)).rgb * (1.0 / 12.0);
    up += texture(Low, texCoord + vec2( halfPx.x * 2.0, 0.0)).rgb * (1.0 / 12.0);
    up += texture(Low, texCoord + vec2(0.0, -halfPx.y * 2.0)).rgb * (1.0 / 12.0);
    up += texture(Low, texCoord + vec2(0.0,  halfPx.y * 2.0)).rgb * (1.0 / 12.0);
    up += texture(Low, texCoord + vec2(-halfPx.x, -halfPx.y)).rgb * (2.0 / 12.0);
    up += texture(Low, texCoord + vec2( halfPx.x, -halfPx.y)).rgb * (2.0 / 12.0);
    up += texture(Low, texCoord + vec2(-halfPx.x,  halfPx.y)).rgb * (2.0 / 12.0);
    up += texture(Low, texCoord + vec2( halfPx.x,  halfPx.y)).rgb * (2.0 / 12.0);

    vec3 high = texture(High, texCoord).rgb;
    // 归一化混合：保持总能量稳定，避免 6 级叠加导致 BLOOM_STRENGTH 过曝
    vec3 blended = mix(high, up, 0.65);
    color = vec4(max(blended, vec3(0.0)), 1.0);
}
