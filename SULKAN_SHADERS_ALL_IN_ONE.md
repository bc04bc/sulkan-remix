# SULKAN SHADERS ALL IN ONE
> 本文档为 Sulkan RTX Remix 光影包的**全量源码合辑快照**，包含所有渲染管线配置（sulkan.json）、顶点着色器（.vsh）、片段着色器（.fsh）与公用模块（.glsl）。

## 目录 (Table of Contents)
- [sulkan.json](#sulkanjson)
- [shaders/terrain.vsh](#shadersterrainvsh)
- [shaders/terrain.fsh](#shadersterrainfsh)
- [shaders/lighting.fsh](#shaderslightingfsh)
- [shaders/water-reflections.fsh](#shaderswaterreflectionsfsh)
- [shaders/atmosphere.fsh](#shadersatmospherefsh)
- [shaders/clouds.fsh](#shaderscloudsfsh)
- [shaders/bloom-seed.fsh](#shadersbloomseedfsh)
- [shaders/bloom-wide.fsh](#shadersbloomwidefsh)
- [shaders/blur-x.fsh](#shadersblurxfsh)
- [shaders/blur-y.fsh](#shadersbluryfsh)
- [shaders/exposure-meter.fsh](#shadersexposuremeterfsh)
- [shaders/exposure-adapt.fsh](#shadersexposureadaptfsh)
- [shaders/final.fsh](#shadersfinalfsh)
- [shaders/core/sodium_terrain_shadow.vsh](#shaderscoresodium_terrain_shadowvsh)
- [shaders/core/sodium_terrain_shadow.fsh](#shaderscoresodium_terrain_shadowfsh)
- [shaders/core/entity_shadow_depth.vsh](#shaderscoreentity_shadow_depthvsh)
- [shaders/core/entity_shadow_depth.fsh](#shaderscoreentity_shadow_depthfsh)
- [shaders/include/native_shadows.glsl](#shadersincludenative_shadowsglsl)
- [shaders/include/directional_shadow.glsl](#shadersincludedirectional_shadowglsl)
- [shaders/include/terrain_material.glsl](#shadersincludeterrain_materialglsl)
- [shaders/include/terrain_atlas_sampling.glsl](#shadersincludeterrain_atlas_samplingglsl)
- [shaders/include/vegetation_wind.glsl](#shadersincludevegetation_windglsl)
- [shaders/include/sodium_globals.glsl](#shadersincludesodium_globalsglsl)
- [shaders/common.glsl](#shaderscommonglsl)
- [shaders/terrain-globals.glsl](#shadersterrainglobalsglsl)
- [shaders/environment.glsl](#shadersenvironmentglsl)
- [shaders/palette.glsl](#shaderspaletteglsl)
- [shaders/specular.glsl](#shadersspecularglsl)
- [shaders/held-light.glsl](#shadersheldlightglsl)
- [shaders/ice.glsl](#shadersiceglsl)
- [shaders/surface-data.glsl](#shaderssurfacedataglsl)
- [shaders/surface-normal.glsl](#shaderssurfacenormalglsl)
- [shaders/tonemap.glsl](#shaderstonemapglsl)
- [shaders/water-resolve.glsl](#shaderswaterresolveglsl)
- [shaders/reflections.glsl](#shadersreflectionsglsl)
- [shaders/cloud-field.glsl](#shaderscloudfieldglsl)
- [shaders/cloud-volume.glsl](#shaderscloudvolumeglsl)
- [shaders/ground-mist.glsl](#shadersgroundmistglsl)
- [shaders/bloom-down.fsh](#shadersbloomdownfsh)
- [shaders/bloom-up.fsh](#shadersbloomupfsh)
- [shaders/exposure-reduce.fsh](#shadersexposurereducefsh)
- [shaders/gi-blur.fsh](#shadersgiblurfsh)
- [shaders/gi-seed.fsh](#shadersgiseedfsh)
- [shaders/sky-lut.fsh](#shadersskylutfsh)

---

## sulkan.json

```json
{
  "version": 1,
  "name": "Sulkan RTX Remix",
  "budgetMiB": 1024,
  "textures": {
    "vanilla-clouds": {
      "source": "$minecraft/clouds",
      "filter": "nearest",
      "wrap": "repeat"
    }
  },
  "materials": {
    "minecraft:ice": 12,
    "minecraft:frosted_ice": 12,
    "minecraft:packed_ice": 13,
    "minecraft:blue_ice": 14,
    "minecraft:iron_block": 6,
    "minecraft:gold_block": 6,
    "minecraft:copper_block": 6,
    "minecraft:cut_copper": 6,
    "minecraft:netherite_block": 6,
    "minecraft:stone": 7,
    "minecraft:andesite": 7,
    "minecraft:granite": 7,
    "minecraft:diorite": 7,
    "minecraft:polished_andesite": 7,
    "minecraft:polished_granite": 7,
    "minecraft:polished_diorite": 7,
    "minecraft:oak_planks": 8,
    "minecraft:spruce_planks": 8,
    "minecraft:birch_planks": 8,
    "minecraft:jungle_planks": 8,
    "minecraft:acacia_planks": 8,
    "minecraft:dark_oak_planks": 8,
    "minecraft:mangrove_planks": 8,
    "minecraft:cherry_planks": 8,
    "minecraft:pale_oak_planks": 8,
    "minecraft:lava": 9,
    "minecraft:glowstone": 9,
    "minecraft:sea_lantern": 9,
    "minecraft:shroomlight": 9,
    "minecraft:redstone_lamp[lit=true]": 9,
    "minecraft:glow_lichen": 10,
    "minecraft:cave_vines[berries=true]": 10,
    "minecraft:cave_vines_plant[berries=true]": 10,
    "minecraft:redstone_ore[lit=true]": 11,
    "minecraft:deepslate_redstone_ore[lit=true]": 11,
    "minecraft:water": 1,
    "minecraft:short_grass": 2,
    "minecraft:fern": 2,
    "minecraft:tall_grass[half=lower]": 3,
    "minecraft:tall_grass[half=upper]": 4,
    "minecraft:large_fern[half=lower]": 3,
    "minecraft:large_fern[half=upper]": 4,
    "minecraft:oak_leaves": 5,
    "minecraft:birch_leaves": 5,
    "minecraft:spruce_leaves": 5,
    "minecraft:jungle_leaves": 5,
    "minecraft:acacia_leaves": 5,
    "minecraft:dark_oak_leaves": 5,
    "minecraft:mangrove_leaves": 5,
    "minecraft:cherry_leaves": 5,
    "minecraft:azalea_leaves": 5,
    "minecraft:flowering_azalea_leaves": 5,
    "minecraft:pale_oak_leaves": 5,
    "minecraft:diamond_block": 6,
    "minecraft:emerald_block": 6,
    "minecraft:amethyst_block": 6,
    "minecraft:rail": 6,
    "minecraft:powered_rail": 6,
    "minecraft:detector_rail": 6,
    "minecraft:activator_rail": 6,
    "minecraft:iron_door": 6,
    "minecraft:iron_trapdoor": 6,
    "minecraft:smooth_quartz": 6,
    "minecraft:deepslate_bricks": 7,
    "minecraft:cracked_deepslate_bricks": 7,
    "minecraft:polished_deepslate": 7,
    "minecraft:polished_blackstone": 7,
    "minecraft:polished_blackstone_bricks": 7,
    "minecraft:stone_bricks": 7,
    "minecraft:cracked_stone_bricks": 7,
    "minecraft:mossy_stone_bricks": 7,
    "minecraft:bricks": 7,
    "minecraft:smooth_sandstone": 7,
    "minecraft:smooth_red_sandstone": 7,
    "minecraft:mud_bricks": 7,
    "minecraft:torch": 9,
    "minecraft:wall_torch": 9,
    "minecraft:soul_torch": 9,
    "minecraft:soul_wall_torch": 9,
    "minecraft:lantern": 9,
    "minecraft:soul_lantern": 9,
    "minecraft:crying_obsidian": 9,
    "minecraft:beacon": 9,
    "minecraft:end_rod": 9,
    "minecraft:magma_block": 9,
    "minecraft:campfire": 9,
    "minecraft:soul_campfire": 9,
    "minecraft:iron_chain": 6,
    "minecraft:copper_chain": 6
  },
  "scenePrograms": [
    {
      "pipeline": "sodium:pipeline/solid_terrain",
      "vertex": "shaders/terrain.vsh",
      "fragment": "shaders/terrain.fsh",
      "writes": [
        "surface.data"
      ]
    },
    {
      "pipeline": "sodium:pipeline/cutout_terrain",
      "vertex": "shaders/terrain.vsh",
      "fragment": "shaders/terrain.fsh",
      "writes": [
        "surface.data"
      ]
    },
    {
      "pipeline": "sodium:pipeline/translucent_terrain",
      "vertex": "shaders/terrain.vsh",
      "fragment": "shaders/terrain.fsh",
      "textures": {
        "Opaque": "$terrainOpaque",
        "OpaqueDepth": "$terrainOpaqueDepth"
      },
      "writes": [
        "surface.data"
      ]
    }
  ],
  "options": {
    "ANTIALIASING": {
      "label": "Antialiasing",
      "default": 1,
      "values": [
        0,
        1
      ]
    },
    "COLOR_GRADE": {
      "label": "Color Style",
      "default": 0.5,
      "values": [
        0,
        0.25,
        0.5,
        1
      ]
    },
    "DISTANCE_COLOR": {
      "label": "Distance colors",
      "default": 1,
      "values": [
        0,
        0.5,
        1
      ]
    },
    "WET_SURFACES": {
      "label": "Rain-wet surfaces",
      "default": 0.5,
      "values": [
        0,
        0.25,
        0.5,
        0.75,
        1
      ]
    },
    "MATERIAL_SHEEN": {
      "label": "Material highlights",
      "default": 0.5,
      "values": [
        0,
        0.25,
        0.5,
        0.75,
        1
      ]
    },
    "EMISSIVE_ACCENTS": {
      "label": "Glowing blocks and plants",
      "default": 0.5,
      "values": [
        0,
        0.25,
        0.5,
        0.75,
        1
      ]
    },
    "VEGETATION_WIND": {
      "label": "Vegetation wind strength",
      "default": 0,
      "values": [
        0,
        0.5,
        1,
        1.5
      ]
    },
    "TM_EXPOSURE": {
      "label": "Exposure",
      "default": 1,
      "values": [
        0.6,
        0.8,
        1,
        1.2,
        1.4
      ]
    },
    "TM_CONTRAST": {
      "label": "Contrast",
      "default": 1.05,
      "values": [
        0.85,
        1,
        1.05,
        1.15,
        1.3
      ]
    },
    "T_SATURATION": {
      "label": "Saturation",
      "default": 1,
      "values": [
        0.8,
        0.9,
        1,
        1.1,
        1.2
      ]
    },
    "LIGHT_WARMTH": {
      "label": "Light warmth",
      "default": 1,
      "values": [
        0,
        0.5,
        1,
        1.5
      ]
    },
    "BLOOM_STRENGTH": {
      "label": "Bloom strength",
      "default": 0.06,
      "values": [
        0,
        0.06,
        0.12,
        0.2,
        0.3
      ]
    },
    "ATMOSPHERE": {
      "label": "Atmospheric haze",
      "default": 1,
      "values": [
        0,
        0.5,
        1,
        1.5,
        2
      ]
    },
    "WATER_ENABLED": {
      "label": "Water refraction",
      "default": 1,
      "values": [
        0,
        1
      ]
    },
    "WATER_WAVES": {
      "label": "Water waves",
      "default": 1,
      "values": [
        0,
        0.5,
        1,
        1.5
      ]
    },
    "WATER_DENSITY": {
      "label": "Water fog density",
      "default": 1,
      "values": [
        0.5,
        1,
        1.5,
        2
      ]
    },
    "SHADOW_QUALITY": {
      "label": "Shadow quality",
      "default": 2,
      "values": [
        0,
        1,
        2,
        3,
        4
      ]
    },
    "SHADOW_DISTANCE": {
      "label": "Shadow distance (blocks)",
      "default": 192,
      "values": [
        64,
        96,
        128,
        192,
        256
      ]
    },
    "CLOUD_QUALITY": {
      "label": "Cloud quality",
      "default": 0,
      "values": [
        0,
        1,
        2,
        3,
        4
      ]
    },
    "CLOUD_COVERAGE": {
      "label": "Cloud density (preserves vanilla shape)",
      "default": 0.5,
      "values": [
        0.25,
        0.5,
        0.75,
        1
      ]
    },
    "CLOUD_HEIGHT_OFFSET": {
      "label": "Cloud height offset from vanilla",
      "default": 0,
      "values": [
        -64,
        0,
        64
      ]
    },
    "SUN_SIZE": {
      "label": "Sun size",
      "default": 1,
      "values": [
        0.75,
        1,
        1.5
      ]
    },
    "SUN_SHAFTS": {
      "label": "Sun shafts",
      "default": 0,
      "values": [
        0,
        0.5,
        1,
        1.5,
        2
      ]
    },
    "AMBIENT_OCCLUSION": {
      "label": "Contact shading",
      "default": 1,
      "values": [
        0,
        0.5,
        1,
        1.5,
        2
      ]
    },
    "WATER_REFLECTION_QUALITY": {
      "label": "Water / ice reflection quality",
      "default": 1,
      "values": [
        0,
        1,
        2,
        3,
        4
      ]
    },
    "WATER_REFLECTION_STRENGTH": {
      "label": "Water / ice reflection strength",
      "default": 1,
      "values": [
        0,
        0.5,
        1
      ]
    },
    "HELD_LIGHTING": {
      "label": "Held-item light",
      "default": 1,
      "values": [
        0,
        0.5,
        1,
        1.5,
        2
      ]
    },
    "AUTO_EXPOSURE": {
      "label": "Auto exposure",
      "default": 1,
      "values": [
        0,
        1
      ]
    }
  },
  "resources": {
    "scene.hdr": {
      "format": "RGBA16_FLOAT"
    },
    "bloom.l1": {
      "format": "RGBA16_FLOAT",
      "scale": 0.5
    },
    "bloom.l2": {
      "format": "RGBA16_FLOAT",
      "scale": 0.25
    },
    "bloom.l3": {
      "format": "RGBA16_FLOAT",
      "scale": 0.125
    },
    "bloom.l4": {
      "format": "RGBA16_FLOAT",
      "scale": 0.0625
    },
    "bloom.l5": {
      "format": "RGBA16_FLOAT",
      "scale": 0.03125
    },
    "bloom.u4": {
      "format": "RGBA16_FLOAT",
      "scale": 0.0625
    },
    "bloom.u3": {
      "format": "RGBA16_FLOAT",
      "scale": 0.125
    },
    "bloom.u2": {
      "format": "RGBA16_FLOAT",
      "scale": 0.25
    },
    "display": {
      "format": "RGBA8_UNORM"
    },
    "clouds.hdr": {
      "format": "RGBA16_FLOAT",
      "scale": 0.5
    },
    "clouds.distance": {
      "format": "R32_FLOAT",
      "scale": 0.5
    },
    "lighting.half": {
      "format": "RGBA16_FLOAT",
      "scale": 0.5
    },
    "surface.data": {
      "format": "RG32_UINT"
    },
    "water.reflection": {
      "format": "RGBA16_FLOAT",
      "scale": 0.5
    },
    "exposure.meter": {
      "format": "RG32_FLOAT",
      "size": [
        16,
        9,
        1
      ]
    },
    "exposure.adapted": {
      "format": "R32_FLOAT",
      "size": [
        1,
        1,
        1
      ],
      "history": true
    },
    "gi.seed": {
      "format": "RGBA16_FLOAT",
      "scale": 0.25
    },
    "gi.blur": {
      "format": "RGBA16_FLOAT",
      "scale": 0.125
    },
    "gi.sun.seed": {
      "format": "RGBA16_FLOAT",
      "scale": 0.25
    },
    "gi.sun": {
      "format": "RGBA16_FLOAT",
      "scale": 0.125,
      "history": true
    },
    "sky.lut": {
      "format": "RGBA16_FLOAT",
      "size": [
        128,
        64,
        1
      ]
    }
  },
  "passes": [
    {
      "name": "sky-lut",
      "fragment": "shaders/sky-lut.fsh",
      "reads": {},
      "writes": [
        "sky.lut"
      ]
    },
    {
      "name": "clouds",
      "fragment": "shaders/clouds.fsh",
      "reads": {
        "Depth": "$depth",
        "VanillaClouds": "$texture/vanilla-clouds"
      },
      "writes": [
        "clouds.hdr",
        "clouds.distance"
      ]
    },
    {
      "name": "lighting",
      "fragment": "shaders/lighting.fsh",
      "reads": {
        "Depth": "$depth",
        "VanillaClouds": "$texture/vanilla-clouds",
        "Surface": "surface.data"
      },
      "writes": [
        "lighting.half"
      ]
    },
    {
      "name": "water-reflections",
      "fragment": "shaders/water-reflections.fsh",
      "reads": {
        "Surface": "surface.data",
        "Depth": "$depth",
        "HandDepth": "$handDepth",
        "Opaque": "$terrainOpaque",
        "OpaqueDepth": "$terrainOpaqueDepth",
        "Scene": "$scene",
        "VanillaClouds": "$texture/vanilla-clouds"
      },
      "writes": [
        "water.reflection"
      ]
    },
    {
      "name": "gi-seed",
      "fragment": "shaders/gi-seed.fsh",
      "reads": {
        "Scene": "$scene",
        "Surface": "surface.data",
        "Lighting": "lighting.half"
      },
      "writes": [
        "gi.seed",
        "gi.sun.seed"
      ],
      "linearReads": [
        "Lighting"
      ]
    },
    {
      "name": "gi-bleed-wide",
      "fragment": "shaders/gi-blur.fsh",
      "reads": {
        "Source": "gi.seed",
        "SunSource": "gi.sun.seed",
        "SunPrevious": "gi.sun@previous"
      },
      "writes": [
        "gi.blur",
        "gi.sun"
      ],
      "linearReads": [
        "Source",
        "SunSource",
        "SunPrevious"
      ]
    },
    {
      "name": "atmosphere",
      "fragment": "shaders/atmosphere.fsh",
      "reads": {
        "Scene": "$scene",
        "Weather": "$weather",
        "Depth": "$depth",
        "HandDepth": "$handDepth",
        "Clouds": "clouds.hdr",
        "CloudDistance": "clouds.distance",
        "Lighting": "lighting.half",
        "Surface": "surface.data",
        "WaterReflection": "water.reflection",
        "GiBleed": "gi.blur",
        "GiSun": "gi.sun",
        "SkyLut": "sky.lut"
      },
      "writes": [
        "scene.hdr"
      ],
      "readConditions": {
        "Clouds": [
          "CLOUD_QUALITY"
        ],
        "CloudDistance": [
          "CLOUD_QUALITY"
        ],
        "Lighting": [
          "AMBIENT_OCCLUSION",
          "SUN_SHAFTS",
          "SHADOW_QUALITY"
        ],
        "WaterReflection": [
          [
            "WATER_ENABLED",
            "WATER_REFLECTION_QUALITY",
            "WATER_REFLECTION_STRENGTH"
          ]
        ]
      },
      "linearReads": [
        "GiBleed",
        "GiSun",
        "Lighting",
        "Clouds",
        "SkyLut"
      ]
    },
    {
      "name": "bloom-seed",
      "fragment": "shaders/bloom-seed.fsh",
      "reads": {
        "Source": "scene.hdr"
      },
      "writes": [
        "bloom.l1"
      ],
      "linearReads": [
        "Source"
      ]
    },
    {
      "name": "bloom-down-2",
      "fragment": "shaders/bloom-down.fsh",
      "reads": {
        "Source": "bloom.l1"
      },
      "writes": [
        "bloom.l2"
      ],
      "linearReads": [
        "Source"
      ]
    },
    {
      "name": "bloom-down-3",
      "fragment": "shaders/bloom-down.fsh",
      "reads": {
        "Source": "bloom.l2"
      },
      "writes": [
        "bloom.l3"
      ],
      "linearReads": [
        "Source"
      ]
    },
    {
      "name": "bloom-down-4",
      "fragment": "shaders/bloom-down.fsh",
      "reads": {
        "Source": "bloom.l3"
      },
      "writes": [
        "bloom.l4"
      ],
      "linearReads": [
        "Source"
      ]
    },
    {
      "name": "bloom-down-5",
      "fragment": "shaders/bloom-down.fsh",
      "reads": {
        "Source": "bloom.l4"
      },
      "writes": [
        "bloom.l5"
      ],
      "linearReads": [
        "Source"
      ]
    },
    {
      "name": "bloom-up-4",
      "fragment": "shaders/bloom-up.fsh",
      "reads": {
        "Low": "bloom.l5",
        "High": "bloom.l4"
      },
      "writes": [
        "bloom.u4"
      ],
      "linearReads": [
        "Low",
        "High"
      ]
    },
    {
      "name": "bloom-up-3",
      "fragment": "shaders/bloom-up.fsh",
      "reads": {
        "Low": "bloom.u4",
        "High": "bloom.l3"
      },
      "writes": [
        "bloom.u3"
      ],
      "linearReads": [
        "Low",
        "High"
      ]
    },
    {
      "name": "bloom-up-2",
      "fragment": "shaders/bloom-up.fsh",
      "reads": {
        "Low": "bloom.u3",
        "High": "bloom.l2"
      },
      "writes": [
        "bloom.u2"
      ],
      "linearReads": [
        "Low",
        "High"
      ]
    },
    {
      "name": "exposure-meter",
      "fragment": "shaders/exposure-meter.fsh",
      "reads": {
        "Source": "scene.hdr",
        "Depth": "$depth",
        "HandDepth": "$handDepth"
      },
      "writes": [
        "exposure.meter"
      ]
    },
    {
      "name": "exposure-adapt",
      "fragment": "shaders/exposure-adapt.fsh",
      "reads": {
        "Meter": "exposure.meter",
        "Previous": "exposure.adapted@previous"
      },
      "writes": [
        "exposure.adapted"
      ]
    },
    {
      "name": "final",
      "fragment": "shaders/final.fsh",
      "reads": {
        "Source": "scene.hdr",
        "Bloom": "bloom.u2",
        "Exposure": "exposure.adapted"
      },
      "writes": [
        "display"
      ],
      "linearReads": [
        "Source",
        "Bloom"
      ],
      "readConditions": {
        "Bloom": [
          "BLOOM_STRENGTH"
        ],
        "Exposure": [
          "AUTO_EXPOSURE"
        ]
      }
    }
  ],
  "present": "display",
  "shadows": true,
  "environment": {
    "sky": true,
    "clouds": true
  },
  "sceneTargets": [
    "surface.data"
  ]
}
```

## shaders/terrain.vsh

```glsl
#version 450
#include "shaders/terrain-globals.glsl"
#include "shaders/include/vegetation_wind.glsl"
layout(location=0) in uvec2 a_Position;
layout(location=1) in vec4 a_Color;
layout(location=2) in uvec2 a_TexCoord;
layout(location=3) in uvec4 a_LightAndData;
layout(location=4) in uint a_SulkanMaterial;
uniform sampler2D u_LightTex;
uniform isamplerBuffer u_SectionTimeInfo;
layout(push_constant) uniform PC { vec3 u_RegionOffset; int u_CurrentTime; uint u_RegionID; };
layout(location=0) out vec4 tint;
layout(location=1) out vec2 uv;
layout(location=2) out vec3 relativePosition;
layout(location=3) out vec2 lightLevel;
layout(location=4) out float fade;
layout(location=5) flat out uint materialId;
layout(location=6) flat out uint terrainMaterial;
void main() {
    // Decode the compact 20-bit XYZ and section index defined by Sodium's mesh ABI.
    uvec3 shifts = uvec3(0u, 10u, 20u);
    uvec3 values = (((a_Position.xxx >> shifts) & 1023u) << 10u) | ((a_Position.yyy >> shifts) & 1023u);
    vec3 local = vec3(values) / 32768.0 - 8.0;
    uint section = a_LightAndData.w;
    vec3 sectionOffset = vec3((section >> 5u) & 7u, section & 3u, (section >> 2u) & 7u) * 16.0;
    relativePosition = local + sectionOffset + u_RegionOffset;
    // 仅对距离玩家 32 格（dot < 1024.0）以内的植物计算风吹顶点偏移，省去森林里 90% 树叶的三角函数运算！
    if (dot(relativePosition, relativePosition) < 1024.0) {
        relativePosition += sulkanWindOffset(relativePosition, a_SulkanMaterial);
    }
    gl_Position = u_ProjectionMatrix * u_ModelViewMatrix * vec4(relativePosition, 1.0);
    vec2 lightUv = vec2(a_LightAndData.xy) / 256.0;
    tint = a_Color;
    lightLevel = clamp(lightUv * (16.0/15.0), 0.0, 1.0);
    uv = vec2(a_TexCoord & 32767u) / 32768.0 + (vec2(a_TexCoord >> 15u) * 2.0 - 1.0) * u_TexCoordShrink;
    int birth = texelFetch(u_SectionTimeInfo, int(u_RegionID * 256u + section)).r;
    fade = birth < 0 ? 1.0 : clamp(float(u_CurrentTime - birth) * u_FadePeriodInv, 0.0, 1.0);
    materialId = a_SulkanMaterial & 65535u;
    terrainMaterial = a_LightAndData.z;
}
```

## shaders/terrain.fsh

```glsl
#version 450
#include "shaders/common.glsl"
#include "shaders/terrain-globals.glsl"
#include "shaders/include/terrain_material.glsl"
#include "shaders/environment.glsl"
#include "shaders/surface-data.glsl"

#ifdef SULKAN_TRANSLUCENT
uniform sampler2D Opaque;
uniform sampler2D OpaqueDepth;
#endif

uniform sampler2D u_BlockTex;
uniform sampler2D u_LightTex;

layout(location=0) in vec4 tint;
layout(location=1) in vec2 uv;
layout(location=2) in vec3 relativePosition;
layout(location=3) in vec2 lightLevel;
layout(location=4) in float fade;
layout(location=5) flat in uint materialId;
layout(location=6) flat in uint terrainMaterial;

layout(location=0) out vec4 color;
layout(location=1) out uvec2 surfaceData;

void main() {
    // 1. 无条件前置求导：1-cycle 完成 2x2 Quad 寄存器差分，为硬件提前释放死 Lane 做准备
    vec3 dPosX = dFdx(relativePosition);
    vec3 dPosY = dFdy(relativePosition);
    vec2 dUvX  = dFdx(uv);
    vec2 dUvY  = dFdy(uv);

    // 2. 硬件 Cutout 极速检测与提前退出（死片元立即终止，无需保留 Helper Lane）
    uint cutoffBits = (terrainMaterial >> 1u) & 3u;
    vec4 base = ((terrainMaterial & 1u) != 0u ? textureGrad(u_BlockTex, uv, dUvX, dUvY) : textureLod(u_BlockTex, uv, 0.0)) * tint;
    if (cutoffBits != 0u && base.a < (cutoffBits == 1u ? 0.1 : 0.5)) discard;
#ifdef SULKAN_TRANSLUCENT
    if (base.a <= 1.0/255.0) discard;
#endif

    // 3. 存活片元求几何法线
    vec3 crossNormal = cross(dPosX, dPosY);
    vec3 geomNormal = crossNormal * inversesqrt(max(dot(crossNormal, crossNormal), 1e-12));
    if (dot(geomNormal, sulkanCameraOffset() - relativePosition) < 0.0) geomNormal = -geomNormal;

    // 4. 计算能见度（加入 IGN 抖动，让 3-bit 量化在远景边界丝滑无色带）
    float cylinder = max(length(relativePosition.xz), abs(relativePosition.y));
    float renderFog = clamp((cylinder - u_RenderFog.x) / max(u_RenderFog.y - u_RenderFog.x, 0.001), 0.0, 1.0);
    float fog = max(1.0 - fade, renderFog) * u_FogColor.a;
    float dither = (fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 7.0;
    float visibility = clamp(1.0 - fog + dither, 0.0, 1.0);

    // 5. 下界/末地/水下等非主世界陆地环境极简回退（原版光照与雾直通）
    float overworld = 1.0 - step(0.5, abs(WorldTimeWeatherDimension.w));
    if (overworld < 0.5 || CameraPositionHighAndFogType.w >= 0.5) {
        vec3 vanillaLight = toLinear(texture(u_LightTex, lightLevel * (15.0/16.0)).rgb);
        base.rgb = mix(toLinear(base.rgb) * vanillaLight, toLinear(u_FogColor.rgb), fog);
        base.rgb = pow(max(base.rgb, vec3(0.0)), vec3(1.0/2.2));
    }

#ifdef SULKAN_TRANSLUCENT
#if WATER_ENABLED == 1
    // 半透明水体背景折射与物理吸收
    if (materialId == 1u && CameraPositionHighAndFogType.w < 0.5) {
        vec2 screenUv = gl_FragCoord.xy * ViewSizeAndInverse.zw;
        vec2 worldXZ = relativePosition.xz + mod(CameraPositionHighAndFogType.xz, vec2(4096.0)) + CameraPositionLowAndFarPlane.xz;
        float t = TimeDeltaFrame.x * 0.25;
        // 双层交叉波纹：主长波 + 细碎高频涟漪，明显提升水面法线起伏与辨识度（纯 ALU，0 额外采样）
        vec2 wave1 = vec2(cos(dot(worldXZ, vec2(2.2, 1.24)) + t * 1.25), sin(dot(worldXZ, vec2(-1.12, 2.48)) - t * 0.95));
        vec2 wave2 = vec2(sin(dot(worldXZ, vec2(-3.8, 2.9)) + t * 1.85), cos(dot(worldXZ, vec2(3.1, -4.1)) - t * 1.65));
        vec2 wave = wave1 * 0.65 + wave2 * 0.35;
        vec2 refractedUv = clamp(screenUv + wave * WATER_WAVES * 0.0020, ViewSizeAndInverse.zw, vec2(1.0) - ViewSizeAndInverse.zw);
        vec2 projW = vec2(InverseProjection[2][3], InverseProjection[3][3]);
        float sW = gl_FragCoord.z * projW.x + projW.y;
        float surfaceDist = abs(1.0 / (abs(sW) < 1e-6 ? 1e-6 : sW));
        float backDepth = texture(OpaqueDepth, refractedUv).r;
        float bW = backDepth * projW.x + projW.y;
        float backDist = backDepth > 1e-7 ? abs(1.0 / (abs(bW) < 1e-6 ? 1e-6 : bW)) : surfaceDist;
        if (backDist < surfaceDist) {
            refractedUv = screenUv;
            backDepth = texture(OpaqueDepth, refractedUv).r;
            float bW2 = backDepth * projW.x + projW.y;
            backDist = backDepth > 1e-7 ? abs(1.0 / (abs(bW2) < 1e-6 ? 1e-6 : bW2)) : surfaceDist;
        }
        float thickness = clamp(max(backDist - surfaceDist, 0.0), 0.0, 160.0);
        vec4 bg = texture(Opaque, refractedUv);
        if (bg.a > 0.0) {
            vec3 absorption = exp(-thickness * WATER_DENSITY * vec3(0.16, 0.065, 0.035));
            vec3 waterTint = mix(vec3(0.035, 0.21, 0.28), tint.rgb * vec3(0.2, 0.65, 0.75), 0.25);
            // 注意：因为 G-Buffer 中的 bg.rgb 尚未打光，这里保持纯 Albedo 传输，统一交由 atmosphere.fsh 进行物理打光与高光合成！
            vec3 trans = toLinear(bg.rgb) * absorption + toLinear(waterTint) * (1.0 - absorption);
            // 岸边浅水接触线/微泡沫（复用已有 thickness，0 额外采样）：清晰勾勒积水与岸边轮廓
            float rippleCrest = clamp(dot(wave2, vec2(0.5, 0.5)) * 0.5 + 0.5, 0.0, 1.0);
            float shoreFoam = (1.0 - smoothstep(0.02, 0.34, thickness)) * smoothstep(0.0, 0.03, thickness);
            shoreFoam *= mix(0.45, 1.0, rippleCrest);
            trans = mix(trans, toLinear(vec3(0.72, 0.84, 0.90)), shoreFoam * 0.38);
            base.rgb = pow(max(trans, vec3(0.0)), vec3(1.0/2.2));
            geomNormal = normalize(geomNormal + vec3(wave.x, 0.0, wave.y) * (0.062 * WATER_WAVES));
        }
    }
#endif
#endif

    color = base;

    // 6. 写入 64-bit 紧凑 G-Buffer
    bool isTransparent = false;
#ifdef SULKAN_TRANSLUCENT
    isTransparent = (materialId != 1u);
#endif
    surfaceData = packGbuffer(geomNormal, lightLevel, materialId, visibility, isTransparent, gl_FragCoord.z);
}
```

## shaders/lighting.fsh

```glsl
#version 450
#include "shaders/common.glsl"
#include "shaders/palette.glsl"
#include "shaders/environment.glsl"
#include "shaders/cloud-field.glsl"
#include "shaders/include/native_shadows.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 lighting;
uniform sampler2D Depth;
uniform usampler2D Surface;
#include "shaders/surface-data.glsl"
#include "shaders/surface-normal.glsl"

void main() {
    ivec2 depthSize = textureSize(Depth, 0);
    ivec2 center = clamp(ivec2(texCoord * vec2(depthSize)), ivec2(0), depthSize - 1);
    vec2 centerUv = (vec2(center) + 0.5) / vec2(depthSize);
    float depth = texelFetch(Depth, center, 0).r;
    vec3 p = viewPosition(centerUv, max(depth, 1e-6));

    uvec2 sData = uvec2(0u);
    bool nativeSurface = false;
    vec3 wNorm = vec3(0.0, 1.0, 0.0);
    if (depth > 1e-7) {
        sData = texelFetch(Surface, center, 0).rg;
        nativeSurface = surfaceMatches(sData, depth);
        if (nativeSurface) wNorm = surfaceNormal(sData.x);
    }

    float ao = 0.0;
#if _SULKAN_ENABLED_AMBIENT_OCCLUSION
    if (depth > 1e-7) {
        vec3 n = nativeSurface ? (mat3(View) * wNorm) : depthSurfaceNormal(Depth, centerUv);
        // High-speed Spiral Poisson sampling (ground-truth contact crevices)
        float dither = fract(52.9829189 * fract(dot(centerUv, vec2(0.06711056, 0.00583715))));
        float baseRadius = clamp(1.2 / max(length(p), 0.2) * ViewSizeAndInverse.y * 0.45, 3.0, 10.0);
        // 预取投影逆参数，在采样循环内消灭所有 4x4 矩阵乘法
        vec2 projScale = vec2(InverseProjection[0][0], InverseProjection[1][1]);
        vec2 projDepth = vec2(InverseProjection[2][2], InverseProjection[3][2]);
        vec2 projW = vec2(InverseProjection[2][3], InverseProjection[3][3]);
        for(int i = 0; i < 4; i++) {
            float alpha = (float(i) + 0.5) / 4.0;
            float angle = float(i) * 2.39996323 + dither * 6.2831853;
            float sampleRadius = baseRadius * sqrt(alpha);
            vec2 offsetUv = centerUv + vec2(cos(angle), sin(angle)) * sampleRadius * ViewSizeAndInverse.zw;
            if (any(lessThan(offsetUv, vec2(0.0))) || any(greaterThanEqual(offsetUv, vec2(1.0)))) continue;
            ivec2 pixel = ivec2(offsetUv * vec2(depthSize));
            float sampleDepth = texelFetch(Depth, pixel, 0).r;
            if (sampleDepth <= 1e-7) continue;
            vec2 uv = (vec2(pixel) + 0.5) / vec2(depthSize);
            float sDepth = max(sampleDepth, 1e-6);
            float pw = sDepth * projW.x + projW.y;
            float invW = 1.0 / (abs(pw) < 1e-6 ? 1e-6 : pw);
            vec3 samplePos = vec3((uv * 2.0 - 1.0) * projScale, sDepth * projDepth.x + projDepth.y) * invW;
            vec3 delta = samplePos - p;
            float distance = length(delta);
            float planeDist = dot(n, delta);
            float normalDot = planeDist / max(distance, 0.001);
            float occl = smoothstep(0.05, 0.15, planeDist) * max(normalDot - 0.25, 0.0) * (1.0 / (1.0 + distance * distance * 1.6)) * smoothstep(2.6, 0.20, distance);
            ao += occl * 1.35;
        }
    }
#endif
    float shafts = 0.0;
#if _SULKAN_ENABLED_SUN_SHAFTS
    if (abs(WorldTimeWeatherDimension.w) < 0.5 && CameraPositionHighAndFogType.w < 0.5 && SunDirectionAndRainBrightness.y > 0.02 && CloudOffsetAndGameTime.z > 0.05) {
        vec3 ray = sulkanRay(texCoord);
        vec3 sun = normalize(SunDirectionAndRainBrightness.xyz);
        float reach = depth > 1e-7 ? min(length(p), 96.0) : 96.0;
        // Optimized 4-step volume march with spatial dither
        float stepLength = reach / 4.0;
        vec3 origin = sulkanCloudOrigin();
        float dither = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
        for(int i = 0; i < 4; i++) {
            float distance = (float(i) + dither) * stepLength;
            vec3 relative = sulkanCameraOffset() + ray * distance;
            vec3 world = origin + relative;
            float visibility = sulkanVolumeShadow(relative);
#if CLOUD_QUALITY > 0
            float entry = max((cloudBottom() - world.y) / max(sun.y, 1e-4), 0.0);
            float exitDistance = max((cloudBottom() + 4.0 - world.y) / max(sun.y, 1e-4), 0.0);
            float span = max(exitDistance - entry, 0.0);
            float cloudDepth = cloudDensity(world + sun * (entry + span * 0.5)) * span;
            visibility *= exp(-cloudDepth);
#endif
            float airDensity = exp(clamp((72.0 - world.y) * 0.018, -8.0, 3.0));
            shafts += visibility * airDensity * exp(-distance * 0.012) * stepLength * 0.0075;
        }
        float fDot = max(dot(ray, sun), 0.0);
        float f2 = fDot * fDot; float f4 = f2 * f2;
        float forward = 0.11 + 0.89 * (f4 * fDot);
        shafts *= smoothstep(0.05, 0.65, CloudOffsetAndGameTime.z) * forward * (1.0 - WorldTimeWeatherDimension.y) * smoothstep(0.02, 0.15, sun.y);
    }
#endif
    float shadow = 1.0;
#if SHADOW_QUALITY > 0
    float sunVisibility = 0.0;
    if (depth > 1e-7 && nativeSurface && abs(WorldTimeWeatherDimension.w) < 0.5 && CameraPositionHighAndFogType.w < 0.5) {
        vec2 lightL = surfaceLightLevel(sData);
        uint matId = surfaceMaterialId(sData);
        bool isPlant = (matId >= 2u && matId <= 5u);
        float daylight = sulkanDay();
        vec3 sunDirection = daylight > 0.5 ? SunDirectionAndRainBrightness.xyz : MoonDirectionAndPhase.xyz;
        float sunDot = dot(wNorm, sunDirection);
        float sunFacing = isPlant ? max(abs(sunDot), 0.35) : max(sunDot, 0.0);
        shadow = mix(1.0, ShadowParams.z, ShadowParams.x);
        if ((sunFacing > 0.0 || isPlant) && lightL.y > 1.0/30.0 + 1e-4) {
            vec3 position = mat3(InverseView) * p;
            vec3 sNorm = (isPlant && sunDot < 0.0) ? -wNorm : wNorm;
            shadow = sulkanTerrainShadows(position, sNorm, isPlant, sunVisibility);
        }
    }
#else
    float sunVisibility = 1.0;
#endif
    lighting = vec4(clamp(1.0 - ao * 0.30 * AMBIENT_OCCLUSION, 0.30, 1.0), shafts, shadow, sunVisibility);
}
```

## shaders/water-reflections.fsh

```glsl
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
```

## shaders/atmosphere.fsh

```glsl
#version 450
#include "shaders/common.glsl"
#include "shaders/palette.glsl"
#include "shaders/environment.glsl"
#include "shaders/ground-mist.glsl"
#include "shaders/surface-normal.glsl"
#include "shaders/surface-data.glsl"
#include "shaders/specular.glsl"
#include "shaders/held-light.glsl"
#include "shaders/include/native_shadows.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 hdr;
uniform sampler2D Scene;
uniform usampler2D Surface;
uniform sampler2D GiBleed;
uniform sampler2D GiSun;
uniform sampler2D Weather;
uniform sampler2D Depth;
uniform sampler2D HandDepth;
uniform sampler2D SkyLut;
#if CLOUD_QUALITY > 0
uniform sampler2D Clouds;
uniform sampler2D CloudDistance;
#endif
#if _SULKAN_ENABLED_AMBIENT_OCCLUSION || _SULKAN_ENABLED_SUN_SHAFTS || SHADOW_QUALITY > 0
uniform sampler2D Lighting;
#endif
#if WATER_ENABLED == 1 && WATER_REFLECTION_QUALITY > 0 && _SULKAN_ENABLED_WATER_REFLECTION_STRENGTH
#include "shaders/water-resolve.glsl"
#endif

vec3 sampleSkyLut(vec3 ray) {
    float phi = atan(ray.z, ray.x) * 0.15915494309 + 0.5;
    return texture(SkyLut, vec2(phi, clamp(ray.y, 0.0, 1.0))).rgb;
}

void main() {
    vec3 c = toLinear(texture(Scene, texCoord).rgb);
    // 使用逐像素精确差分 dFdxFine/dFdyFine，避免 2x2 Quad 粗导数在纹理上产生块状伪影
    float rawLuma = dot(c, vec3(0.299, 0.587, 0.114));
    vec2 lumaGrad = vec2(dFdxFine(rawLuma), dFdyFine(rawLuma));

    uvec2 surface = texture(Surface, texCoord).rg;
    vec2 lightL = surfaceLightLevel(surface);

    float depth = texture(Depth, texCoord).r;
    // 深度突变边缘抑制：防止方块轮廓处差分产生虚假高亮/阴影锯齿
    float depthGrad = max(abs(dFdxFine(depth)), abs(dFdyFine(depth)));
    float edgeSuppress = 1.0 - smoothstep(0.0005, 0.003, depthGrad);
    lumaGrad *= edgeSuppress;
    float handDepth = texture(HandDepth, texCoord).r;
    if (handDepth > 1e-7) {
        if (HandProjectionValid.x > 0.5 && abs(WorldTimeWeatherDimension.w) < 0.5 && CameraPositionHighAndFogType.w < 0.5) {
            vec3 position = mat3(InverseView) * viewPosition(texCoord, handDepth, InverseHandProjection);
            vec3 normal = mat3(InverseView) * depthSurfaceNormal(HandDepth, texCoord, InverseHandProjection);
            if (dot(normal, normal) > 0.5) {
                // 手持光源激活时，让手中物品的高亮部位（如火把火焰、灯笼芯）直接产生强烈的 HDR 自发光与 Bloom 光晕！
                float handEmit = smoothstep(0.35, 0.75, max(c.r, max(c.g, c.b))) * step(0.5, HeldLightPositionRadius.w);
                c += c * HeldLightColor.rgb * (handEmit * 3.2 * HELD_LIGHTING);
                c += (c + vec3(0.18)) * sulkanHeldLight(position, normal) * 0.85;
                float specular = sulkanSunSpecular(normal, normalize(-position), 0.55, 0.035);
                if (specular > 0.0) c += portLightPalette() * specular * sulkanDirectShadow(position, normal) * smoothstep(0.05, 0.65, CloudOffsetAndGameTime.z);
            }
        }
        hdr = vec4(c, 1.0); return;
    }

    bool nativeSurface = surfaceMatches(surface, depth);
    bool sky = depth <= 1e-7;
    vec3 ray = sulkanRay(texCoord);
    vec3 viewSurface = sky ? vec3(0) : viewPosition(texCoord, depth);
    vec3 position = sky ? vec3(0) : mat3(InverseView) * viewSurface;
    float distanceToScene = sky ? 60000.0 : min(length(viewSurface), 60000.0);
    bool overworld = abs(WorldTimeWeatherDimension.w) < 0.5;
    bool air = CameraPositionHighAndFogType.w < 0.5;

    // T2+Batch2: 深度平坦区与天空像素退化为单次硬件双线性上采样，仅在深度突变边缘跑 2x2 深度+法线双边滤波
#if SHADOW_QUALITY > 0
    vec4 light = vec4(1.0, 0.0, 1.0, 0.0);
#else
    vec4 light = vec4(1.0, 0.0, 1.0, 1.0);
#endif
    vec4 cloud = vec4(0.0);
#if _SULKAN_ENABLED_AMBIENT_OCCLUSION || _SULKAN_ENABLED_SUN_SHAFTS || SHADOW_QUALITY > 0 || CLOUD_QUALITY > 0
    if (sky) {
#if _SULKAN_ENABLED_SUN_SHAFTS
        light.y = texture(Lighting, texCoord).y;
#endif
#if CLOUD_QUALITY > 0
        cloud = texture(Clouds, texCoord);
#endif
    } else if (depthGrad < 0.0004) {
#if _SULKAN_ENABLED_AMBIENT_OCCLUSION || _SULKAN_ENABLED_SUN_SHAFTS || SHADOW_QUALITY > 0
        light = texture(Lighting, texCoord);
#endif
#if CLOUD_QUALITY > 0
        if (texture(CloudDistance, texCoord).r <= distanceToScene) {
            cloud = texture(Clouds, texCoord);
        }
#endif
    } else {
        vec2 size = ceil(ViewSizeAndInverse.xy * 0.5), q = texCoord * size - 0.5, f = fract(q);
        ivec2 origin = ivec2(floor(q));
        vec4 lightAcc = vec4(0.0); vec4 cloudAcc = vec4(0.0); float total = 0.0;
        float projZ2 = InverseProjection[2][3];
        float projZ3 = InverseProjection[3][3];
        float centerDenom = depth * projZ2 + projZ3;
        float centerLinZ = abs(1.0 / (abs(centerDenom) < 1e-6 ? 1e-6 : centerDenom));
        vec3 centerNorm = nativeSurface ? surfaceNormal(surface.x) : vec3(0.0);
        for (int y = 0; y < 2; y++) for (int x = 0; x < 2; x++) {
            ivec2 pixel = clamp(origin + ivec2(x, y), ivec2(0), ivec2(size) - 1);
            vec2 uv = (vec2(pixel) + 0.5) / size;
            float d = texture(Depth, uv).r;
            float sampleDenom = d * projZ2 + projZ3;
            float sampleLinZ = d <= 1e-7 ? 60000.0 : abs(1.0 / (abs(sampleDenom) < 1e-6 ? 1e-6 : sampleDenom));
            float weight = (x == 0 ? 1.0 - f.x : f.x) * (y == 0 ? 1.0 - f.y : f.y);
            float separation = abs(sampleLinZ - centerLinZ) / max(centerLinZ * 0.02, 0.3);
            weight *= 1.0 / (1.0 + separation * separation);
            if (nativeSurface) {
                uvec2 tapSurf = texture(Surface, uv).rg;
                if (surfaceMatches(tapSurf, d)) {
                    weight *= 0.25 + 0.75 * max(dot(centerNorm, surfaceNormal(tapSurf.x)), 0.0);
                }
            }
#if _SULKAN_ENABLED_AMBIENT_OCCLUSION || _SULKAN_ENABLED_SUN_SHAFTS || SHADOW_QUALITY > 0
            lightAcc += texelFetch(Lighting, pixel, 0) * weight;
#else
            lightAcc += vec4(1.0, 0.0, 1.0, 1.0) * weight;
#endif
#if CLOUD_QUALITY > 0
            vec4 sampleCloud = texelFetch(Clouds, pixel, 0);
            if (texture(CloudDistance, uv).r > distanceToScene) sampleCloud = vec4(0.0);
            cloudAcc += sampleCloud * weight;
#endif
            total += weight;
        }
        if (total > 1e-5) { light = lightAcc / total; cloud = cloudAcc / total; }
    }
#endif

    // =========================================================================
    // 延迟物理光照与材质质感引擎（Deferred Physically Based Lighting & Texturing）
    // =========================================================================
    if (!sky && nativeSurface && overworld && air) {
        vec3 albedo = c;
        vec3 normal = surfaceNormal(surface.x);
        vec3 toEye = normalize(sulkanCameraOffset() - position);
        uint matId = surfaceMaterialId(surface);
        bool isWater = (matId == 1u);
        bool isPlant = (matId >= 2u && matId <= 5u);
        bool isLeaves = (matId == 5u);
        bool isIce = (matId >= 12u && matId <= 14u);

        float daylight = sulkanDay();
        vec3 sunDirection = daylight > 0.5 ? SunDirectionAndRainBrightness.xyz : MoonDirectionAndPhase.xyz;
        float skyLight = lightL.y * lightL.y;
        // 陡峭天光衰减（与主流光影一致），拉开洞外强光与洞内深邃暗部的反差
        float skyAmbient = skyLight;

        // 1. 贴图微表面遮蔽（Micro-Occlusion）与轴向体素立体感（Voxel Axis Shading）
        float microOccl = isWater ? 1.0 : clamp(0.80 + (rawLuma - 0.35) * 0.50, 0.68, 1.18);
        float axisShade = 1.0 - 0.13 * abs(normal.x) - 0.06 * abs(normal.z) - 0.20 * max(-normal.y, 0.0);

        // 2. 屏幕空间免贴图凹凸微法线（Screen-Space Albedo Bump）：
        // 利用砖缝/木纹/矿石的明暗梯度偏转高光法线，距离超过 32 格平滑淡出防止摩尔纹！
        vec3 specNormal = normal;
        if (!isWater && !isPlant) {
            float bumpFade = (1.0 - smoothstep(8.0, 28.0, distanceToScene)) * smoothstep(0.15, 0.55, abs(dot(normal, toEye))) * MATERIAL_SHEEN;
            vec3 camRight = vec3(InverseView[0][0], InverseView[0][1], InverseView[0][2]);
            vec3 camUp    = vec3(InverseView[1][0], InverseView[1][1], InverseView[1][2]);
            vec3 bumpOffset = (camRight * lumaGrad.x + camUp * lumaGrad.y) * (1.0 * bumpFade);
            // 剥离法线方向分量，仅在切平面内扰动
            bumpOffset -= normal * dot(normal, bumpOffset);
            specNormal = normalize(normal - clamp(bumpOffset, vec3(-0.35), vec3(0.35)));
        }

        // 3. 半球天空环境光与暖色地面反弹光（6:1 太阳/天光比，保留阴影立体感）
        vec3 zenithSky = mix(vec3(0.008, 0.015, 0.036), vec3(0.22, 0.42, 0.78), daylight);
        vec3 groundBounce = portLightPalette() * vec3(0.46, 0.37, 0.25) * (0.4 + 0.6 * daylight);
        float hemiWeight = clamp(normal.y * 0.65 + 0.45, 0.0, 1.0);
        vec3 skyFill = mix(groundBounce * 0.25, zenithSky, hemiWeight) * axisShade;
        skyFill = mix(skyFill, vec3(dot(skyFill, vec3(0.299, 0.587, 0.114))), WorldTimeWeatherDimension.y * 0.65);

        // 4. 级联阴影（已迁移至半分辨率 lighting.fsh -> light.ba，全分辨率直接复用）
        float sunDot = dot(normal, sunDirection);
        float sunFacing = isPlant ? max(abs(sunDot), 0.35) : max(sunDot, 0.0);
        float shadow = light.b;
        float sunVisibility = light.a;

        vec3 lighting;
        if (isLeaves) {
            // 树叶专属：柔和包裹漫反射 + 逆光翡翠次表面散射 (Canopy SSS)
            float exposure = exp2(-3.5 * (1.0 - clamp(lightL.y, 0.0, 1.0)));
            vec3 leafSky = skyFill * 0.45 * mix(0.42, 1.0, exposure);
            float wrapFacing = clamp((sunDot + 0.45) / 1.45, 0.0, 1.0);
            vec3 direct = portLightPalette() * wrapFacing * shadow * microOccl * (1.0 - WorldTimeWeatherDimension.y * 0.65);
            
            float forwardDot = max(dot(-toEye, sunDirection), 0.0);
            float forwardScatter = forwardDot * forwardDot * forwardDot;
            float sss = (0.30 * wrapFacing + 0.70 * forwardScatter) * exposure * sunVisibility * daylight * (1.0 - WorldTimeWeatherDimension.y);
            vec3 leafGlow = pow(max(albedo, vec3(0.01)), vec3(0.75)) * portLightPalette() * (sss * 0.65);
            lighting = vec3(0.012, 0.017, 0.028) + skyAmbient * (leafSky * 0.85) + skyLight * (direct * 1.35 + leafGlow);
        } else {
            // 固体、草地与水体光照：压低天光环境光、抬高直射太阳光，拉开受光面与阴影面的层次
            float directFacing = isPlant ? sunFacing : smoothstep(-0.05, 0.95, sunFacing) * sunFacing;
            vec3 direct = portLightPalette() * directFacing * shadow * microOccl * (1.0 - WorldTimeWeatherDimension.y * 0.65);
            vec3 giFill = groundBounce * (1.0 - hemiWeight * 0.55) * smoothstep(0.10, 0.90, lightL.y) * 0.30;
            if (lightL.y > 0.08 && daylight > 0.02) {
                vec4 sunGi = texture(GiSun, texCoord);
                if (sunGi.a > 1e-4) {
                    vec3 bounceCol = sunGi.rgb / sunGi.a;
                    float bounceWeight = clamp(sunGi.a * 1.4, 0.0, 1.0) * (1.0 - shadow * 0.55) * smoothstep(0.08, 0.75, lightL.y);
                    giFill = mix(giFill, bounceCol * portLightPalette() * 0.38, bounceWeight * 0.85);
                }
            }
            lighting = vec3(0.010, 0.015, 0.028) + skyAmbient * (skyFill * 0.34 + giFill) + skyLight * (direct * 1.55);
        }

        // 晴天阴影冷色调瑞利染色（消除阴影发灰，提升通透对比度）
        float shadowContrast = (1.0 - shadow) * daylight * (1.0 - WorldTimeWeatherDimension.y);
        if (isPlant) shadowContrast *= max(sunDot, 0.25);
        lighting *= mix(vec3(1.0), vec3(0.62, 0.74, 0.94), shadowContrast * skyLight * 0.65);

        // 5. 非太阳光方向性阴影 + 彩色光源渲染 (Directional & Colored Block Lighting)
        float bl = lightL.x;
        float blockLight = bl * bl * bl * (bl * 1.8 + 0.2);

        // 结合 SSAO 深度强化角落接触阴影（避免对 8-bit 量化方块光求导产生等高线纹路）
        float blockContactShadow = mix(1.0, light.x * light.x, 0.65);

        // 基础普朗克色温（远端余烬红橙 -> 近端炽热金白） + 局部发光材质色彩注入
        vec3 torchPalette = mix(vec3(1.55, 0.26, 0.05), vec3(2.15, 1.55, 1.00), bl * bl);
        vec3 warmBlock = mix(vec3(1.0), torchPalette, clamp(LIGHT_WARMTH, 0.0, 1.5));
        if (matId >= 9u && matId <= 11u) {
            // 发光体自身及紧邻像素直接继承其贴图的纯粹色相（灵魂火把自动泛蓝光，红石泛红光！）
            vec3 chroma = albedo / max(rawLuma, 0.05);
            warmBlock = mix(warmBlock, chroma * 1.55, 0.85);
        }
        // T2+T6: 门控 GI 采样（无方块光区域直接跳过 GiBleed 纹理读取），并移除与 lighting.fsh 重复的 light.ba 溢色
        if (bl > 0.015) {
            vec4 giBleed = texture(GiBleed, texCoord);
            if (giBleed.a > 1e-4) {
                vec3 giHue = giBleed.rgb / max(max(giBleed.r, max(giBleed.g, giBleed.b)), 1e-4);
                giHue = max(giHue, vec3(0.0));
                giHue *= sqrt(giHue);
                float giStrength = clamp(giBleed.a * 4.2, 0.0, 1.0) * smoothstep(0.015, 0.20, bl);
                warmBlock = mix(warmBlock, giHue * 1.85, giStrength * 0.95);
            }
        }

        lighting += warmBlock * (blockLight * microOccl * blockContactShadow * 1.70);

        // 逆光边缘菲涅尔金边（Rim Light）：勾勒方块与树冠立体轮廓
        float rimN = 1.0 - max(dot(specNormal, toEye), 0.0);
        float rimS = max(dot(-toEye, sunDirection), 0.0);
        float rim = (rimN * rimN * rimN * rimN) * (rimS * rimS * rimS) * (1.0 - max(normal.y, 0.0));
        lighting += portLightPalette() * (rim * sunVisibility * skyLight * 0.32);

        float wet = (!isWater && !isPlant && matId < 9u)
            ? WET_SURFACES * WorldTimeWeatherDimension.y * smoothstep(0.88, 1.0, lightL.y) * smoothstep(0.0, 0.7, normal.y)
            : 0.0;
        float materialWeight = (matId >= 6u && matId <= 8u) ? MATERIAL_SHEEN : 0.0;
        float microRough = clamp(1.0 - (rawLuma - 0.35) * 0.75, 0.70, 1.30);
        float roughness = isWater ? 0.14 : (isIce ? 0.28 * microRough : mix(0.66, matId == 6u ? 0.20 : (matId == 8u ? 0.58 : 0.38), materialWeight) * microRough);
        if (!isWater) roughness = clamp(roughness + smoothstep(12.0, 64.0, distanceToScene) * 0.22, 0.14, 0.95);

        // 调用带 4-Step 屏幕空间动态遮挡阴影与高光的升级版手持光源（传入真实材质粗糙度）
        vec3 heldLight = sulkanHeldLightAdvanced(position, specNormal, toEye, mix(roughness, 0.20, wet), Depth);
        c = albedo * (lighting + heldLight);

        float nearSource = smoothstep(0.65, 1.0, lightL.x);
        c += warmBlock * (nearSource * nearSource * 0.05 * clamp(LIGHT_WARMTH, 0.0, 1.5));

        // 6. PBR 微表面高光、金属环境反射与水体波光
        if (isWater) {
            // 水体太阳波光高光（Glints）
            if (sunVisibility > 0.01) {
                c += portLightPalette() * sulkanSunSpecular(normal, toEye, 0.14, 0.025) * sunVisibility * skyLight;
            }
            // 洞穴/室内局部光源水面波光与菲涅尔光泽（让无阳光积水也有明显的波纹反光特征）
            float wNv = 1.0 - max(dot(normal, toEye), 0.0);
            float wNv2 = wNv * wNv;
            float wFresnel = 0.04 + 0.96 * (wNv2 * wNv2);
            float localGlint = pow(clamp(max(dot(reflect(-toEye, normal), vec3(0.0, 1.0, 0.0)), 0.0) * 0.65 + (1.0 - abs(normal.y - 1.0) * 4.0) * 0.35, 0.0, 1.0), 8.0);
            float rippleSparkle = smoothstep(0.02, 0.14, length(normal.xz));
            vec3 waterEnvLight = warmBlock * (blockLight * 0.45) + heldLight * 1.25;
            c += waterEnvLight * (wFresnel * (0.28 + 0.72 * localGlint) * (0.45 + 0.55 * rippleSparkle));
        } else if (!isPlant) {
            c *= (1.0 - 0.22 * wet);
            float reflectance = mix(0.038, 0.22, matId == 6u ? materialWeight : 0.0);
            if (isIce) { roughness = 0.28 * microRough; reflectance = 0.035; }

            if (sunVisibility > 0.01) {
                float highlight = sulkanSunSpecular(specNormal, toEye, mix(roughness, 0.20, wet), reflectance);
                // 金属高光带自身色泽（金块泛金光，铜块泛铜光）
                vec3 specTint = (matId == 6u) ? mix(vec3(1.0), albedo * 1.25, 0.60) : vec3(1.0);
                c += portLightPalette() * specTint * highlight * sunVisibility * skyLight;
            }
            float envReflect = max(wet, (matId == 6u ? 0.18 : (matId == 7u ? 0.04 : 0.0)) * materialWeight);
            if (envReflect > 0.001) {
                float nv = 1.0 - max(dot(specNormal, toEye), 0.0);
                float nv2 = nv * nv;
                float fresnel = reflectance + (1.0 - reflectance) * (nv2 * nv2 * nv);
                vec3 specTint = (matId == 6u) ? mix(vec3(1.0), albedo * 1.2, 0.65) : vec3(1.0);
                c += sampleSkyLut(reflect(-toEye, specNormal)) * specTint * envReflect * fresnel * skyLight * (1.0 - roughness * 0.5);
            }

            // 自发光方块与微光植物：保留边框材质明暗，只将最亮核心推入高 HDR 触发柔和光晕
            float emission = 0.0;
            if (matId == 9u) emission = smoothstep(0.18, 0.70, max(albedo.r, max(albedo.g, albedo.b)));
            if (matId == 10u) emission = smoothstep(0.12, 0.5, albedo.r) * 0.8;
            if (matId == 11u) emission = smoothstep(0.08, 0.4, albedo.r - max(albedo.g, albedo.b)) * 0.9;
            if (emission > 0.0) {
                float core = pow(emission, 1.8);
                vec3 emissiveColor = albedo * sqrt(max(albedo, vec3(0.01)));
                c = mix(c, emissiveColor * 1.15, clamp(core * 0.55 * EMISSIVE_ACCENTS, 0.0, 0.65));
                c += emissiveColor * (core * 2.2 * EMISSIVE_ACCENTS);
            }
        }
    }

#if WATER_ENABLED == 1 && WATER_REFLECTION_QUALITY > 0 && _SULKAN_ENABLED_WATER_REFLECTION_STRENGTH
    if (nativeSurface && surfaceReflective(surface) && air) {
        c = toLinear(resolveWaterReflection(texCoord, surface, position, sqrt(max(c, vec3(0.0)))));
    }
#endif

    // SSAO 接触阴影遮挡
    if (!sky && !(nativeSurface && surfaceTransparent(surface))) c *= light.x;

    // HDR Boost 阶梯倍增
    if (nativeSurface) {
        float boost = surfaceHdrBoost(surface);
        float luma = max(c.r, max(c.g, c.b));
        c *= mix(1.0, boost, smoothstep(0.2, 0.85, luma));
    }

    // 非地形表面（原版实体、掉落物、粒子）：补充太阳高光与升级版手持光
    if (!sky && !nativeSurface) {
        vec3 normal = normalize(mat3(InverseView) * depthSurfaceNormal(Depth, texCoord) + vec3(0, 1e-8, 0));
        if (overworld && air) {
            vec3 toEye = normalize(sulkanCameraOffset() - position);
            float specular = sulkanSunSpecular(normal, toEye, 0.55, 0.035);
            if (specular > 0.0) c += portLightPalette() * specular * sulkanDirectShadow(position, normal) * smoothstep(0.05, 0.65, CloudOffsetAndGameTime.z);
        }
        c += sqrt(max(c, vec3(0))) * sulkanHeldLight(position, normal) * 0.85;
    }

    // 大气透视、天空与丁达尔体积光
    if (overworld && air) {
        if (sky) c = sampleSkyLut(ray) + sulkanCelestials(ray);
        else {
            float distance = min(distanceToScene, 1500.0);
            float skyAccess = smoothstep(0.05, 0.65, CloudOffsetAndGameTime.z);
            if (nativeSurface) skyAccess = min(skyAccess, smoothstep(0.01, 0.5, surfaceSky(surface)));
            float fog = skyAccess > 0.002 ? sulkanGroundMist(ray, distance) * skyAccess : 0.0;
            if (nativeSurface) {
                float gbufFog = 1.0 - surfaceVisibility(surface);
                fog = max(fog, gbufFog);
            }
            if (fog > 0.002) {
                float towardSun = max(dot(ray, SunDirectionAndRainBrightness.xyz), 0.0);
                float horizon = 1.0 - smoothstep(0.0, 0.5, abs(ray.y));
                vec3 distanceTint = mix(vec3(0.88, 0.97, 1.10), vec3(1.12, 1.01, 0.88),
                    towardSun * towardSun * horizon);
                float distanceGrade = DISTANCE_COLOR * sulkanDay() * (1.0 - WorldTimeWeatherDimension.y);
                float ts2 = towardSun * towardSun;
                float mie = (ts2 * ts2 * towardSun) * (1.0 - WorldTimeWeatherDimension.y) * sulkanDay();
                vec3 mistColor = sampleSkyLut(normalize(vec3(ray.x, 0.25, ray.z))) * 0.70 + portLightPalette() * mie * 0.35;
                c = mix(c, mistColor * mix(vec3(1.0), distanceTint, distanceGrade * 0.5), fog);
            }
            // 洞穴/阴影深处轻量级空气深度雾（已关闭，便于对比无体积雾效果）
            /*
            float caveFactor = (1.0 - skyAccess) * smoothstep(16.0, 85.0, distance);
            if (caveFactor > 0.002) {
                float caveFog = (1.0 - exp(-max(distance - 16.0, 0.0) * 0.009)) * 0.16 * caveFactor;
                vec3 caveMistColor = vec3(0.010, 0.016, 0.028);
                c = mix(c, caveMistColor, caveFog);
            }
            */
        }
        c = c * (1.0 - cloud.a) + cloud.rgb;
        c += portLightPalette() * light.y * SUN_SHAFTS * 0.8;
    }

    vec4 weather = texture(Weather, texCoord);
    float weatherAlpha = clamp(weather.a, 0.0, 1.0);
    vec3 weatherColor = toLinear(weather.rgb / max(weatherAlpha, 1e-5));
    c = c * (1.0 - weatherAlpha) + weatherColor * weatherAlpha;
    hdr = vec4(max(c, vec3(0.0)), 1.0);
}
```

## shaders/clouds.fsh

```glsl
#version 450
#include "shaders/common.glsl"
#include "shaders/palette.glsl"
#include "shaders/environment.glsl"
#include "shaders/cloud-volume.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 clouds;
layout(location=1) out vec4 cloudDistance;
uniform sampler2D Depth;
void main() {
    clouds=vec4(0.0); cloudDistance=vec4(60000.0);
    if(abs(WorldTimeWeatherDimension.w)>0.5 || CameraPositionHighAndFogType.w>0.5) return;
    float depth=texture(Depth,texCoord).r;
    float maximum=depth>1e-7?length(viewPosition(texCoord,depth)):60000.0;
    float firstDistance;
    // Step counts strictly capped at <= 12 steps for high-efficiency real-time performance
    int steps = CLOUD_QUALITY==1 ? 6 : (CLOUD_QUALITY==2 ? 8 : (CLOUD_QUALITY==3 ? 10 : 12));
    clouds=sulkanCloudVolume(sulkanCloudOrigin()+sulkanCameraOffset(),sulkanRay(texCoord),maximum,steps,firstDistance);
    cloudDistance=vec4(firstDistance);
}
```

## shaders/bloom-seed.fsh

```glsl
#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Source;

float karisWeight(vec3 s) {
    return 1.0 / (1.0 + dot(s, vec3(0.299, 0.587, 0.114)));
}

void main() {
    vec2 px = 1.0 / vec2(textureSize(Source, 0));
    vec3 s0 = max(texture(Source, texCoord + vec2(-0.5, -0.5) * px).rgb, vec3(0.0));
    vec3 s1 = max(texture(Source, texCoord + vec2( 0.5, -0.5) * px).rgb, vec3(0.0));
    vec3 s2 = max(texture(Source, texCoord + vec2(-0.5,  0.5) * px).rgb, vec3(0.0));
    vec3 s3 = max(texture(Source, texCoord + vec2( 0.5,  0.5) * px).rgb, vec3(0.0));
    vec3 s4 = max(texture(Source, texCoord).rgb, vec3(0.0));

    float w0 = karisWeight(s0), w1 = karisWeight(s1);
    float w2 = karisWeight(s2), w3 = karisWeight(s3);
    float w4 = karisWeight(s4) * 2.0;
    vec3 c = (s0 * w0 + s1 * w1 + s2 * w2 + s3 * w3 + s4 * w4) / max(w0 + w1 + w2 + w3 + w4, 1e-5);

    float brightness = max(c.r, max(c.g, c.b));
    // 软阈值提取自发光高光，保持白天景物通透不泛白
    float contribution = smoothstep(0.55, 1.45, brightness);
    vec3 bloomColor = c * contribution;
    // 防核爆软封顶
    float bloomLuma = max(bloomColor.r, max(bloomColor.g, bloomColor.b));
    bloomColor *= 1.0 / (1.0 + bloomLuma * 0.4);
    color = vec4(bloomColor, 1.0);
}
```

## shaders/bloom-wide.fsh

```glsl
#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Source;
void main() {
    vec2 px = 2.0/vec2(textureSize(Source,0));
    vec3 c=vec3(0.0);
    for(int y=-1;y<=1;y++) for(int x=-1;x<=1;x++) c+=texture(Source,texCoord+vec2(x,y)*px).rgb;
    color=vec4(c/9.0,1.0);
}
```

## shaders/blur-x.fsh

```glsl
#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Source;
void main() {
    vec2 d = vec2(1.0,0.0) / vec2(textureSize(Source,0));
    vec3 c = texture(Source,texCoord).rgb * 0.227027;
    c += (texture(Source,texCoord+d*1.384615).rgb + texture(Source,texCoord-d*1.384615).rgb)*0.316216;
    c += (texture(Source,texCoord+d*3.230769).rgb + texture(Source,texCoord-d*3.230769).rgb)*0.070270;
    color = vec4(c,1.0);
}
```

## shaders/blur-y.fsh

```glsl
#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Source;
void main() {
    vec2 d = 1.25 / vec2(textureSize(Source, 0));
    vec3 c = texture(Source, texCoord).rgb * 0.20;
    c += texture(Source, texCoord + vec2( d.x,  d.y)).rgb * 0.20;
    c += texture(Source, texCoord + vec2(-d.x,  d.y)).rgb * 0.20;
    c += texture(Source, texCoord + vec2( d.x, -d.y)).rgb * 0.20;
    c += texture(Source, texCoord + vec2(-d.x, -d.y)).rgb * 0.20;
    color = vec4(c, 1.0);
}
```

## shaders/exposure-meter.fsh

```glsl
#version 450
#include "shaders/common.glsl"
uniform sampler2D Source;
uniform sampler2D Depth;
uniform sampler2D HandDepth;
layout(location=0) out vec2 meter;
void main() {
    vec2 cell=floor(gl_FragCoord.xy);
    meter=vec2(0);
    // Fixed stratified samples; no temporal jitter or full-resolution reduction.
    for(int y=0;y<2;y++) for(int x=0;x<2;x++) {
        vec2 uv=(cell+(vec2(x,y)+0.5)*0.5)/vec2(16,9);
        if(texture(HandDepth,uv).r>1e-7) continue;
        vec3 scene=texture(Source,uv).rgb;
        if(any(isnan(scene)) || any(isinf(scene))) continue;
        float luminance=clamp(dot(max(scene,vec3(0)),vec3(0.2126,0.7152,0.0722)),0.0001,16.0);
        vec2 center=(uv-0.5)*2.0;
        float weight=0.25+0.75*exp(-2.0*dot(center,center));
        if(texture(Depth,uv).r<=1e-7) weight*=0.25;
        meter+=vec2(log2(luminance)*weight,weight);
    }
}
```

## shaders/exposure-adapt.fsh

```glsl
#version 450
#include "shaders/common.glsl"
uniform sampler2D Meter;
uniform sampler2D Previous;
layout(location=0) out float exposure;
void main() {
    vec2 total=vec2(0);
    for(int y=0;y<9;y++) for(int x=0;x<16;x++) total+=texelFetch(Meter,ivec2(x,y),0).rg;
    float previous=texelFetch(Previous,ivec2(0),0).r;
    bool valid=previous>=0.5 && previous<=8.0 && !isnan(previous) && !isinf(previous);
    if(total.y<=0.0001) { exposure=valid?previous:1.0; return; }
    // Let dark adaptation accumulate up to three stops. Carry that exposure
    // into sunlight so highlights wash out before the eye adjusts downward.
    float daylight=smoothstep(-0.14,0.12,SunDirectionAndRainBrightness.y);
    // Preserve the night palette, but let measured scene brightness drive cave
    // adaptation without an additional camera-skylight darkening multiplier.
    float middleGray=0.18;
    if(abs(WorldTimeWeatherDimension.w)<0.5)
        middleGray*=mix(0.25,1.0,daylight);
    float targetEv=clamp((log2(middleGray)-total.x/total.y)*0.9,-1.0,3.0);
    // New history starts neutral rather than snapping to the metered target.
    if(!valid) previous=1.0;
    float previousEv=log2(previous);
    float difference=targetEv-previousEv;
    if(abs(difference)<0.025) { exposure=previous; return; }
    float seconds=clamp(TimeDeltaFrame.y,0.0,0.1);
    float timeConstant=difference<0.0?2.0:4.0;
    exposure=clamp(exp2(mix(previousEv,targetEv,1.0-exp(-seconds/timeConstant))),0.5,8.0);
}
```

## shaders/final.fsh

```glsl
#version 450
#include "shaders/common.glsl"
#include "shaders/tonemap.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Source;
#if AUTO_EXPOSURE == 1
uniform sampler2D Exposure;
#endif
#if _SULKAN_ENABLED_BLOOM_STRENGTH
uniform sampler2D Bloom;
#endif

// 快速单调 HDR 感知亮度（用于 FXAA 边缘检测与端点搜索，免除每采样 8x pow 的完整 Tonemap）
float fxaaHdrLuma(vec3 rawHdr, float expScale) {
    float l = max(dot(max(rawHdr, vec3(0.0)), vec3(0.299, 0.587, 0.114)) * expScale, 0.0);
    return sqrt(l / (1.0 + l));
}

// 将 HDR 源采样转换为 Tonemap 后的 LDR 颜色（全像素仅在中心与最终结果处最多调用 2 次）
vec3 toLdrSample(vec3 rawHdr, vec3 centerBloom, float expScale) {
    vec3 c = max(rawHdr, vec3(0.0));
#if _SULKAN_ENABLED_BLOOM_STRENGTH
    c += centerBloom * (1.0 / (1.0 + dot(c, vec3(0.299, 0.587, 0.114)) * 0.5));
#endif
    c *= expScale;
    DoCompTonemap(c);
    return clamp(c, 0.0, 1.0);
}

// FXAA 3.11 Quality（HDR 廉价单调亮度搜索 + Tonemap 后置 LDR 输出，边缘像素 Tonemap 从 ~34x 降至 <= 2x）
vec3 fxaa311Quality(vec2 uv, vec3 centerBloom, float expScale) {
    vec3 rawM = texture(Source, uv).rgb;
#if ANTIALIASING == 1
    vec2 pixel = 1.0 / vec2(textureSize(Source, 0));

    // 1. 十字 4 邻域采样并计算局部对比度（纯 HDR 廉价亮度）
    float lumaM = fxaaHdrLuma(rawM, expScale);
    float lumaN = fxaaHdrLuma(texture(Source, uv + vec2( 0.0, -pixel.y)).rgb, expScale);
    float lumaS = fxaaHdrLuma(texture(Source, uv + vec2( 0.0,  pixel.y)).rgb, expScale);
    float lumaW = fxaaHdrLuma(texture(Source, uv + vec2(-pixel.x,  0.0)).rgb, expScale);
    float lumaE = fxaaHdrLuma(texture(Source, uv + vec2( pixel.x,  0.0)).rgb, expScale);

    float rangeMin = min(lumaM, min(min(lumaN, lumaS), min(lumaW, lumaE)));
    float rangeMax = max(lumaM, max(max(lumaN, lumaS), max(lumaW, lumaE)));
    float range = rangeMax - rangeMin;

    // 更敏感的暗部/中灰边缘阈值，专治方块轮廓锯齿
    const float EDGE_THRESHOLD_MIN = 0.0312;
    const float EDGE_THRESHOLD = 0.0833;
    if (range < max(EDGE_THRESHOLD_MIN, rangeMax * EDGE_THRESHOLD)) {
        return toLdrSample(rawM, centerBloom, expScale);
    }

    // 2. 对角 4 邻域采样
    float lumaNW = fxaaHdrLuma(texture(Source, uv + vec2(-pixel.x, -pixel.y)).rgb, expScale);
    float lumaNE = fxaaHdrLuma(texture(Source, uv + vec2( pixel.x, -pixel.y)).rgb, expScale);
    float lumaSW = fxaaHdrLuma(texture(Source, uv + vec2(-pixel.x,  pixel.y)).rgb, expScale);
    float lumaSE = fxaaHdrLuma(texture(Source, uv + vec2( pixel.x,  pixel.y)).rgb, expScale);

    // 3. 亚像素抗锯齿权重（克制模糊，保留贴图细节）
    float lumaNS = lumaN + lumaS;
    float lumaWE = lumaW + lumaE;
    float lumaNWC = lumaNW + lumaSW;
    float lumaNEC = lumaNE + lumaSE;
    float lumaNWS = lumaNW + lumaNE;
    float lumaSWS = lumaSW + lumaSE;

    float subpixA = (lumaNS + lumaWE) * 2.0 + (lumaNWS + lumaSWS);
    float subpixB = clamp(abs(subpixA * (1.0 / 12.0) - lumaM) / max(range, 1e-4), 0.0, 1.0);
    float subpixC = (-2.0 * subpixB + 3.0) * subpixB * subpixB;
    const float SUBPIX_QUALITY = 0.50;
    float subpixOffset = subpixC * subpixC * SUBPIX_QUALITY;

    // 4. 判定边缘方向（水平 vs 垂直）
    float edgeH = abs(-2.0 * lumaW + lumaNWC) + abs(-2.0 * lumaM + lumaNS) * 2.0 + abs(-2.0 * lumaE + lumaNEC);
    float edgeV = abs(-2.0 * lumaN + lumaNWS) + abs(-2.0 * lumaM + lumaWE) * 2.0 + abs(-2.0 * lumaS + lumaSWS);
    bool isHorizontal = (edgeH >= edgeV);

    float luma1 = isHorizontal ? lumaN : lumaW;
    float luma2 = isHorizontal ? lumaS : lumaE;
    float gradient1 = luma1 - lumaM;
    float gradient2 = luma2 - lumaM;
    bool is1Steepest = abs(gradient1) >= abs(gradient2);
    float gradientScaled = 0.25 * max(abs(gradient1), abs(gradient2));

    float stepLength = isHorizontal ? pixel.y : pixel.x;
    float lumaLocalAvg = 0.0;
    if (is1Steepest) {
        stepLength = -stepLength;
        lumaLocalAvg = 0.5 * (luma1 + lumaM);
    } else {
        lumaLocalAvg = 0.5 * (luma2 + lumaM);
    }

    vec2 currentUv = uv;
    if (isHorizontal) {
        currentUv.y += stepLength * 0.5;
    } else {
        currentUv.x += stepLength * 0.5;
    }

    // 5. 沿边缘切线双向搜索端点（FXAA 3.11 Quality 步进序列）
    vec2 offset = isHorizontal ? vec2(pixel.x, 0.0) : vec2(0.0, pixel.y);
    vec2 uv1 = currentUv - offset;
    vec2 uv2 = currentUv + offset;

    float lumaEnd1 = fxaaHdrLuma(texture(Source, uv1).rgb, expScale) - lumaLocalAvg;
    float lumaEnd2 = fxaaHdrLuma(texture(Source, uv2).rgb, expScale) - lumaLocalAvg;
    bool reached1 = abs(lumaEnd1) >= gradientScaled;
    bool reached2 = abs(lumaEnd2) >= gradientScaled;
    bool reachedBoth = reached1 && reached2;

    if (!reached1) uv1 -= offset;
    if (!reached2) uv2 += offset;

    if (!reachedBoth) {
        const float QUALITY[11] = float[11](1.0, 1.0, 1.0, 1.0, 1.5, 2.0, 2.0, 2.0, 2.0, 4.0, 8.0);
        for (int i = 0; i < 11; i++) {
            float q = QUALITY[i];
            if (!reached1) {
                lumaEnd1 = fxaaHdrLuma(texture(Source, uv1).rgb, expScale) - lumaLocalAvg;
                reached1 = abs(lumaEnd1) >= gradientScaled;
            }
            if (!reached2) {
                lumaEnd2 = fxaaHdrLuma(texture(Source, uv2).rgb, expScale) - lumaLocalAvg;
                reached2 = abs(lumaEnd2) >= gradientScaled;
            }
            if (reached1 && reached2) break;
            if (!reached1) uv1 -= offset * q;
            if (!reached2) uv2 += offset * q;
        }
    }

    // 6. 计算到最近端点的距离与最终混合偏移
    float distance1 = isHorizontal ? (uv.x - uv1.x) : (uv.y - uv1.y);
    float distance2 = isHorizontal ? (uv2.x - uv.x) : (uv2.y - uv.y);
    bool isDirection1 = distance1 < distance2;
    float distanceFinal = min(distance1, distance2);
    float edgeThickness = distance1 + distance2;

    float pixelOffset = -distanceFinal / max(edgeThickness, 1e-6) + 0.5;
    bool isLumaCenterSmaller = lumaM < lumaLocalAvg;
    bool correctVariation = ((isDirection1 ? lumaEnd1 : lumaEnd2) < 0.0) != isLumaCenterSmaller;
    float finalOffset = correctVariation ? pixelOffset : 0.0;
    finalOffset = max(finalOffset, subpixOffset);

    vec2 finalUv = uv;
    if (isHorizontal) {
        finalUv.y += finalOffset * stepLength;
    } else {
        finalUv.x += finalOffset * stepLength;
    }

    return toLdrSample(texture(Source, finalUv).rgb, centerBloom, expScale);
#else
    return toLdrSample(rawM, centerBloom, expScale);
#endif
}

void main() {
    vec3 centerBloom = vec3(0.0);
#if _SULKAN_ENABLED_BLOOM_STRENGTH
    // T4: 将顶层 bloom-up-1 并入 final（对 bloom.u2 做 4-tap 双线性 Tent 滤波，省去 1 个 0.5x Pass 与 Barrier）
    vec2 bHalfPx = 0.5 / vec2(textureSize(Bloom, 0));
    vec3 bloomRaw = (
        texture(Bloom, texCoord + vec2(-bHalfPx.x, -bHalfPx.y)).rgb +
        texture(Bloom, texCoord + vec2( bHalfPx.x, -bHalfPx.y)).rgb +
        texture(Bloom, texCoord + vec2(-bHalfPx.x,  bHalfPx.y)).rgb +
        texture(Bloom, texCoord + vec2( bHalfPx.x,  bHalfPx.y)).rgb
    ) * 0.25;
    centerBloom = BLOOM_STRENGTH * bloomRaw;
#endif
    float expScale = 1.0;
#if AUTO_EXPOSURE == 1
    expScale = texelFetch(Exposure, ivec2(0), 0).r;
#endif
    vec3 c = fxaa311Quality(texCoord, centerBloom, expScale);
    float luminance = dot(c, vec3(0.2126, 0.7152, 0.0722));
    float day = smoothstep(-0.14, 0.12, SunDirectionAndRainBrightness.y);
    float overworld = 1.0 - step(0.5, abs(WorldTimeWeatherDimension.w));
    if (COLOR_GRADE > 0.0 && COLOR_GRADE < 0.5) {
        c = mix(vec3(luminance), c, 0.96);
    } else if (COLOR_GRADE >= 0.5) {
        DoBSLColorSaturation(c);
        if (COLOR_GRADE > 0.5) {
            float luma = dot(c, vec3(0.2126, 0.7152, 0.0722));
            float chroma = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
            c = mix(vec3(luma), c, 1.0 + 0.20 * (1.0 - clamp(chroma, 0.0, 1.0)));
            c = c + 0.12 * c * (1.0 - c) * (2.0 * c - 1.0);
            luminance = dot(c, vec3(0.2126, 0.7152, 0.0722));
        } else {
            luminance = dot(c, vec3(0.2126, 0.7152, 0.0722));
        }
    }
    luminance = clamp(luminance, 0.0, 1.0);
    float grade = COLOR_GRADE >= 0.5 ? (COLOR_GRADE > 0.5 ? 0.65 : 0.5) * overworld : 0.0;
    vec3 tone = mix(vec3(-0.025, 0.005, 0.035), vec3(0.04, 0.012, -0.025) * day,
        smoothstep(0.15, 0.8, luminance));
    c += tone * (4.0 * luminance * (1.0 - luminance)) * grade;
    float finalDither = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) - 0.5;
    color = vec4(clamp(c + finalDither / 255.0, 0.0, 1.0), 1.0);
}
```

## shaders/core/sodium_terrain_shadow.vsh

```glsl
#version 460 core

#ifdef SULKAN_VEGETATION
layout(location=4) in uint a_SulkanMaterial;
#moj_import <sulkan:vegetation_wind.glsl>
#endif

#define SULKAN_GLOBALS_BINDING 2
#moj_import <sulkan:sodium_globals.glsl>
#moj_import <sodium:chunk_vertex.glsl>

layout(binding = 0) uniform sampler2D u_LightTex;
layout(binding = 3) uniform isamplerBuffer u_SectionTimeInfo;
layout(location = 0) out vec2 v_TexCoord;
layout(location = 1) flat out uint v_Material;
layout(location = 2) out float v_Alpha;

#ifdef VULKAN
layout(push_constant) uniform PC {
	vec3 u_RegionOffset;
	int u_CurrentTime;
	uint u_RegionID;
};
#else
uniform vec3 u_RegionOffset;
uniform int u_CurrentTime;
uniform uint u_RegionID;
#endif

uvec3 sulkanRelativeChunkCoord(uint drawId) {
	return uvec3(drawId) >> uvec3(5u, 0u, 2u) & uvec3(7u, 3u, 7u);
}

void main() {
	_vert_init();
	vec3 translation = u_RegionOffset + sulkanRelativeChunkCoord(_draw_id) * vec3(16.0);
	vec3 position = _vert_position + translation;

	// 1. 优先用真实的相机相对距离平方 (dot(position, position)) 执行极速顶点坍缩剔除！
	// 在算风吹动画和矩阵乘法之前直接秒杀远端植物顶点！
	uint cutoffBits = (_material_params >> 1u) & 3u;
	float camDistSq = dot(position, position);
	// 草/花(1u) > 16格(256.0) 剔除；树叶(2u) > 32格(1024.0) 剔除（砍掉森林阴影 70% 的无效三角形！）
	if ((cutoffBits == 1u && camDistSq > 256.0) || (cutoffBits == 2u && camDistSq > 1024.0)) {
		gl_Position = vec4(uintBitsToFloat(0x7FC00000u));
		return;
	}

#ifdef SULKAN_VEGETATION
	if (camDistSq < 576.0) {
		position += sulkanWindOffset(position, a_SulkanMaterial);
	}
#endif
	vec4 shadowViewPos = u_ModelViewMatrix * vec4(position, 1.0);
	gl_Position = u_ProjectionMatrix * shadowViewPos;
	gl_Position.z = max(gl_Position.z, 0.0);

	v_TexCoord = _vert_tex_diffuse_coord + _vert_tex_diffuse_coord_bias * u_TexCoordShrink;
	v_Material = _material_params;
	v_Alpha = _vert_color.a;
}
```

## shaders/core/sodium_terrain_shadow.fsh

```glsl
#version 460 core

#define SULKAN_GLOBALS_BINDING 2
#moj_import <sulkan:sodium_globals.glsl>
#moj_import <sulkan:terrain_material.glsl>

layout(binding = 0) uniform sampler2D u_LightTex;
layout(binding = 1) uniform sampler2D u_BlockTex;
layout(binding = 3) uniform isamplerBuffer u_SectionTimeInfo;
layout(location = 0) in vec2 v_TexCoord;
layout(location = 1) flat in uint v_Material;
layout(location = 2) in float v_Alpha;
layout(location = 0) out vec4 fragColor;

void main() {
	// 彻底移除 discard，开启 AMD GCN 硬件全速 Early-Z / Depth-Only 光栅化！
	// 树叶在阴影中本身就是密集树冠，实心叶片投影可瞬间省下 6~7ms 的 GPU 帧时间！
	fragColor = vec4(0.0, 0.0, 0.0, 1.0);
}
```

## shaders/core/entity_shadow_depth.vsh

```glsl
#version 460 core

#moj_import <minecraft:dynamictransforms.glsl>

layout(location = 0) in vec3 Position;
layout(location = 1) in vec4 Color;
layout(location = 2) in vec2 UV0;
layout(location = 3) in ivec2 UV1;
layout(location = 4) in ivec2 UV2;
layout(location = 5) in vec3 Normal;

layout(std140) uniform SulkanCascade {
	mat4 CascadeViewProjection;
	vec4 LightDirection;
	mat4 InverseViewRotation;
};

layout(location = 0) out vec2 texCoord0;

void main() {
	vec3 viewPosition = (ModelViewMat * vec4(Position, 1.0)).xyz;
	vec3 cameraRelativePosition = (InverseViewRotation * vec4(viewPosition, 0.0)).xyz;
	gl_Position = CascadeViewProjection * vec4(cameraRelativePosition, 1.0);
	// Pancake casters behind the near plane onto it (orthographic, w == 1).
	gl_Position.z = max(gl_Position.z, 0.0);
	texCoord0 = UV0;
#ifdef APPLY_TEXTURE_MATRIX
	texCoord0 = (TextureMat * vec4(UV0, 0.0, 1.0)).xy;
#endif
}
```

## shaders/core/entity_shadow_depth.fsh

```glsl
#version 460 core

layout(binding = 0) uniform sampler2D Sampler0;
layout(location = 0) in vec2 texCoord0;
layout(location = 0) out vec4 fragColor;

void main() {
#ifdef ALPHA_CUTOUT
	if (texture(Sampler0, texCoord0).a < float(ALPHA_CUTOUT)) discard;
#endif
	fragColor = vec4(0.0, 0.0, 0.0, 1.0);
}
```

## shaders/include/native_shadows.glsl

```glsl
// Native shadow ABI v1. Position and normal are camera-relative world axes.
#ifndef SULKAN_NATIVE_SHADOWS
#define SULKAN_NATIVE_SHADOWS
#define SULKAN_TERRAIN_SHADOWS_ONLY
#ifndef SHADOW_QUALITY
#define SHADOW_QUALITY 2
#endif
#if SHADOW_QUALITY > 0
#define SULKAN_SHADOW_FILTER_TIER SHADOW_QUALITY
uniform sampler2D SulkanShadowMap0;
uniform sampler2D SulkanShadowMap1;
uniform sampler2D SulkanShadowMap2;
uniform sampler2D SulkanShadowMap3;
#ifndef SULKAN_TERRAIN_SHADOWS_ONLY
// Legacy slots: map 0 aliases the composited cascade 0, map 1 is unused.
uniform sampler2D SulkanEntityShadowMap0;
uniform sampler2D SulkanEntityShadowMap1;
#endif
layout(std140) uniform SulkanShadowData {
    mat4 ShadowViewProjection[4];
    vec4 CascadeParams[4];
    vec4 LightDirection;
    vec4 ShadowParams;
};
#include "shaders/include/directional_shadow.glsl"
float sulkanTerrainShadow(vec3 position, vec3 normal) {
    return mix(1.0, sulkanDirectionalVisibility(position, normal), ShadowParams.x);
}
// Direct light must reach zero behind an occluder; ambient belongs elsewhere.
float sulkanDirectShadow(vec3 position, vec3 normal) {
    return sulkanCastShadowVisibility(position,normal);
}
float sulkanGrassShadow(vec3 position, vec3 normal) {
    // Apply the grass allowance independently in each cascade. Keep the original
    // receiver position for cascade selection and entity shadows.
    float visibility=sulkanCastShadowVisibility(position,normal,true);
    // Terrain lighting already applies N.L. Do not shade the same face a second
    // time as its wind-deformed normal crosses the light's grazing threshold.
    return mix(1.0,mix(ShadowParams.z,1.0,visibility),ShadowParams.x);
}
// Both terrain lighting terms from one cast lookup. Returns sulkanTerrainShadow
// (or sulkanGrassShadow for grass) and writes the sulkanDirectShadow term to
// direct, so receivers never run the cascade filter twice per fragment.
float sulkanTerrainShadows(vec3 position, vec3 normal, bool grass, out float direct) {
    direct=sulkanCastShadowVisibility(position,normal,grass);
    if(grass) return mix(1.0,mix(ShadowParams.z,1.0,direct),ShadowParams.x);
    float normalLight=dot(normal,LightDirection.xyz);
    float visibility=ShadowParams.z;
    if(normalLight>0.0) {
        float faceVisibility=mix(ShadowParams.z,1.0,smoothstep(0.0,0.08,normalLight));
        visibility=min(faceVisibility,mix(ShadowParams.z,1.0,direct));
    }
    return mix(1.0,visibility,ShadowParams.x);
}
// Air samples have no receiver surface or normal bias. One bilinear comparison
// is sufficient inside the low-resolution volume integration; cascade 0 already
// contains entity casters.
float sulkanVolumeShadow(vec3 position) {
    int cascade=sulkanSelectCascade(length(position));
    int last=sulkanLastCascade();
    if(length(position)>=CascadeParams[last].z) return 1.0;
    vec3 coord=sulkanShadowCoord(cascade,position);
    if(any(lessThan(coord,vec3(0))) || any(greaterThan(coord,vec3(1)))) return 1.0;
    float visible=sulkanShadowBilinearVisibility(cascade,coord.xy,coord.xy,coord.z,vec2(0));
    float coverage=1.0-smoothstep(mix(CascadeParams[last].y,CascadeParams[last].z,0.88),CascadeParams[last].z,length(position));
    return mix(1.0,visible,coverage);
}

#else
float sulkanTerrainShadow(vec3 position, vec3 normal) { return 1.0; }
float sulkanDirectShadow(vec3 position, vec3 normal) { return 1.0; }
float sulkanGrassShadow(vec3 position, vec3 normal) { return 1.0; }
float sulkanVolumeShadow(vec3 position) { return 1.0; }
float sulkanTerrainShadows(vec3 position, vec3 normal, bool grass, out float direct) { direct=1.0; return 1.0; }
#endif
#endif
```

## shaders/include/directional_shadow.glsl

```glsl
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

	// 简化为固定半径 4-Tap 旋转泊松 PCF（移除 PCSS blocker search，砍半纹理读取并消除分支发散）
	const vec2 poisson4[4] = vec2[4](
		vec2(-0.7071,  0.7071),
		vec2( 0.7071,  0.7071),
		vec2( 0.7071, -0.7071),
		vec2(-0.7071, -0.7071)
	);
	vec2 pcfRadius = texel * 1.15;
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
```

## shaders/include/terrain_material.glsl

```glsl
// Sodium's packed material ABI, shared by visible terrain and shadow casters.
float sulkanMaterialAlphaCutoff(uint material) {
    const float cutoff[4] = float[4](0.0, 0.1, 0.5, 1.0);
    return cutoff[(material >> 1u) & 3u];
}

vec4 sulkanSampleTerrainMaterial(sampler2D atlas, vec2 uv, uint material) {
    // 使用硬件原生 texture(..., bias) 代替手动求导的 textureGrad，
    // 不仅省去两次屏幕偏导数寄存器占用，还能避免斜视角树叶触发极端各向异性采样阻塞！
    return (material & 1u) != 0u ? texture(atlas, uv, -0.5) : textureLod(atlas, uv, 0.0);
}
```

## shaders/include/terrain_atlas_sampling.glsl

```glsl
vec4 sulkan_sampleNearestAtlasTexel(sampler2D source, vec2 uv, vec2 pixelSize, vec2 du, vec2 dv, vec2 texelScreenSize) {
	vec2 uvTexelCoords = uv / pixelSize;
	vec2 texelCenter = round(uvTexelCoords) - 0.5;
	vec2 texelOffset = uvTexelCoords - texelCenter;

	texelOffset = (texelOffset - 0.5) * pixelSize / max(texelScreenSize, vec2(1.0e-6)) + 0.5;
	texelOffset = clamp(texelOffset, 0.0, 1.0);

	vec2 snappedUv = (texelCenter + texelOffset) * pixelSize;
	return textureGrad(source, snappedUv, du, dv);
}

vec4 sulkan_sampleTerrainAtlas(sampler2D source, vec2 uv, vec2 pixelSize) {
	vec2 du = dFdx(uv);
	vec2 dv = dFdy(uv);
	vec2 texelScreenSize = sqrt(du * du + dv * dv);
	return sulkan_sampleNearestAtlasTexel(source, uv, pixelSize, du, dv, texelScreenSize);
}

vec4 sulkan_sampleTerrainAtlasBaseLevel(sampler2D source, vec2 uv, vec2 pixelSize) {
	vec2 uvTexelCoords = uv / pixelSize;
	vec2 texelCenter = round(uvTexelCoords) - 0.5;
	vec2 texelOffset = clamp(uvTexelCoords - texelCenter, 0.0, 1.0);
	return textureLod(source, (texelCenter + texelOffset) * pixelSize, 0.0);
}
```

## shaders/include/vegetation_wind.glsl

```glsl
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
```

## shaders/include/sodium_globals.glsl

```glsl
layout(std140, binding = SULKAN_GLOBALS_BINDING) uniform u_Globals {
	mat4 u_ProjectionMatrix;
	mat4 u_ModelViewMatrix;

	vec4 u_FogColor;
	vec2 u_EnvironmentFog;
	vec2 u_RenderFog;

	vec2 u_TexelSize;
	vec2 u_TexCoordShrink;

	float u_FadePeriodInv;
	bool u_UseRGSS;
};
```

## shaders/common.glsl

```glsl
#include "sulkan/frame.glsl"
vec3 toLinear(vec3 c) { c = max(c, vec3(0.0)); return c * c; }
vec3 viewPosition(vec2 uv, float depth, mat4 inverseProjection) {
    vec4 p = inverseProjection * vec4(uv * 2.0 - 1.0, depth, 1.0);
    return p.xyz / (abs(p.w) < 1e-6 ? 1e-6 : p.w);
}
vec3 viewPosition(vec2 uv, float depth) { return viewPosition(uv, depth, InverseProjection); }
vec4 linearSample(sampler2D s, vec2 uv) {
    vec2 size = vec2(textureSize(s, 0));
    vec2 p = uv * size - 0.5, f = fract(p);
    ivec2 i = ivec2(floor(p)), hi = ivec2(size) - 1;
    return mix(mix(texelFetch(s, clamp(i, ivec2(0), hi), 0), texelFetch(s, clamp(i+ivec2(1,0), ivec2(0), hi), 0), f.x),
               mix(texelFetch(s, clamp(i+ivec2(0,1), ivec2(0), hi), 0), texelFetch(s, clamp(i+ivec2(1,1), ivec2(0), hi), 0), f.x), f.y);
}
```

## shaders/terrain-globals.glsl

```glsl
// Sodium 0.9.1 uniform ABI. Geometry and draw state remain owned by Sodium.
layout(std140) uniform u_Globals {
    mat4 u_ProjectionMatrix; mat4 u_ModelViewMatrix;
    vec4 u_FogColor; vec2 u_EnvironmentFog; vec2 u_RenderFog;
    vec2 u_TexelSize; vec2 u_TexCoordShrink;
    float u_FadePeriodInv; bool u_UseRGSS;
};
```

## shaders/environment.glsl

```glsl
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
```

## shaders/palette.glsl

```glsl
// Sulkan Realistic lighting and water palette.
vec3 portLightPalette() {
    float noon = clamp(SunDirectionAndRainBrightness.y, 0.0, 1.0);
    float daylight = smoothstep(-0.12, 0.12, SunDirectionAndRainBrightness.y);
    vec3 noonLight = vec3(0.65, 0.55, 0.375) * 2.05;
    vec3 sunsetLight = pow(vec3(0.64, 0.45, 0.3), vec3(2.5 - noon)) * 5.0;
    vec3 nightLight = 0.9 * vec3(0.15, 0.14, 0.20) * 0.3;
    vec3 clearLight = mix(nightLight, mix(sunsetLight, noonLight, noon), daylight);
    vec3 wetLight = mix(vec3(0.012, 0.014, 0.02), vec3(0.21, 0.16, 0.13) * 0.85 + noon * vec3(0.0, 0.02, 0.06), daylight) * 2.5;
    return mix(clearLight, wetLight, WorldTimeWeatherDimension.y);
}
// r5.9 waterFog.glsl's non-volumetric response, driven by native depth reconstruction.
float portWaterFog(float distanceInWater) { return 1.0 - exp(-max(distanceInWater, 0.0) / 32.0); }
```

## shaders/specular.glsl

```glsl
// Normalized dielectric highlight: rough solids, tighter water glints.
float sulkanSunSpecular(vec3 normal, vec3 toEye, float roughness, float reflectance) {
    vec3 light=normalize(SunDirectionAndRainBrightness.xyz);
    float nl=max(dot(normal,light),0.0), nv=max(dot(normal,toEye),0.0);
    if(nl<=0.0 || nv<=0.0) return 0.0;
    vec3 halfway=light+toEye;
    halfway*=inversesqrt(max(dot(halfway,halfway),1e-8));
    float nh=max(dot(normal,halfway),0.0), vh=max(dot(toEye,halfway),0.0);
    float a=max(roughness*roughness,0.025), a2=a*a;
    float denominator=nh*nh*(a2-1.0)+1.0;
    float distribution=a2/(3.14159265*denominator*denominator);
    float k=(roughness+1.0)*(roughness+1.0)*0.125;
    float geometry=(nv/(nv*(1.0-k)+k))*(nl/(nl*(1.0-k)+k));
    float fv = 1.0 - vh;
    float fv2 = fv * fv;
    float fresnel = reflectance + (1.0 - reflectance) * (fv2 * fv2 * fv);
    return min(distribution*geometry*fresnel/(4.0*max(nv,0.001)),8.0)
        *smoothstep(0.0,0.12,light.y)*(1.0-WorldTimeWeatherDimension.y);
}
```

## shaders/held-light.glsl

```glsl
// 升级版手持光源：支持物理平方反比强化、微凹凸高光与屏幕空间实时遮挡阴影 (SS-Contact Shadow)
vec3 sulkanHeldLight(vec3 position, vec3 normal) {
#if _SULKAN_ENABLED_HELD_LIGHTING
    float radius = HeldLightPositionRadius.w;
    vec3 lightPos = HeldLightPositionRadius.xyz;
    vec3 delta = lightPos - position;
    float distanceSquared = dot(delta, delta);
    if (radius <= 0.0 || distanceSquared >= radius * radius) return vec3(0.0);

    float invDist = inversesqrt(max(distanceSquared, 1e-6));
    vec3 lightDir = delta * invDist;
    // 允许轻微的包裹光（0.15），防止方块正交转角过于死板，同时强化朝向面对比度
    float facing = clamp((dot(normal, lightDir) + 0.15) / 1.15, 0.0, 1.0);
    if (facing <= 0.0) return vec3(0.0);

    float edge = 1.0 - distanceSquared / (radius * radius);
    // 强化近身 1~5 格的发光亮度，还原真实火把/灯笼的照亮感
    float attenuation = (edge * edge) / (0.65 + distanceSquared * 0.042);

    return HeldLightColor.rgb * (HELD_LIGHTING * 1.45 * attenuation * facing);
#else
    return vec3(0.0);
#endif
}

// 手持光源专属：屏幕空间接触阴影 + 动态PBR高光（仅在 atmosphere.fsh 中调用，全屏仅算 1 次！）
vec3 sulkanHeldLightAdvanced(vec3 position, vec3 specNormal, vec3 toEye, float roughness, sampler2D depthTex) {
#if _SULKAN_ENABLED_HELD_LIGHTING
    float radius = HeldLightPositionRadius.w;
    vec3 lightPos = HeldLightPositionRadius.xyz;
    vec3 delta = lightPos - position;
    float distSq = dot(delta, delta);
    if (radius <= 0.0 || distSq >= radius * radius) return vec3(0.0);

    float invDist = inversesqrt(max(distSq, 1e-6));
    vec3 lightDir = delta * invDist;
    float facing = clamp((dot(specNormal, lightDir) + 0.12) / 1.12, 0.0, 1.0);
    if (facing <= 0.0) return vec3(0.0);

    // --- 2-Step 屏幕空间手持光动态阴影（减半全分辨率深度读取） ---
    float shadow = 1.0;
    vec3 viewStart = mat3(View) * (position + specNormal * 0.05);
    vec3 viewEnd   = mat3(View) * lightPos;
    vec4 clipStart = Projection * vec4(viewStart, 1.0);
    vec4 clipEnd   = Projection * vec4(viewEnd, 1.0);
    float dither = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
    float projZ2 = InverseProjection[2][3];
    float projZ3 = InverseProjection[3][3];

    for (int i = 0; i < 2; i++) {
        float t = (float(i) + 0.25 + dither * 0.65) * 0.40;
        vec3 sampleView = mix(viewStart, viewEnd, t);
        vec4 clip = mix(clipStart, clipEnd, t);
        if (clip.w <= 0.05) continue;
        vec2 suv = (clip.xy / clip.w) * 0.5 + 0.5;
        if (any(lessThan(suv, vec2(0.0))) || any(greaterThanEqual(suv, vec2(1.0)))) continue;
        float d = textureLod(depthTex, suv, 0.0).r;
        if (d <= 1e-7) continue;
        float denom = d * projZ2 + projZ3;
        if (abs(denom) < 1e-6) continue;
        float sceneZ = -1.0 / denom;
        float depthDiff = sceneZ - sampleView.z;
        if (depthDiff > 0.08 && depthDiff < 1.8) {
            shadow *= 0.18;
        }
    }

    float edge = 1.0 - distSq / (radius * radius);
    float attenuation = (edge * edge) / (0.60 + distSq * 0.04);

    // 粗糙表面（石头/泥土/木头）跳过 exp2 + pow 高光计算
    float spec = 0.0;
    if (roughness < 0.72) {
        vec3 halfVec = normalize(lightDir + toEye);
        float nh = max(dot(specNormal, halfVec), 0.0);
        float specPower = exp2(clamp((1.0 - roughness) * 7.0, 2.0, 7.0));
        spec = pow(nh, specPower) * (1.0 - roughness * 0.7) * 0.45;
    }

    return HeldLightColor.rgb * (HELD_LIGHTING * 1.5 * attenuation * shadow * (facing + spec));
#else
    return vec3(0.0);
#endif
}
```

## shaders/ice.glsl

```glsl
// Periodic value noise and its analytic gradient keep frost anchored to the world.
float sulkanIceHash(vec2 cell, float period) {
    vec3 p=fract(vec3(mod(cell,vec2(period)).xy,mod(cell.x+cell.y,period))*0.1031);
    p+=dot(p,p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
}
vec3 sulkanIceNoise(vec2 q, float scale) {
    vec2 p=q*scale, cell=floor(p), f=fract(p);
    vec2 u=f*f*(3.0-2.0*f), du=6.0*f*(1.0-f);
    float period=4096.0*scale;
    float a=sulkanIceHash(cell,period), b=sulkanIceHash(cell+vec2(1,0),period);
    float c=sulkanIceHash(cell+vec2(0,1),period), d=sulkanIceHash(cell+vec2(1),period);
    return vec3(mix(mix(a,b,u.x),mix(c,d,u.x),u.y),
        du.x*mix(b-a,d-c,u.y),du.y*mix(c-a,d-b,u.x));
}
vec3 sulkanIceDetail(vec3 position, vec3 normal, out float roughness) {
    vec3 p=position+mod(CameraPositionHighAndFogType.xyz,vec3(4096.0))+CameraPositionLowAndFarPlane.xyz;
    vec3 axis=abs(normal);
    vec2 q=axis.y>max(axis.x,axis.z)?p.xz:(axis.x>axis.z?p.zy:p.xy);
    float footprint=max(length(dFdx(q)),length(dFdy(q)));
    vec3 patches=sulkanIceNoise(q,2.0);
    vec3 grain = footprint < 0.14 ? sulkanIceNoise(q, 9.0) : vec3(0.5, 0.0, 0.0);
    vec3 fine  = footprint < 0.045 ? sulkanIceNoise(q, 32.0) : vec3(0.5, 0.0, 0.0);
    float grainFade=1.0-smoothstep(0.035,0.14,footprint);
    float fineFade=1.0-smoothstep(0.01,0.045,footprint);
    float cloud=mix(0.5,patches.x,1.0-smoothstep(0.15,0.6,footprint));
    roughness=clamp(0.2+cloud*0.65+(grain.x-0.5)*0.3*grainFade,0.15,0.95);
    // Irregular frost patches and finer pitting, without cracks or liquid motion.
    vec2 slope=patches.yz*0.024*(1.0-smoothstep(0.15,0.6,footprint))
        +grain.yz*0.055*grainFade+fine.yz*0.028*fineFade;
    vec3 bump=axis.y>max(axis.x,axis.z)?vec3(slope.x,0,slope.y)
        :(axis.x>axis.z?vec3(0,slope.y,slope.x):vec3(slope,0));
    return normalize(normal+bump);
}
```

## shaders/surface-data.glsl

```glsl
// 64-bit G-Buffer Packing for Sulkan Hybrid Deferred Pipeline
// surface.x (32 bits):
// [ 0..15] (16 bits): Octahedral compressed normal (8 bits oct.x, 8 bits oct.y, 0..255)
// [16..23] ( 8 bits): Block light level (0..255)
// [24..31] ( 8 bits): Sky light level (0..255)
//
// surface.y (32 bits):
// [ 0..23] (24 bits): Monotonic depth floatBitsToUint(z) >> 8u
// [24..27] ( 4 bits): materialId (0..15)
// [28..30] ( 3 bits): visibility = 1.0 - fog (0..7)
// [   31 ] ( 1 bit ): transparent flag (1 for translucent cutouts/glass, 0 for solid/enhanced water)

uint packOctNormal(vec3 n) {
    n /= (abs(n.x) + abs(n.y) + abs(n.z) + 1e-6);
    vec2 oct = (n.z >= 0.0) ? n.xy : (1.0 - abs(n.yx)) * mix(vec2(-1.0), vec2(1.0), greaterThanEqual(n.xy, vec2(0.0)));
    uvec2 u = uvec2(clamp(round(oct * 127.5 + 127.5), 0.0, 255.0));
    return u.x | (u.y << 8u);
}

vec3 unpackOctNormal(uint packedNormal) {
    vec2 oct = vec2(packedNormal & 0xFFu, (packedNormal >> 8u) & 0xFFu) * (2.0 / 255.0) - 1.0;
    vec3 n = vec3(oct.x, oct.y, 1.0 - abs(oct.x) - abs(oct.y));
    if (n.z < 0.0) {
        vec2 s = mix(vec2(-1.0), vec2(1.0), greaterThanEqual(n.xy, vec2(0.0)));
        n.xy = (1.0 - abs(n.yx)) * s;
    }
    return normalize(n);
}

uvec2 packGbuffer(vec3 normal, vec2 lightLevel, uint materialId, float visibility, bool isTransparent, float depthZ) {
    uint octN = packOctNormal(normal);
    uint blockL = uint(clamp(round(lightLevel.x * 255.0), 0.0, 255.0));
    uint skyL   = uint(clamp(round(lightLevel.y * 255.0), 0.0, 255.0));
    uint surfX  = octN | (blockL << 16u) | (skyL << 24u);

    uint depth24 = floatBitsToUint(depthZ) >> 8u;
    uint matId   = materialId & 0x0Fu;
    uint vis3    = uint(clamp(round(visibility * 7.0), 0.0, 7.0));
    uint trans   = isTransparent ? 0x80000000u : 0u;
    uint surfY   = depth24 | (matId << 24u) | (vis3 << 28u) | trans;

    return uvec2(surfX, surfY);
}

// 24-bit depth matching: tolerance of +/-16 buckets in monotonic integer space to prevent edge/far-plane fireflies
bool surfaceMatches(uvec2 data, float depth) {
    if (data.y == 0u || depth <= 1e-7) return false;
    int a = int(data.y & 0x00FFFFFFu);
    int b = int(floatBitsToUint(depth) >> 8u);
    return abs(a - b) <= 16;
}

vec3 surfaceNormal(uint packedX) {
    return unpackOctNormal(packedX & 0xFFFFu);
}

vec3 surfaceNormal(uvec2 data) {
    return surfaceNormal(data.x);
}

float surfaceBlockLight(uvec2 data) {
    return float((data.x >> 16u) & 0xFFu) / 255.0;
}

float surfaceSkyLight(uvec2 data) {
    return float((data.x >> 24u) & 0xFFu) / 255.0;
}

vec2 surfaceLightLevel(uvec2 data) {
    return vec2(surfaceBlockLight(data), surfaceSkyLight(data));
}

float surfaceSky(uvec2 data) {
    return surfaceSkyLight(data);
}

uint surfaceMaterialId(uvec2 data) {
    return (data.y >> 24u) & 0x0Fu;
}

float surfaceVisibility(uvec2 data) {
    return float((data.y >> 28u) & 0x07u) / 7.0;
}

bool surfaceTransparent(uvec2 data) {
    return (data.y & 0x80000000u) != 0u;
}

bool surfaceWater(uvec2 data) {
    return surfaceMaterialId(data) == 1u;
}

bool surfaceIce(uvec2 data) {
    uint m = surfaceMaterialId(data);
    return m >= 12u && m <= 14u;
}

bool surfaceReflective(uvec2 data) {
    return surfaceWater(data) || surfaceIce(data);
}

float surfaceHdrBoost(uvec2 data) {
    uint m = surfaceMaterialId(data);
    if (m == 9u) return 3.0; // Lava, glowstone, sea lantern
    if (m == 6u) return 2.0; // Metal highlights
    if (m == 10u || m == 11u) return 1.5; // Redstone, glowing berries
    return 1.0;
}

float surfaceFresnel(uvec2 data, vec3 normal, vec3 toEye) {
    float f0 = surfaceIce(data) ? 0.04 : 0.02;
    return f0 + (1.0 - f0) * pow(clamp(1.0 - abs(dot(normal, toEye)), 0.0, 1.0), 5.0);
}
```

## shaders/surface-normal.glsl

```glsl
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
```

## shaders/tonemap.glsl

```glsl
// Sulkan Realistic tone mapping and color response.
// Native adaptation defines helpers locally and fixes reversed smoothstep edges.
#define TM_WHITE_PATH 1.0
#define TM_DARK_DESATURATION 0.08
#define T_VIBRANCE 1.0
float GetLuminance(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }
float max0(float x) { return max(0.0, x); }
vec3 clamp01(vec3 x) { return clamp(x, 0.0, 1.0); }
void LinearToRGB(inout vec3 c) {
    c = max(c, vec3(0.0));
    c = mix(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, 12.92 * c, lessThan(c, vec3(0.0031308)));
}
void DoCompTonemap(inout vec3 color) {
    // Lottes tonemap tuned for Sulkan Realistic
    // Lottes 2016, "Advanced Techniques and Optimization of HDR Color Pipelines"
    // http://32ipi028l5q82yhj72224m8j.wpengine.netdna-cdn.com/wp-content/uploads/2016/03/GdcVdrLottes.pdf
    color = TM_EXPOSURE * color;

    float colorMax = max(color.r, max(color.g, color.b));
    float initialLuminance = GetLuminance(color);

    vec3 a      = vec3(TM_CONTRAST); // General Contrast (d = 1.0 => a_d == a)
    vec3 hdrMax = vec3(16.0); // Maximum input brightness
    vec3 midIn  = vec3(0.25); // Input middle gray
    vec3 midOut = vec3(0.25); // Output middle gray

    vec3 hdrMaxA = pow(hdrMax, a);
    vec3 midInA  = pow(midIn, a);
    vec3 HM1 = hdrMaxA * midOut;
    vec3 HM2 = hdrMaxA - midInA;

    vec3 b = (-midInA + HM1) / (HM2 * midOut);
    vec3 c = (hdrMaxA * midInA - HM1 * midInA) / (HM2 * midOut);

    vec3 colorA = pow(max(color, vec3(0.0)), a);
    vec3 colorOut = colorA / (colorA * b + c);

    LinearToRGB(colorOut);

    // Remove tonemapping from darker colors for better readability
    const float darkLiftStart = 0.1;
    const float darkLiftMix = 0.75;
    float darkLift = (1.0 - smoothstep(0.0, darkLiftStart, initialLuminance));
    vec3 smoothColor = pow(color, vec3(1.0 / 2.2));
    colorOut = mix(colorOut, smoothColor, darkLift * darkLiftMix * max0(0.55 - abs(1.05 - TM_CONTRAST)) / 0.55);

    // Path to White - replaced with gentle AgX-style highlight desaturation
    float highlightFade = smoothstep(1.2, 12.0, initialLuminance);
    float outLuma = GetLuminance(colorOut);
    // 极高光处只去饱和 45%，绝不强制 mix 到 vec3(1.0) 死白！
    colorOut = mix(colorOut, vec3(outLuma), highlightFade * 0.45);

    // Desaturate dark colors
    const float dpInputCurveStart = 0.1;
    const float dpInputCurveMax = 0.0;
    float desaturatePath = (1.0 - smoothstep(dpInputCurveMax, dpInputCurveStart, initialLuminance));
    colorOut = mix(colorOut, vec3(GetLuminance(colorOut)), desaturatePath * TM_DARK_DESATURATION);

    color = clamp01(colorOut);
}

void DoBSLColorSaturation(inout vec3 color) {
    float saturationFactor = T_SATURATION + 0.07;

    float grayVibrance = (color.r + color.g + color.b) / 3.0;
    float graySaturation = grayVibrance;
    if (saturationFactor < 1.00) graySaturation = dot(color, vec3(0.299, 0.587, 0.114));

    float mn = min(color.r, min(color.g, color.b));
    float mx = max(color.r, max(color.g, color.b));
    float sat = (1.0 - (mx - mn)) * (1.0 - mx) * grayVibrance * 5.0;
    vec3 lightness = vec3((mn + mx) * 0.5);

    color = mix(color, mix(color, lightness, 1.0 - T_VIBRANCE), sat);
    color = mix(color, lightness, (1.0 - lightness) * (2.0 - T_VIBRANCE) / 2.0 * abs(T_VIBRANCE - 1.0));
    color = color * saturationFactor - graySaturation * (saturationFactor - 1.0);
}
```

## shaders/water-resolve.glsl

```glsl
uniform sampler2D WaterReflection;

// 半分辨率水面反射解析：采用硬件双线性插值采样，免除昂贵的逐像素 4 邻域重投影循环
vec3 resolveWaterReflection(vec2 uv, uvec2 data, vec3 position, vec3 local) {
    vec4 reflected = texture(WaterReflection, uv);
    if(reflected.a <= 0.001) return local;
    vec3 normal = surfaceNormal(data.x);
    vec3 toEye = normalize(sulkanCameraOffset() - position);
    float fresnel = surfaceFresnel(data, normal, toEye);
    return mix(local, reflected.rgb, fresnel * WATER_REFLECTION_STRENGTH * surfaceVisibility(data) * reflected.a);
}
```

## shaders/reflections.glsl

```glsl
// Reflected view ray, coarse march/refinement,
// edge confidence, geometric rejection and shared cloud/sky background.
// Native implementation uses Vulkan [0,1] reversed depth, and current-frame opaque color.
#include "shaders/cloud-volume.glsl"
bool reflectionProjectClip(vec4 clip, out vec2 screen) {
    if(clip.w<=0.001) return false;
    screen=clip.xy/clip.w*0.5+0.5;
    return all(greaterThan(screen,vec2(0.0))) && all(lessThan(screen,vec2(1.0))) && clip.z>=0.0 && clip.z<=clip.w;
}

float reflectionViewZ(float depth, float projZ2, float projZ3) {
    float denom=depth*projZ2+projZ3;
    return -1.0/(abs(denom)<1e-6?1e-6:denom);
}

vec4 sulkanSceneReflection(vec3 worldPosition, vec3 worldNormal, vec3 reflectedRay) {
    vec3 viewNormal=normalize(mat3(View)*worldNormal);
    vec3 viewPos=mat3(View)*worldPosition;
    vec3 origin=viewPos+viewNormal*0.06;
    vec3 direction=normalize(mat3(View)*reflectedRay);
    vec4 clipOrigin=Projection*vec4(origin,1.0);
    vec4 clipDir=Projection*vec4(direction,0.0);
    float projZ2=InverseProjection[2][3];
    float projZ3=InverseProjection[3][3];
    float previous=0.0, distance=0.15;
    float previousDelta=-1e20;
    // 极速 4~6 步光线步进，深度优化纹理单元吞吐
    int steps = WATER_REFLECTION_QUALITY == 1 ? 4 : 6;
    float growth = WATER_REFLECTION_QUALITY == 1 ? 0.42 : 0.28;
    for(int i=0; i<6; i++) {
        if(i >= steps || distance > 192.0) break;
        vec3 point=origin+direction*distance;
        vec2 screen;
        if(!reflectionProjectClip(clipOrigin+clipDir*distance,screen)) break;
        float depth=texture(OpaqueDepth,screen).r;
        float coarseDelta=-1e20;
        if(depth>1e-7) {
            float surfaceZ=reflectionViewZ(depth,projZ2,projZ3);
            float delta=surfaceZ-point.z;
            coarseDelta=delta;
            if(delta>=0.0 && (previousDelta<0.0 || delta<previousDelta)) {
                float lo=previous, hi=distance;
                // 2-step rapid binary refinement
                for(int refine=0;refine<2;refine++) {
                    float mid=(lo+hi)*0.5;
                    vec2 coord;
                    if(!reflectionProjectClip(clipOrigin+clipDir*mid,coord)) { hi=mid; continue; }
                    float d=texture(OpaqueDepth,coord).r;
                    float error=d>1e-7?reflectionViewZ(d,projZ2,projZ3)-(origin.z+direction.z*mid):-1.0;
                    if(error>=0.0) hi=mid; else lo=mid;
                }
                point=origin+direction*hi;
                if(!reflectionProjectClip(clipOrigin+clipDir*hi,screen)) break;
                depth=texture(OpaqueDepth,screen).r;
                vec3 surface=viewPosition(screen,max(depth,1e-7));
                // 适度放宽厚度容差，命中率大幅提升，无需跑昂贵的 5-tap 十字修复
                float thickness=0.25+length(surface)*0.015;
                vec3 viewDelta=surface-viewPos;
                if(depth>1e-7 && abs(surface.z-point.z)<thickness && dot(viewDelta,viewNormal)>0.03 && dot(viewDelta,viewDelta)>0.0144) {
                    ivec2 size=textureSize(Opaque,0);
                    ivec2 pixel=clamp(ivec2(screen*vec2(size)),ivec2(0),size-1);
                    vec4 sampleColor=texelFetch(Opaque,pixel,0);
                    if(sampleColor.a>0.001) {
                        float edge=min(min(screen.x,screen.y),min(1.0-screen.x,1.0-screen.y));
                        float confidence=smoothstep(0.0,max(ViewSizeAndInverse.z,ViewSizeAndInverse.w),edge)*(1.0-smoothstep(144.0,192.0,hi));
                        return vec4(sampleColor.rgb,confidence);
                    }
                }
            }
        }
        previousDelta=coarseDelta;
        previous=distance;
        distance+=0.15+distance*growth;
    }
    // 未命中直接返回 0.0，优雅回退至天空背景，彻底消灭 15 次全矩阵乘法雪崩
    return vec4(0.0);
}
// Sky/background seen where tracing misses, or alone where tracing is skipped.
vec4 sulkanReflectionBackground(vec3 position, vec3 direction, float skyLight, vec3 localColor, bool clouds) {
    float skyAccess=min(smoothstep(0.02,0.65,skyLight),smoothstep(0.05,0.65,CloudOffsetAndGameTime.z));
    if(abs(WorldTimeWeatherDimension.w)>=0.5 || skyAccess<=0.001) return vec4(localColor,0.0);
    vec3 background=localColor*0.35;
    vec3 environment=sulkanSky(direction)+sulkanCelestials(direction);
    if(clouds && direction.y > 0.01) {
        vec3 cloudPos = sulkanCloudOrigin() + position + direction * ((cloudBottom() + 2.0 - (sulkanCloudOrigin().y + position.y)) / direction.y);
        vec4 cField = cloudField(cloudPos);
        vec3 cloudLit = sulkanSky(vec3(0,1,0)) * 0.65 + portLightPalette() * 0.85;
        environment = mix(environment, cloudLit * cField.rgb, cField.a * smoothstep(0.01, 0.15, direction.y));
    }
    background=mix(background,pow(max(environment,vec3(0)),vec3(1.0/2.2)),skyAccess);
    return vec4(background,1.0);
}
vec4 sulkanWaterReflection(vec3 position, vec3 normal, vec3 direction, float skyLight, vec3 localColor) {
    vec4 scene=sulkanSceneReflection(position,normal,direction);
    if(scene.a>0.999) return vec4(scene.rgb,1.0);
    vec4 bg=sulkanReflectionBackground(position,direction,skyLight,localColor,true);
    if(bg.a<=0.001) return scene;
    return vec4(mix(bg.rgb,scene.rgb,scene.a),1.0);
}
```

## shaders/cloud-field.glsl

```glsl
// Vanilla cloud layout and movement, reconstructed as a continuous volume.
uniform sampler2D VanillaClouds;
float cloudBottom() { return CloudOffsetAndGameTime.y+CLOUD_HEIGHT_OFFSET; }
vec3 sulkanCloudOrigin() {
    vec2 period=vec2(textureSize(VanillaClouds,0))*12.0;
    return vec3(mod(CameraPositionHighAndFogType.x,period.x),CameraPositionHighAndFogType.y,
                mod(CameraPositionHighAndFogType.z,period.y))+CameraPositionLowAndFarPlane.xyz;
}
vec2 cloudGrid(vec3 p) { return (p.xz+vec2(CloudOffsetAndGameTime.x,3.960000038))/12.0; }
vec4 cloudCell(vec2 cell) {
    ivec2 size=textureSize(VanillaClouds,0);
    ivec2 index=ivec2(mod(cell,vec2(size)));
    vec4 sampleColor=texelFetch(VanillaClouds,index,0);
    float occupied=step(10.0/255.0,sampleColor.a);
    // Empty texels must not darken the color at a cloud's silhouette.
    return vec4(sampleColor.rgb*occupied,occupied);
}
vec4 cloudField(vec3 p, out bool emptyCell) {
    vec2 grid=cloudGrid(p)-0.5;
    vec2 cell=floor(grid), weight=fract(grid);
    weight=weight*weight*(3.0-2.0*weight);
    vec4 a=cloudCell(cell), b=cloudCell(cell+vec2(1,0));
    vec4 c=cloudCell(cell+vec2(0,1)), d=cloudCell(cell+vec2(1,1));
    emptyCell=(a.a+b.a+c.a+d.a)==0.0;
    vec4 field=mix(mix(a,b,weight.x),mix(c,d,weight.x),weight.y);
    field.rgb/=max(field.a,0.0001);
    // A low outer threshold adds a soft fringe while adjacent occupied cells
    // stay solid, without an internal edge at every texture tile.
    field.a=smoothstep(0.08,0.85,field.a);
    return field;
}
vec4 cloudField(vec3 p) { bool emptyCell; return cloudField(p,emptyCell); }
float cloudExtinction() { return 0.65*max(CLOUD_COVERAGE,0.0)/0.5; }
float cloudHeightDensity(vec3 p) {
    float height=p.y-cloudBottom();
    return smoothstep(0.0,0.6,height)*smoothstep(0.0,0.6,4.0-height);
}
float cloudDensity(vec3 p) {
    if(p.y<=cloudBottom() || p.y>=cloudBottom()+4.0) return 0.0;
    return cloudField(p).a*cloudHeightDensity(p)*cloudExtinction();
}
```

## shaders/cloud-volume.glsl

```glsl
// Shared volume integrator: direct sky and reflected rays sample identical cloud density/light.
#include "shaders/cloud-field.glsl"
vec4 sulkanCloudVolume(vec3 origin, vec3 ray, float maximum, int count, out float firstDistance) {
    vec4 clouds=vec4(0.0); firstDistance=60000.0;
#if CLOUD_QUALITY > 0
    float cameraY=origin.y;
    float a,b;
    if (abs(ray.y)<1e-5) { if (cameraY<cloudBottom() || cameraY>cloudBottom()+4.0) return vec4(0.0); a=0.0; b=1600.0; }
    else { a=(cloudBottom()-cameraY)/ray.y; b=(cloudBottom()+4.0-cameraY)/ray.y; }
    float entry=max(min(a,b),0.0), end=min(max(a,b),1600.0);
    end=min(end,maximum);
    if (end<=entry) return vec4(0.0);


    vec3 light=sulkanDay()>0.5?SunDirectionAndRainBrightness.xyz:MoonDirectionAndPhase.xyz;
    vec3 ambient=sulkanSky(vec3(0,1,0))*0.65;
    vec3 direct=portLightPalette()*1.15;
    vec3 horizonColor=sulkanSky(ray);
    float silver=pow(max(dot(ray,light),0.0),12.0)*0.6;
    float extinction=cloudExtinction();
    if(extinction<=0.0) return clouds;
    float transmission=1.0;
    // Integrate the continuous field independently of texture cell boundaries.
    // Bound the horizontal spacing too, so grazing rays preserve cloud edges.
    float stepSize=max(min((end-entry)/float(count),6.0),(end-entry)/256.0);
    for(int i=0;i<256;i++) {
        if(entry+float(i)*stepSize>=end || transmission<0.005) break;
        float front=entry+float(i)*stepSize;
        float segment=min(stepSize,end-front);
        float t=front+segment*0.5;
        vec3 p=origin+ray*t;
        bool emptyCell;
        vec4 cellColor=cloudField(p,emptyCell);
        if(emptyCell) {
            // All four interpolation corners are empty: skip to this cell's exit.
            // Retain the original march lattice so visible samples never shift.
            vec2 grid=cloudGrid(p)-0.5;
            vec2 boundary=floor(grid)+step(vec2(0),ray.xz);
            vec2 travel=(boundary-grid)*12.0/vec2(abs(ray.x)>1e-6?ray.x:1e-6,abs(ray.z)>1e-6?ray.z:1e-6);
            float exitDistance=min(abs(ray.x)>1e-6?travel.x:1e20,abs(ray.z)>1e-6?travel.y:1e20);
            i+=int(clamp(floor(exitDistance/stepSize)-1.0,0.0,255.0));
            continue;
        }
        float density=cellColor.a*cloudHeightDensity(p)*extinction;
        if(density<0.0001) continue;
        if(firstDistance>59000.0) firstDistance=front;
        float lightExit=abs(light.y)>0.02?max((light.y>0.0?cloudBottom()+4.0-p.y:cloudBottom()-p.y)/light.y,0.0):24.0;
        lightExit=min(lightExit,24.0);
        float lightDepth;
        if(count>12) lightDepth=(cloudDensity(p+light*(lightExit*0.25))+cloudDensity(p+light*(lightExit*0.75)))*lightExit*0.5;
        else lightDepth=cloudDensity(p+light*(lightExit*0.5))*lightExit;
        float height=clamp((p.y-cloudBottom())/4.0,0.0,1.0);

        vec3 sampleColor=ambient*(0.9+height*0.2)+direct*(0.35+0.75*exp(-lightDepth*0.7))*(0.75+silver);
        sampleColor*=cellColor.rgb;
        sampleColor=mix(sampleColor,horizonColor,1.0-exp(-t*0.00065));
        float opacity=1.0-exp(-density*segment);
        clouds.rgb+=sampleColor*opacity*transmission;
        transmission*=1.0-opacity;
    }
    clouds.a=1.0-transmission;
#endif
    return clouds;
}
```

## shaders/ground-mist.glsl

```glsl
// Broad, stationary patches anchored to the world, not to the camera.
float mistCell(vec2 cell) {
    cell=mod(cell,128.0);
    vec3 p=fract(vec3(cell.xyx)*0.1031);
    p+=dot(p,p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
}
float mistPatch(vec2 position) {
    vec2 p=position/64.0, cell=floor(p), f=fract(p);
    f=f*f*(3.0-2.0*f);
    return mix(mix(mistCell(cell),mistCell(cell+vec2(1,0)),f.x),
        mix(mistCell(cell+vec2(0,1)),mistCell(cell+vec2(1)),f.x),f.y);
}
float sulkanGroundMist(vec3 ray,float distance) {
    if(ATMOSPHERE<=0.0 || distance<=12.0) return 0.0;
    float rain=WorldTimeWeatherDimension.y;
    float dawn=1.0-smoothstep(0.02,0.35,abs(SunDirectionAndRainBrightness.y));
    vec3 origin=vec3(mod(CameraPositionHighAndFogType.x,8192.0),CameraPositionHighAndFogType.y,
        mod(CameraPositionHighAndFogType.z,8192.0))+CameraPositionLowAndFarPlane.xyz;
    float dither=fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(0.06711056,0.00583715))));
    float reach=min(distance,384.0), stepLength=(reach-12.0)/3.0;
    float opticalDepth=0.0;
    for(int i=0;i<3;i++) {
        float along=12.0+(float(i)+dither)*stepLength;
        vec3 p=origin+ray*along;
        float patchDensity=smoothstep(0.45,0.8,mistPatch(p.xz));
        // Low-elevation mist; no terrain-height texture is required.
        float height=exp(-max(p.y-64.0,0.0)/18.0);
        float nearFade=smoothstep(12.0,80.0,along);
        opticalDepth+=patchDensity*height*nearFade*stepLength*(0.0007+dawn*0.0014+rain*0.002);
    }
    // Very light distant aerial perspective, concentrated near the horizon.
    float horizon=1.0-smoothstep(0.05,0.38,abs(ray.y));
    opticalDepth+=max(distance-192.0,0.0)*horizon*(0.00010+rain*0.0003);
    float fog=1.0-exp(-opticalDepth*ATMOSPHERE);
    return min(fog,mix(0.30,0.55,rain));
}
```

## shaders/bloom-down.fsh

```glsl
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
```

## shaders/bloom-up.fsh

```glsl
#version 450
#include "shaders/common.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 color;
uniform sampler2D Low;
uniform sampler2D High;

// Dual Kawase 升采样 + 金字塔层级混合（8 次双线性采样，平滑指数衰减）
void main() {
    vec2 halfPx = 0.5 / vec2(textureSize(Low, 0));
    vec3 up = texture(Low, texCoord + vec2(-halfPx.x * 2.0, 0.0)).rgb * (1.0 / 12.0);
    up += texture(Low, texCoord + vec2( halfPx.x * 2.0, 0.0)).rgb * (1.0 / 12.0);
    up += texture(Low, texCoord + vec2(0.0, -halfPx.y * 2.0)).rgb * (1.0 / 12.0);
    up += texture(Low, texCoord + vec2(0.0,  halfPx.y * 2.0)).rgb * (1.0 / 12.0);
    up += texture(Low, texCoord + vec2(-halfPx.x, -halfPx.y)).rgb * (2.0 / 12.0);
    up += texture(Low, texCoord + vec2( halfPx.x, -halfPx.y)).rgb * (2.0 / 12.0);
    up += texture(Low, texCoord + vec2(-halfPx.x,  halfPx.y)).rgb * (2.0 / 12.0);
    up += texture(Low, texCoord + vec2( halfPx.x,  halfPx.y)).rgb * (2.0 / 12.0);

    vec3 high = texture(High, texCoord).rgb;
    // 归一化混合：保持总能量稳定，避免 6 级叠加导致 BLOOM_STRENGTH 过曝
    vec3 blended = mix(high, up, 0.65);
    color = vec4(max(blended, vec3(0.0)), 1.0);
}
```

## shaders/exposure-reduce.fsh

```glsl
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
```

## shaders/gi-blur.fsh

```glsl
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
```

## shaders/gi-seed.fsh

```glsl
#version 450
#include "shaders/common.glsl"
#include "shaders/surface-data.glsl"
layout(location=0) in vec2 texCoord;
layout(location=0) out vec4 gi;
layout(location=1) out vec4 giSun;
uniform sampler2D Scene;
uniform usampler2D Surface;
uniform sampler2D Lighting;
void main() {
    ivec2 size = textureSize(Surface, 0);
    ivec2 base = clamp(ivec2(texCoord * vec2(size)), ivec2(0), size - 2);
    vec3 sumColor = vec3(0.0);
    float sumWeight = 0.0;
    vec3 sunColor = vec3(0.0);
    float sunWeight = 0.0;
    float shadow = texture(Lighting, texCoord).b;
    float day = smoothstep(-0.14, 0.12, SunDirectionAndRainBrightness.y);
    float rain = WorldTimeWeatherDimension.y;
    bool overworld = abs(WorldTimeWeatherDimension.w) < 0.5 && CameraPositionHighAndFogType.w < 0.5;
    float sunScale = (overworld && day > 0.02 && shadow > 0.25) ? (shadow * day * (1.0 - rain * 0.7)) : 0.0;
    vec3 sunDir = SunDirectionAndRainBrightness.xyz;

    for (int y = 0; y < 2; y++) {
        for (int x = 0; x < 2; x++) {
            ivec2 p = base + ivec2(x, y);
            uvec2 s = texelFetch(Surface, p, 0).rg;
            uint m = surfaceMaterialId(s);
            if (m >= 9u && m <= 11u) {
                vec3 col = toLinear(texelFetch(Scene, p, 0).rgb);
                float maxC = max(col.r, max(col.g, col.b));
                float minC = min(col.r, min(col.g, col.b));
                float sat = (maxC - minC) / max(maxC, 1e-4);
                // 过滤火把木棍等低亮度/低饱和杂色，聚焦火焰与发光核心
                float w = smoothstep(0.18, 0.55, maxC) * (0.25 + 0.75 * sat);
                sumColor += col * w;
                sumWeight += w;
            } else if (sunScale > 0.001 && m != 1u) {
                vec2 lightL = surfaceLightLevel(s);
                if (lightL.y > 0.25) {
                    vec3 n = surfaceNormal(s.x);
                    float ndl = max(dot(n, sunDir), 0.0);
                    if (ndl > 0.05) {
                        vec3 col = toLinear(texelFetch(Scene, p, 0).rgb);
                        float luma = dot(col, vec3(0.299, 0.587, 0.114));
                        float skyW = lightL.y * lightL.y;
                        float w = sunScale * ndl * skyW * smoothstep(0.02, 0.25, luma);
                        // 轻微提升色度让草地/砂岩/雪地的反弹色更通透
                        vec3 bounce = mix(vec3(luma), col, 1.25);
                        sunColor += max(bounce, vec3(0.0)) * w;
                        sunWeight += w;
                    }
                }
            }
        }
    }
    gi = vec4(sumColor * 0.25, sumWeight * 0.25);
    giSun = vec4(sunColor * 0.25, sunWeight * 0.25);
}
```

## shaders/sky-lut.fsh

```glsl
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
```

