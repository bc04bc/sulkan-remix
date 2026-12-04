#version 450
#include "shaders/common.glsl"
uniform sampler2D Meter;
layout(location=0) out vec2 reduced;
void main() {
    ivec2 base = ivec2(floor(gl_FragCoord.xy)) * ivec2(8, 6);
    vec2 sum = vec2(0.0);
    for (int y = 0; y < 6; y++) {
        for (int x = 0; x < 8; x++) {
            sum += texelFetch(Meter, base + ivec2(x, y), 0).rg;
        }
    }
    reduced = sum;
}
