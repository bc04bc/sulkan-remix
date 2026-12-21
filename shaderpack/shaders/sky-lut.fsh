#version 450
#include "shaders/common.glsl"
#include "shaders/environment.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 skyLut;

void main() {
    float ry = clamp(texCoord.y, 0.0, 1.0);
    float rXZ = sqrt(max(1.0 - ry * ry, 0.0));
    float phi = (texCoord.x - 0.5) * 6.28318530718;
    vec3 ray = vec3(cos(phi) * rXZ, ry, sin(phi) * rXZ);
    skyLut = vec4(sulkanSky(ray), 1.0);
}
