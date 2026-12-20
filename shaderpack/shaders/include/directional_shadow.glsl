// Shared cascaded-shadow sampling. The including shader declares the four
// SulkanShadowMap samplers and the SulkanShadowData uniform block.

#ifndef SULKAN_SHADOW_CASCADE_COUNT
#define SULKAN_SHADOW_CASCADE_COUNT 4
#endif
#ifndef SULKAN_SHADOW_FILTER_TIER
#define SULKAN_SHADOW_FILTER_TIER 3
#endif

bool sulkanCascadeActive(int cascade) {
	return CascadeParams[cascade].w > 0.5;
}

int sulkanLastCascade() {
	for (int cascade = SULKAN_SHADOW_CASCADE_COUNT - 1; cascade >= 0; --cascade) {
		if (sulkanCascadeActive(cascade)) return cascade;
	}
	return 0;
}

int sulkanSelectCascade(float cameraDistance) {
	int last = sulkanLastCascade();
	for (int cascade = 0; cascade < SULKAN_SHADOW_CASCADE_COUNT; ++cascade) {
		if (sulkanCascadeActive(cascade) && cameraDistance <= CascadeParams[cascade].z) return cascade;
	}
	return last;
}

float sulkanShadowDepth(int cascade, vec2 uv) {
	if (cascade == 0) return textureLod(SulkanShadowMap0, uv, 0.0).r;
	if (cascade == 1) return textureLod(SulkanShadowMap1, uv, 0.0).r;
	if (cascade == 2) return textureLod(SulkanShadowMap2, uv, 0.0).r;
	return textureLod(SulkanShadowMap3, uv, 0.0).r;
}

float sulkanShadowTexelDepth(int cascade, ivec2 pixel) {
	if (cascade == 0) return texelFetch(SulkanShadowMap0, pixel, 0).r;
	if (cascade == 1) return texelFetch(SulkanShadowMap1, pixel, 0).r;
	if (cascade == 2) return texelFetch(SulkanShadowMap2, pixel, 0).r;
	return texelFetch(SulkanShadowMap3, pixel, 0).r;
}

// 1. 硬件 textureGather，传入精确对齐到 2x2 中心点的 UV
vec4 sulkanShadowGather(int cascade, vec2 gatherUv) {
	if (cascade == 0) return textureGather(SulkanShadowMap0, gatherUv);
	if (cascade == 1) return textureGather(SulkanShadowMap1, gatherUv);
	if (cascade == 2) return textureGather(SulkanShadowMap2, gatherUv);
	return textureGather(SulkanShadowMap3, gatherUv);
}

#ifndef SULKAN_TERRAIN_SHADOWS_ONLY
vec4 sulkanEntityShadowGather(int cascade, vec2 uv) {
	return textureGather(SulkanEntityShadowMap0, uv);
}

vec2 sulkanEntityShadowTexel(int cascade) {
	return 1.0 / vec2(textureSize(SulkanEntityShadowMap0, 0));
}

#endif

// Steepest receiver depth slope (tan of the angle between normal and light) the plane bias
// follows. Lit faces fade in over N.L 0..0.08; below N.L 0.0047, the face term is under 1%
// and hides any cast result, so tan(acos(0.0047)) = 213 bounds every visible case. The limit
// is in world slope, not map units, so every cascade biases the same surface identically.
#define SULKAN_SHADOW_MAX_SLOPE 2.5

vec2 sulkanShadowTexel(int cascade);

