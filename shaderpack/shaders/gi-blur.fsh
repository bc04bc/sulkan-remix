#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 gi;
layout(location=1) out vec4 giSun;
uniform sampler2D Source;
uniform sampler2D SunSource;
uniform sampler2D SunPrevious;
void main() {
    vec2 invSize = 1.0 / vec2(textureSize(Source, 0));
    vec2 d1 = invSize * 2.5;
    vec2 d2 = invSize * 5.5;

    // 9-tap 双环模糊（1/8 分辨率 240x135，总像素仅 3.2 万）
    vec4 c = texture(Source, texCoord) * 0.20;
    c += (texture(Source, texCoord + vec2( d1.x,  d1.y))
        + texture(Source, texCoord + vec2(-d1.x,  d1.y))
        + texture(Source, texCoord + vec2( d1.x, -d1.y))
        + texture(Source, texCoord + vec2(-d1.x, -d1.y))) * 0.12;
    c += (texture(Source, texCoord + vec2( d2.x,  0.0))
        + texture(Source, texCoord + vec2(-d2.x,  0.0))
        + texture(Source, texCoord + vec2( 0.0,  d2.y))
        + texture(Source, texCoord + vec2( 0.0, -d2.y))) * 0.08;
    gi = c;

    vec2 sd1 = invSize * 3.5;
    vec2 sd2 = invSize * 8.0;
    vec4 s = texture(SunSource, texCoord) * 0.20;
    s += (texture(SunSource, texCoord + vec2( sd1.x,  sd1.y))
        + texture(SunSource, texCoord + vec2(-sd1.x,  sd1.y))
        + texture(SunSource, texCoord + vec2( sd1.x, -sd1.y))
        + texture(SunSource, texCoord + vec2(-sd1.x, -sd1.y))) * 0.12;
    s += (texture(SunSource, texCoord + vec2( sd2.x,  0.0))
        + texture(SunSource, texCoord + vec2(-sd2.x,  0.0))
        + texture(SunSource, texCoord + vec2( 0.0,  sd2.y))
        + texture(SunSource, texCoord + vec2( 0.0, -sd2.y))) * 0.08;

    vec4 prev = texture(SunPrevious, texCoord);
    bool valid = !any(isnan(prev)) && !any(isinf(prev)) && prev.a >= 0.0;
    giSun = valid ? mix(s, prev, 0.78) : s;
}
