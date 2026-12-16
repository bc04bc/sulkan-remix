#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 gi;
uniform sampler2D Source;
void main() {
    vec2 d = 3.0 / vec2(textureSize(Source, 0));
    vec4 c = texture(Source, texCoord) * 0.20;
    c += texture(Source, texCoord + vec2( d.x,  d.y)) * 0.20;
    c += texture(Source, texCoord + vec2(-d.x,  d.y)) * 0.20;
    c += texture(Source, texCoord + vec2( d.x, -d.y)) * 0.20;
    c += texture(Source, texCoord + vec2(-d.x, -d.y)) * 0.20;
    gi = c;
}