vec2 sulkanReceiverDepthGradient(int cascade, vec3 normal) {
	// Derivatives are undefined after discard and divergent cascade selection.
	// Project the receiver's tangent plane instead. Cascades are orthographic,
	// so these directions give the exact depth slope without neighboring pixels.
	vec3 axis = abs(normal.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
	vec3 tangent = normalize(cross(normal, axis));
	vec3 bitangent = cross(normal, tangent);
	vec3 projectedTangent = mat3(ShadowViewProjection[cascade]) * tangent;
	vec3 projectedBitangent = mat3(ShadowViewProjection[cascade]) * bitangent;
	vec2 uvDx = projectedTangent.xy * 0.5;
	vec2 uvDy = projectedBitangent.xy * 0.5;
	float depthDx = projectedTangent.z;
	float depthDy = projectedBitangent.z;
	float determinant = uvDx.x * uvDy.y - uvDx.y * uvDy.x;
	if (abs(determinant) < 1.0e-10) return vec2(0.0);
	vec2 gradient = vec2(
		(depthDx * uvDy.y - depthDy * uvDx.y) / determinant,
		(uvDx.x * depthDy - uvDy.x * depthDx) / determinant);
	// Depth per map uv for world slope s is s * mapWidth / depthRange, mapWidth = texelWorld * size.
	float maxGradient = SULKAN_SHADOW_MAX_SLOPE * CascadeParams[cascade].x
		/ (sulkanShadowTexel(cascade).x * max(CascadeParams[cascade].w, 1.0));
	float magnitude = length(gradient);
	return magnitude > maxGradient ? gradient * (maxGradient / magnitude) : gradient;
}

vec4 sulkanGatherCompareDepths(
		vec2 uv,
		vec2 texel,
		vec2 receiverUv,
		float receiverDepth,
		vec2 depthGradient) {
	vec2 size = 1.0 / texel;
	vec2 lowerLeftUv = (floor(uv * size - 0.5) + 0.5) * texel;
	float lowerLeft = receiverDepth + dot(depthGradient, lowerLeftUv - receiverUv);
	float lowerRight = receiverDepth + dot(depthGradient, lowerLeftUv + vec2(texel.x, 0.0) - receiverUv);
	float upperLeft = receiverDepth + dot(depthGradient, lowerLeftUv + vec2(0.0, texel.y) - receiverUv);
	float upperRight = receiverDepth + dot(depthGradient, lowerLeftUv + texel - receiverUv);
	// textureGather order: upper-left, upper-right, lower-right, lower-left.
	return vec4(upperLeft, upperRight, lowerRight, lowerLeft);
}

#ifndef SULKAN_TERRAIN_SHADOWS_ONLY
float sulkanEntityBilinearVisibility(
		int cascade,
		vec2 uv,
		vec2 receiverUv,
		float receiverDepth,
		vec2 depthGradient) {
	vec2 texel = sulkanEntityShadowTexel(cascade);
	vec2 size = 1.0 / texel;
	vec2 blend = fract(uv * size - 0.5);
	vec4 depths = sulkanEntityShadowGather(cascade, uv);
	vec4 compareDepths = sulkanGatherCompareDepths(uv, texel, receiverUv, receiverDepth, depthGradient);
	vec4 visible = step(compareDepths, depths);
	float lower = mix(visible.w, visible.z, blend.x);
	float upper = mix(visible.x, visible.y, blend.x);
	return mix(lower, upper, blend.y);
}

float sulkanEntityShadowVisibility(
		int cascade,
		vec2 uv,
		float compareDepth,
		vec2 depthGradient) {
#if SULKAN_SHADOW_FILTER_TIER <= 1
		return sulkanEntityBilinearVisibility(cascade, uv, uv, compareDepth, depthGradient);
#else

	vec2 texel = sulkanEntityShadowTexel(cascade);
	float radius = SULKAN_SHADOW_FILTER_TIER < 4 ? 0.55 : 0.85;
	vec2 offset = texel * radius;
	float corners = sulkanEntityBilinearVisibility(cascade, uv + vec2(-offset.x, -offset.y), uv, compareDepth, depthGradient);
	corners += sulkanEntityBilinearVisibility(cascade, uv + vec2( offset.x, -offset.y), uv, compareDepth, depthGradient);
	corners += sulkanEntityBilinearVisibility(cascade, uv + vec2(-offset.x,  offset.y), uv, compareDepth, depthGradient);
	corners += sulkanEntityBilinearVisibility(cascade, uv + vec2( offset.x,  offset.y), uv, compareDepth, depthGradient);
	corners *= 0.25;
#if SULKAN_SHADOW_FILTER_TIER < 4
	return corners;
#else

	float center = sulkanEntityBilinearVisibility(cascade, uv, uv, compareDepth, depthGradient);
	return mix(center, corners, 0.65);
#endif
#endif
}

#endif

vec2 sulkanShadowTexel(int cascade) {
	if (cascade == 0) return 1.0 / vec2(textureSize(SulkanShadowMap0, 0));
	if (cascade == 1) return 1.0 / vec2(textureSize(SulkanShadowMap1, 0));
	if (cascade == 2) return 1.0 / vec2(textureSize(SulkanShadowMap2, 0));
	return 1.0 / vec2(textureSize(SulkanShadowMap3, 0));
}

float sulkanShadowBilinearVisibilityFlat(int cascade, vec2 uv, vec2 texel, float receiverDepth) {
	vec2 size = 1.0 / texel;
	vec2 footprint = uv * size - 0.5;
	vec2 base = floor(footprint);
	vec2 blend = footprint - base;
	vec2 gatherUv = (base + 1.0) * texel;
	vec4 depths = sulkanShadowGather(cascade, gatherUv);
	vec4 visible = step(vec4(receiverDepth), depths);
	float lower = mix(visible.w, visible.z, blend.x);
	float upper = mix(visible.x, visible.y, blend.x);
	return mix(lower, upper, blend.y);
}

float sulkanShadowBilinearVisibilityFlat(int cascade, vec2 uv, float receiverDepth) {
	return sulkanShadowBilinearVisibilityFlat(cascade, uv, sulkanShadowTexel(cascade), receiverDepth);
}

float sulkanShadowBilinearVisibility(
		int cascade,
		vec2 uv,
		vec2 receiverUv,
		float receiverDepth,
		vec2 depthGradient) {
	vec2 texel = sulkanShadowTexel(cascade);
	vec2 size = 1.0 / texel;
	vec2 footprint = uv * size - 0.5;
	vec2 base = floor(footprint);
	vec2 blend = footprint - base;
	
	// 关键修复：将 (base + 1.0) * texel 传给 textureGather，
	// 强制让硬件采样点完美落在 4 个纹素的十字交界中心，彻底消除 AMD 显卡上的错位条纹！
	vec2 gatherUv = (base + 1.0) * texel;
	vec4 depths = sulkanShadowGather(cascade, gatherUv);
	
	vec4 compareDepths = sulkanGatherCompareDepths(uv, texel, receiverUv, receiverDepth, depthGradient);
	vec4 visible = step(compareDepths, depths);
	float lower = mix(visible.w, visible.z, blend.x);
	float upper = mix(visible.x, visible.y, blend.x);
	return mix(lower, upper, blend.y);
}

float sulkanShadowPointVisibility(
		int cascade,
		vec2 uv,
		vec2 receiverUv,
		float receiverDepth,
		vec2 depthGradient) {
	vec2 texel = sulkanShadowTexel(cascade);
	vec2 sampleUv = (floor(uv / texel) + 0.5) * texel;
	float tapCompareDepth = receiverDepth + dot(depthGradient, sampleUv - receiverUv);
	return step(tapCompareDepth, sulkanShadowDepth(cascade, sampleUv));
}

float sulkanCloseTerrainVisibility(int cascade, vec2 uv, vec2 texel, float compareDepth) {
#if SULKAN_SHADOW_FILTER_TIER <= 1
	return sulkanShadowBilinearVisibilityFlat(cascade, uv, texel, compareDepth);
#else
	float angle = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) * 6.2831853;
	float ca = cos(angle), sa = sin(angle);
	mat2 rot = mat2(ca, -sa, sa, ca);

	// 1. PCSS 遮挡物深度搜索（4-Tap 旋转泊松盘）
	const vec2 poisson4[4] = vec2[4](
		vec2(-0.7071,  0.7071),
		vec2( 0.7071,  0.7071),
		vec2( 0.7071, -0.7071),
		vec2(-0.7071, -0.7071)
	);
	float searchRadius = texel.x * 3.0;
	float blockerSum = 0.0;
	float blockerCount = 0.0;
	for (int i = 0; i < 4; i++) {
		float d = sulkanShadowDepth(cascade, uv + (rot * poisson4[i]) * searchRadius);
		if (d < compareDepth) {
			blockerSum += d;
			blockerCount += 1.0;
		}
	}
	// 无遮挡直接返回受光，省去后续 PCF 采样
	if (blockerCount < 0.5) {
		return sulkanShadowBilinearVisibilityFlat(cascade, uv, texel, compareDepth);
	}

	// 2. 接触硬化半影半径（距遮挡物近则锐利，远则柔和渐变）
	float avgBlocker = blockerSum / blockerCount;
	float depthRange = max(CascadeParams[cascade].w, 1.0);
	float penumbraWorld = max(compareDepth - avgBlocker, 0.0) * depthRange * 0.06;
	float texelWorld = max(CascadeParams[cascade].x, 0.0001);
	float filterTexels = clamp(penumbraWorld / texelWorld, 0.5, 3.0);
	vec2 pcfRadius = texel * filterTexels;

	// 3. 自适应半径 4-Tap 旋转泊松 PCF（保留 hardware textureGather 对齐）
	float sum = 0.0;
	for (int i = 0; i < 4; i++) {
		sum += sulkanShadowBilinearVisibilityFlat(cascade, uv + (rot * poisson4[i]) * pcfRadius, texel, compareDepth);
	}
	return sum * 0.25;
#endif
}

