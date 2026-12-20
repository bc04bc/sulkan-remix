#version 450
#include "shaders/common.glsl"
#include "shaders/palette.glsl"
#include "shaders/environment.glsl"
#include "shaders/surface-data.glsl"
uniform sampler2D Opaque;
uniform sampler2D OpaqueDepth;
uniform sampler2D Depth;
uniform sampler2D HandDepth;
uniform sampler2D Scene;
uniform usampler2D Surface;
#include "shaders/reflections.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 reflection;

void main() {
    reflection=vec4(0);
#if WATER_ENABLED == 1 && WATER_REFLECTION_QUALITY > 0 && _SULKAN_ENABLED_WATER_REFLECTION_STRENGTH
    if(CameraPositionHighAndFogType.w>0.5) return;
    ivec2 depthSize=textureSize(Depth,0);
    // 半分辨率目标（scale: 0.5）：每个片元对应全分辨率 2x2 块，直接映射全分辨率几何与深度
    ivec2 base=ivec2(gl_FragCoord.xy)*2;
    if(base.x>=depthSize.x || base.y>=depthSize.y) return;

    ivec2 selected=base;
    uvec2 data=texelFetch(Surface,selected,0).rg;
    float nearest=0.0;
    bool valid=false;
    if(surfaceReflective(data)) {
        nearest=texelFetch(Depth,selected,0).r;
        valid=surfaceMatches(data,nearest) && texelFetch(HandDepth,selected,0).r<=1e-7;
    }
    if(!valid) {
        ivec2 offsets[3]=ivec2[3](ivec2(1,0),ivec2(0,1),ivec2(1,1));
        for(int i=0;i<3;i++) {
            ivec2 cand=min(base+offsets[i],depthSize-1);
            uvec2 s=texelFetch(Surface,cand,0).rg;
            if(!surfaceReflective(s)) continue;
            float d=texelFetch(Depth,cand,0).r;
            if(surfaceMatches(s,d) && texelFetch(HandDepth,cand,0).r<=1e-7) {
                selected=cand; nearest=d; data=s; valid=true; break;
            }
        }
        if(!valid) return;
    }

    vec2 uv=(vec2(selected)+0.5)/vec2(depthSize);
    vec3 position=mat3(InverseView)*viewPosition(uv,nearest);
    vec3 normal=surfaceNormal(data.x);
    vec3 toEye=normalize(sulkanCameraOffset()-position);
    vec3 ray=reflect(-toEye,normal);
    vec3 local=texelFetch(Scene,selected,0).rgb;
    // 掠射角极小（垂直视线）时仅保留微弱环境背景，跳过繁重的 SSR 步进
    float weight=surfaceFresnel(data,normal,toEye)*WATER_REFLECTION_STRENGTH*surfaceVisibility(data);
    if(weight<0.035) {
        reflection=sulkanReflectionBackground(position,ray,surfaceSky(data),local,false);
        return;
    }
    reflection=sulkanWaterReflection(position,normal,ray,surfaceSky(data),local);
#endif
}
