// Reconstruct normals from the closest depth neighbors, never across a silhouette.
vec3 depthSurfaceNormal(sampler2D depthTexture, vec2 uv, mat4 inverseProjection) {
    ivec2 size=textureSize(depthTexture,0);
    vec2 invSize=1.0/vec2(size);
    ivec2 c=clamp(ivec2(uv*vec2(size)),ivec2(0),size-1);
    ivec2 l=max(c-ivec2(1,0),ivec2(0)), r=min(c+ivec2(1,0),size-1);
    ivec2 d=max(c-ivec2(0,1),ivec2(0)), u=min(c+ivec2(0,1),size-1);
    vec2 projScale=vec2(inverseProjection[0][0],inverseProjection[1][1]);
    vec2 projDepth=vec2(inverseProjection[2][2],inverseProjection[3][2]);
    vec2 projW=vec2(inverseProjection[2][3],inverseProjection[3][3]);
    float dc=texelFetch(depthTexture,c,0).r, dl=texelFetch(depthTexture,l,0).r, dr=texelFetch(depthTexture,r,0).r;
    float dd=texelFetch(depthTexture,d,0).r, du=texelFetch(depthTexture,u,0).r;
    vec3 p =vec3(((vec2(c)+0.5)*invSize*2.0-1.0)*projScale,dc*projDepth.x+projDepth.y)/(abs(dc*projW.x+projW.y)<1e-6?1e-6:dc*projW.x+projW.y);
    vec3 pl=vec3(((vec2(l)+0.5)*invSize*2.0-1.0)*projScale,dl*projDepth.x+projDepth.y)/(abs(dl*projW.x+projW.y)<1e-6?1e-6:dl*projW.x+projW.y);
    vec3 pr=vec3(((vec2(r)+0.5)*invSize*2.0-1.0)*projScale,dr*projDepth.x+projDepth.y)/(abs(dr*projW.x+projW.y)<1e-6?1e-6:dr*projW.x+projW.y);
    vec3 pd=vec3(((vec2(d)+0.5)*invSize*2.0-1.0)*projScale,dd*projDepth.x+projDepth.y)/(abs(dd*projW.x+projW.y)<1e-6?1e-6:dd*projW.x+projW.y);
    vec3 pu=vec3(((vec2(u)+0.5)*invSize*2.0-1.0)*projScale,du*projDepth.x+projDepth.y)/(abs(du*projW.x+projW.y)<1e-6?1e-6:du*projW.x+projW.y);
    vec3 dx=abs(pl.z-p.z)<abs(pr.z-p.z)?p-pl:pr-p;
    vec3 dy=abs(pd.z-p.z)<abs(pu.z-p.z)?p-pd:pu-p;
    vec3 n=cross(dx,dy);
    float lengthSquared=dot(n,n);
    if(lengthSquared<1e-12) return vec3(0.0);
    n*=inversesqrt(lengthSquared);
    return dot(n,-p)<0.0?-n:n;
}

vec3 depthSurfaceNormal(sampler2D depthTexture, vec2 uv) { return depthSurfaceNormal(depthTexture, uv, InverseProjection); }