vec3 sulkanShadowCoord(int cascade, vec3 position) {
	vec4 clip = ShadowViewProjection[cascade] * vec4(position, 1.0);
	return vec3(clip.xy / max(abs(clip.w), 0.000001) * 0.5 + 0.5, clip.z / max(abs(clip.w), 0.000001));
}

float sulkanShadowNormalOffset(int cascade, vec3 normal) {
	float facing = clamp(dot(normal, LightDirection.xyz), 0.0, 1.0);
	float texelWorldSize = max(CascadeParams[cascade].x, 0.0001);
	// 增大沿法线方向的推离距离（从 0.08~0.20 提升到 0.25~0.65），彻底让接收面脱离自阴影条纹区
	return clamp(texelWorldSize * mix(0.25, 0.65, 1.0 - facing), 0.005, 0.12);
}

float sulkanCascadeSample(int cascade, vec3 position, vec3 normal, bool grassReceiver) {
	float texelWorldSize = max(CascadeParams[cascade].x, 0.0001);
	// 同时加大沿光线方向的推离（从 0.08 提升到 0.22）
	vec3 offsetPos = position
		+ normal * sulkanShadowNormalOffset(cascade, normal)
		+ LightDirection.xyz * (texelWorldSize * 0.22);
	vec3 coord = sulkanShadowCoord(cascade, offsetPos);
	vec2 texel = sulkanShadowTexel(cascade);
	vec2 guard = texel * 1.5;
	if (coord.x <= guard.x || coord.x >= 1.0 - guard.x
			|| coord.y <= guard.y || coord.y >= 1.0 - guard.y
			|| coord.z <= 0.0 || coord.z >= 1.0) return -1.0;

	float facing = clamp(abs(dot(normal, normalize(LightDirection.xyz))), 0.0, 1.0);
	float slope = min(sqrt(max(1.0 - facing * facing, 0.0)) / max(facing, 0.15), 4.0);
	
	// 关键修复：因为省略了切平面梯度 depthGradient，这里将斜率深度偏置放大，
	// 足够覆盖 2x2 双线性插值跨度内的斜率高度差，0 矩阵计算即可完全消除条纹！
	float precisionBias = (0.0035 + texelWorldSize * (0.15 + 0.18 * slope)) / max(CascadeParams[cascade].w, 1.0);
	float compareDepth = coord.z - precisionBias;

	float visible;
	if (grassReceiver) {
		float allowance = clamp(texelWorldSize * (0.65 + 0.7 * slope), 0.015, 0.16);
		float grassDepth = compareDepth - allowance / max(CascadeParams[cascade].w, 1.0);
		visible = sulkanShadowBilinearVisibilityFlat(cascade, coord.xy, texel, grassDepth);
	} else if (cascade > 0) {
		visible = sulkanShadowBilinearVisibilityFlat(cascade, coord.xy, texel, compareDepth);
	} else {
		visible = sulkanCloseTerrainVisibility(cascade, coord.xy, texel, compareDepth);
	}
	return visible;
}

