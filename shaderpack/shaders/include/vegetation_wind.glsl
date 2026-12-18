// Shared scene/caster wind ABI. xyz is the camera modulo 4096; w is time.
layout(std140) uniform SulkanWind { vec4 WindOriginTime; vec4 WindStrength; };
vec3 sulkanWindOffset(vec3 relative, uint packedMaterial) {
    // 已禁用全部植物/树叶摇曳，避免低分辨率阴影叠加抖动发糊
    return vec3(0);
    /*
    uint material=packedMaterial & 65535u;
    // 关闭树叶(material==5)摇曳，保留草/蕨类植物微动，避免低分辨率阴影叠加抖动发糊
    if(material<2u || material>4u) return vec3(0);
    float weight=float(packedMaterial >> 16u)/65535.0;
    vec3 p=relative+WindOriginTime.xyz;
    float t=WindOriginTime.w;
    // Integer spatial frequencies keep the wrapped world origin seamless.
    float phase=dot(p.xz,vec2(37.0,23.0))*(6.28318530718/4096.0);
    float gust=0.65+0.35*sin(t*0.47+phase*2.0);
    float sway=sin(t*1.1+phase)*gust;
    float flutter=sin(t*2.3+phase*5.0+p.y*(228.0*6.28318530718/4096.0));
    float amplitude=material==5u?0.055:0.16;
    return vec3(sway,material==5u?flutter*0.22:0.0,sway*0.45+flutter*0.2)
        *amplitude*weight*WindStrength.x;
    */
}
