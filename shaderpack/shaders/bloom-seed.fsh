#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Source;

// Karis 加权辅助：抑制单个超亮像素（如高光噪点/火花）在金字塔 Bloom 中引发闪烁
vec3 karisSample(vec2 uv, float invWeight) {
    vec3 s = max(texture(Source, uv).rgb, vec3(0.0));
    float l = max(s.r, max(s.g, s.b));
    return s * (1.0 / (1.0 + l * invWeight));
}

float karisWeight(vec3 s) {
    return 1.0 / (1.0 + dot(s, vec3(0.299, 0.587, 0.114)));
}

void main() {
    vec2 px = 1.0 / vec2(textureSize(Source, 0));
    vec3 s0 = max(texture(Source, texCoord + vec2(-0.5, -0.5) * px).rgb, vec3(0.0));
    vec3 s1 = max(texture(Source, texCoord + vec2( 0.5, -0.5) * px).rgb, vec3(0.0));
    vec3 s2 = max(texture(Source, texCoord + vec2(-0.5,  0.5) * px).rgb, vec3(0.0));
    vec3 s3 = max(texture(Source, texCoord + vec2( 0.5,  0.5) * px).rgb, vec3(0.0));
    vec3 s4 = max(texture(Source, texCoord).rgb, vec3(0.0));

    float w0 = karisWeight(s0), w1 = karisWeight(s1);
    float w2 = karisWeight(s2), w3 = karisWeight(s3);
    float w4 = karisWeight(s4) * 2.0;
    vec3 c = (s0 * w0 + s1 * w1 + s2 * w2 + s3 * w3 + s4 * w4) / max(w0 + w1 + w2 + w3 + w4, 1e-5);

    float brightness = max(c.r, max(c.g, c.b));
    // 软阈值提取自发光高光，保持白天景物通透不泛白
    float contribution = smoothstep(0.55, 1.45, brightness);
    vec3 bloomColor = c * contribution;
    // 防核爆软封顶
    float bloomLuma = max(bloomColor.r, max(bloomColor.g, bloomColor.b));
    bloomColor *= 1.0 / (1.0 + bloomLuma * 0.4);
    color = vec4(bloomColor, 1.0);
}