float sulkanCascadeVisibility(int cascade, vec3 position, vec3 normal, bool grassReceiver) {
	float visible = sulkanCascadeSample(cascade, position, normal, grassReceiver);
	return visible < 0.0 ? 1.0 : visible;
}

float sulkanCascadeVisibility(int cascade, vec3 position, vec3 normal) {
    return sulkanCascadeVisibility(cascade,position,normal,false);
}

float sulkanCastShadowVisibility(vec3 position, vec3 normal, bool grassReceiver) {
	float cameraDistance = length(position);
	int last = sulkanLastCascade();
	int current = last;
	for (int cascade = 0; cascade < SULKAN_SHADOW_CASCADE_COUNT; ++cascade) {
		if (sulkanCascadeActive(cascade) && cameraDistance <= CascadeParams[cascade].z) { current = cascade; break; }
	}
	if (cameraDistance >= CascadeParams[last].z) return 1.0;
	float currentVisibility = sulkanCascadeSample(current, position, normal, grassReceiver);
	// A cascade refreshed on an earlier frame can miss the edge of the current view until the
	// loader's coverage test redraws it. Coarser maps span more area, so try them before lit.
	while (currentVisibility < 0.0 && current < last) {
		current++;
		currentVisibility = sulkanCascadeSample(current, position, normal, grassReceiver);
	}
	if (currentVisibility < 0.0) return 1.0;

	if (current == last) {
		float fadeStart = CascadeParams[last].z * 0.92;
		float coverage = 1.0 - smoothstep(fadeStart, CascadeParams[last].z, cameraDistance);
		return mix(1.0, currentVisibility, coverage);
	}
	// 级联交界处平滑过渡（外侧 12% 区域混合下一级联，缓解走动时阴影突然跳变）
	float cascadeEnd = CascadeParams[current].z;
	float blendStart = mix(CascadeParams[current].y, cascadeEnd, 0.88);
	if (cameraDistance > blendStart && current < last) {
		float nextVisibility = sulkanCascadeSample(current + 1, position, normal, grassReceiver);
		if (nextVisibility >= 0.0) {
			float t = smoothstep(blendStart, cascadeEnd, cameraDistance);
			return mix(currentVisibility, nextVisibility, t);
		}
	}
	return currentVisibility;
}

float sulkanCastShadowVisibility(vec3 position, vec3 normal) {
    return sulkanCastShadowVisibility(position,normal,false);
}

float sulkanDirectionalVisibility(vec3 position, vec3 normal) {
	float normalLight = dot(normal, LightDirection.xyz);
	if (normalLight <= 0.0) return ShadowParams.z;
	float faceLit = smoothstep(0.0, 0.08, normalLight);
	float faceVisibility = mix(ShadowParams.z, 1.0, faceLit);
	float castVisibility = mix(ShadowParams.z, 1.0, sulkanCastShadowVisibility(position, normal));
	return min(faceVisibility, castVisibility);
}
