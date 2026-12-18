#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Source;

// Dual Kawase 降采样（5 次双线性采样，能量守恒，无振铃）
void main() {
    vec2 halfPx = 0.5 / vec2(textureSize(Source, 0));
    vec3 c = texture(Source, texCoord).rgb * 0.5;
    c += texture(Source, texCoord + vec2(-halfPx.x, -halfPx.y)).rgb * 0.125;
    c += texture(Source, texCoord + vec2( halfPx.x, -halfPx.y)).rgb * 0.125;
    c += texture(Source, texCoord + vec2(-halfPx.x,  halfPx.y)).rgb * 0.125;
    c += texture(Source, texCoord + vec2( halfPx.x,  halfPx.y)).rgb * 0.125;
    color = vec4(max(c, vec3(0.0)), 1.0);
}
