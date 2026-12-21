// Sulkan Realistic sky palette, physical Rayleigh+Mie scattering, and celestial environment.
float sulkanDay() { return smoothstep(-0.14, 0.12, SunDirectionAndRainBrightness.y); }
vec3 sulkanCameraOffset() {
    vec4 eye=InverseProjection*vec4(0,0,1,0);
    return mat3(InverseView)*(eye.xyz/eye.w);
}
vec3 sulkanRay(vec2 uv) { return normalize(mat3(InverseView) * (viewPosition(uv, 0.001) - viewPosition(uv, 0.9))); }

// Rayleigh + Henyey-Greenstein Mie 物理大气散射（零 LUT 额外开销）
float sulkanRayleighPhase(float cosTheta) {
    return 0.05968310366 * (1.0 + cosTheta * cosTheta);
}

float sulkanMiePhase(float cosTheta, float g) {
    float g2 = g * g;
    float denom = max(1.0 + g2 - 2.0 * g * cosTheta, 1e-4);
    return 0.07957747154 * ((1.0 - g2) / (denom * sqrt(denom)));
}

vec3 sulkanSky(vec3 ray) {
    vec3 sunDir = normalize(SunDirectionAndRainBrightness.xyz + vec3(0.0, 1e-6, 0.0));
    float sunY = sunDir.y;
    float day = sulkanDay();
    float rain = WorldTimeWeatherDimension.y;
    float cosTheta = dot(ray, sunDir);
    float rayY = max(ray.y, 0.0);

    // 波长相关的瑞利散射系数与米氏气溶胶散射系数（归一化至游戏亮度空间）
    const vec3 betaR = vec3(0.16, 0.39, 0.96);
    const vec3 betaM = vec3(0.24, 0.22, 0.20);
    // 太阳光穿透大气路径的光学厚度与消光色温（正午清澈，日出日落自然泛橙红）
    float sunAirMass = 1.0 / max(sunY + 0.14 * pow(max(sunY + 0.12, 0.001), -0.45), 0.10);
    sunAirMass = min(sunAirMass, 11.0);
    vec3 sunTransmittance = exp(-betaR * (sunAirMass * 0.28) - vec3(0.04, 0.08, 0.02) * (sunAirMass * 0.25));

    // 视线方向大气光学厚度（地平线厚重、天顶通透）
    float viewAirMass = 1.0 / max(rayY + 0.12, 0.08);
    float viewDepth = 1.0 - exp(-viewAirMass * 0.26);
    float zenithFade = smoothstep(-0.08, 0.35, rayY);

    // 瑞利散射（天顶深蓝 + 地平线天青）与米氏前向散射（太阳周围光晕与霞光）
    float phaseR = sulkanRayleighPhase(cosTheta);
    float phaseM = sulkanMiePhase(cosTheta, mix(0.80, 0.72, clamp(sunY * 2.0, 0.0, 1.0)));

    vec3 rayleigh = betaR * (phaseR * 4.2 + 0.34) * mix(vec3(0.22, 0.30, 0.55), vec3(1.0), clamp(sunY * 2.5 + 0.25, 0.0, 1.0));
    vec3 mie = betaM * min(phaseM, 1.8) * 1.15;

    // 合成白昼/黄昏物理天空
    vec3 daySky = (rayleigh + mie) * sunTransmittance * viewDepth * mix(0.65, 1.35, clamp(sunY * 1.8 + 0.2, 0.0, 1.0));
    // 日落/日出地平线臭氧层与多重散射暖霞补色
    float dusk = pow(clamp(1.0 - max(sunY, 0.0), 0.0, 1.0), 2.2) * smoothstep(-0.22, 0.05, sunY);
    float h = 1.0 - rayY;
    float horizonBand = h * h * h;
    daySky += vec3(1.15, 0.48, 0.20) * (dusk * horizonBand * (0.45 + 0.55 * max(cosTheta, 0.0)) * (1.0 - rain) * 0.85);

    // 轻微融合原版天空色调以兼容不同生物群系（如沙漠/恶地/雪原）
    vec3 vanillaSky = max(SkyColorAndStarBrightness.rgb, vec3(0.18, 0.24, 0.34) * day);
    daySky = mix(daySky, daySky * (vanillaSky / max(dot(vanillaSky, vec3(0.333)), 0.08)), 0.18);

    // 夜晚深邃月光瑞利天穹
    vec3 nightUp = vec3(0.008, 0.016, 0.038) * (1.0 - 0.35 * rain);
    vec3 nightHorizon = vec3(0.022, 0.036, 0.068) * (1.0 - 0.35 * rain);
    vec3 nightSky = mix(nightHorizon, nightUp, zenithFade);
    float moonDot = max(dot(ray, normalize(MoonDirectionAndPhase.xyz + vec3(0.0, 1e-6, 0.0))), 0.0);
    nightSky += vec3(0.08, 0.12, 0.22) * sulkanMiePhase(moonDot, 0.72) * 0.18 * (1.0 - rain);

    vec3 color = mix(nightSky, daySky, day);
    // 雨天均匀云层漫射灰度过渡
    vec3 wet = mix(vec3(0.025, 0.035, 0.055), vec3(0.24, 0.28, 0.34), day);
    return max(mix(color, wet, rain * 0.80), vec3(0.0));
}

float sulkanHash(vec3 p) { p=fract(p*0.1031); p+=dot(p,p.yzx+33.33); return fract((p.x+p.y)*p.z); }
vec3 sulkanCelestials(vec3 ray) {
    float rain=WorldTimeWeatherDimension.y, day=sulkanDay();
    float sun=dot(ray,SunDirectionAndRainBrightness.xyz);
    float radius=0.015*SUN_SIZE;
    float disc=smoothstep(cos(radius*1.06),cos(radius*0.94),sun);
    vec3 color=disc*mix(vec3(12.0,4.5,1.2),vec3(14.0,11.0,6.0),clamp(SunDirectionAndRainBrightness.y*2.0,0.0,1.0));
    vec3 moon=normalize(MoonDirectionAndPhase.xyz+vec3(0.0,1e-5,0.0));
    vec3 right=normalize(cross(moon,abs(moon.y)>0.95?vec3(0,0,1):vec3(0,1,0)));
    vec2 m=vec2(dot(ray,right),dot(ray,cross(right,moon)))/0.018;
    float z=sqrt(max(1.0-dot(m,m),0.0));
    float phase=MoonDirectionAndPhase.w*0.785398163;
    float moonLight=max(z*cos(phase)+m.x*sin(phase),0.0);
    float moonDisc=(1.0-smoothstep(0.94,1.0,length(m)));
    color+=vec3(0.7,0.86,1.15)*moonLight*moonDisc*step(0.0,dot(ray,moon))*1.8;
    vec3 cells=ray*420.0;
    float star=step(0.997,sulkanHash(floor(cells)))*exp(-dot(fract(cells)-0.5,fract(cells)-0.5)*24.0);
    color+=vec3(0.65,0.78,1.0)*star*4.0*(1.0-day)*smoothstep(0.0,0.25,ray.y);
    return color*(1.0-rain)*smoothstep(-0.04,0.02,ray.y);
}
