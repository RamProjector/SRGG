# AAA-Level Visual Direction on Accessible Hardware

**Status:** Proposed visual and technical direction; not a measured performance claim.  
**Goal:** Deliver a distinctive, premium, cinematic 3D presentation without making high-end enthusiast GPUs or hardware ray tracing mandatory.

## 1. Product promise

Seedrift should aim for **AAA-quality art direction and presentation**, not AAA-scale brute-force rendering. The target is a visually rich world with:
- memorable silhouettes and creature designs;
- convincing material response and surface detail;
- layered atmospheric depth;
- dense but carefully composed environments;
- cinematic framing, animation, sound, and effects;
- strong lighting hierarchy, especially bioluminescence;
- stable frame pacing on modest supported hardware.

No honest engineering plan can promise maximum settings and high frame rates on every low-end GPU. We can promise that visual identity is not sacrificed at lower presets, and that high perceived quality does not rely on ray tracing or huge polygon counts.

## 2. The visual strategy: spend detail by screen-space importance

### Hero range
For the player, important creatures, interactive samples, and nearby landmarks:
- highest authored mesh LOD;
- detailed normal/roughness/ORM material response;
- carefully controlled subsurface/translucency-like effects where renderer supports them;
- full skeletal deformation and high-quality animation;
- selective decals and contact detail;
- a small number of carefully placed dynamic lights;
- local effects with controlled particle counts.

### Mid range
- simplified mesh and material variants;
- fewer bones/animation updates or baked animation where acceptable;
- reduced shadow casting;
- clustered ambient motion;
- cheaper shaders without expensive layered detail.

### Far range
- HLOD, impostors, simplified silhouettes, and grouped vegetation;
- emissive color fields and atmospheric composition;
- no per-organism AI or physics;
- no unique high-cost materials;
- no dynamic shadows for ambient population.

This is not simply “turn down graphics with distance.” It is an authored transition between representations that preserves the shape, color language, and motion that make Kharon recognizable.

## 3. Kharon's visual identity is a performance advantage

Kharon is sunless and bioluminescent. Build the lighting language around that:
- emissive materials create the visual source of glow;
- only selected nearby emitters cast real light;
- shadow-casting lights are rare, intentional hero elements;
- fog/atmosphere is layered and bounded, not a full-screen expensive volumetric requirement;
- color contrast, silhouettes, reflected/emitted color, and animation carry much of the mood;
- four-minute pulses can coordinate emissive intensity and authored environmental response without requiring every light to be a dynamic light.

A world can feel luminous without every glowing object becoming a shadow-casting OmniLight. This is especially important because the current Compatibility renderer has a limited per-mesh light budget.

## 4. Material quality without excessive shader cost

Create a small, consistent material language:
- shared master shaders/material families;
- texture atlases or arrays where appropriate;
- packed ORM maps;
- normal maps for hero assets and selected mid-range assets;
- detail normals only where screen-space size justifies them;
- distance variants that remove expensive normal/detail/refraction features;
- restrained transparency to avoid overdraw;
- roughness variation and silhouette detail to avoid a plastic appearance.

A high-resolution texture does not automatically produce a high-quality asset. Art direction, UVs, roughness, shape, and lighting are equally important.

## 5. Geometry and animation

- Author clean high/medium/low meshes for hero creatures and important props.
- Use Godot import-time mesh LOD as a baseline, then manually inspect silhouette transitions.
- Use visibility ranges/HLOD for entire environmental groups and impostors.
- Partition MultiMeshes spatially; do not put an entire biome into one huge batch.
- Keep collision geometry simpler than render geometry.
- Use GPU-driven or shader animation for decorative foliage and ambient motion.
- Reserve full skeletal animation for nearby actors; distant life can use cheaper loops or impostors.
- Use animation LOD: reduce update frequency and bone counts when the actor occupies few pixels.

## 6. Atmosphere and post-processing

Visual priority order:
1. composition, silhouette, material values, and color;
2. stable exposure and readable contrast;
3. fog/atmospheric depth appropriate to the scene;
4. selective bloom/glow treatment;
5. optional screen-space effects.

Do not make the image depend on expensive effects. Provide a strong baseline without depth of field, motion blur, screen-space reflections, or heavy volumetrics. Add optional effects only after profiling the chosen renderer and target hardware.

## 7. Renderer decision

Do not switch renderers simply because Forward+ has more features. Godot's renderer documentation distinguishes Compatibility (older/low-end hardware), Mobile, and Forward+ (newer hardware). Compatibility is currently configured and should remain the guaranteed broad-reach path until evidence shows it cannot deliver required visuals.

A possible future strategy is a tested renderer tier:
- Compatibility: broadest support, carefully authored lighting and material effects;
- Mobile: only if its Vulkan feature/performance trade-off benefits a verified device class;
- Forward+: optional high-end enhancements, never required for core art direction.

However, Godot's renderer selection is a project/export decision and switching renderers is not automatically a per-user graphics preset. Do not promise runtime renderer switching unless a tested architecture supports it.

## 8. Resolution strategy

Keep output resolution independent from 3D internal render resolution. Test:
- native 1080p;
- 900p or 720p internal rendering with upscaling;
- lower render scale for integrated GPUs;
- UI rendered at output resolution for crisp text.

Godot 4.3 documentation describes viewport 3D scaling options, but the exact upscaler availability differs by engine version and renderer. Do not claim FSR2/modern temporal upscaling is available in the current 4.3 Compatibility configuration without implementation and verification. Use supported spatial scaling first; evaluate third-party integrations only if licensing, maintenance, renderer compatibility, and visual artifacts are understood.

## 9. Quality presets must preserve art direction

| Setting | Low | Balanced | High | Ultra (optional) |
|---|---|---|---|---|
| Output | User-selected | User-selected | User-selected | User-selected |
| Internal 3D scale | Lower | Medium/high | Native | Native or supersampled |
| Geometry | Aggressive LOD | Balanced LOD | Higher LOD distances | Highest authored LOD |
| Ambient density | Reduced visual instances | Moderate | Dense | Densest validated |
| Dynamic lights | Hero only | Hero + limited local | More local sources | Still strictly capped |
| Shadows | Short distance / low resolution | Medium | High, selective | Highest validated |
| Materials | Simplified distance variants | Standard | Full hero materials | Full hero materials |
| Post effects | Minimal | Selective | Optional set | Optional set |
| Simulation | Same authoritative outcomes | Same | Same | Same |

Graphics presets must not silently change mission outcomes, population totals, or the authoritative simulation. Simulation fidelity can have separate bounded settings, with deterministic rules.

## 10. The cost model we must measure

A scene can be GPU-bound, CPU-bound, fill-rate-bound, memory-bandwidth-bound, or driver-bound. Do not optimize only polygon count.

Measure per representative scene:
- frame time p50/p95/p99;
- GPU and CPU frame time;
- draw calls and state changes;
- visible triangles and instances;
- shadow-casting lights and shadow-map cost;
- transparent screen coverage/overdraw;
- texture and mesh memory;
- shader compilation/stutter;
- animation/skinning cost;
- terrain mesh rebuild and upload cost;
- physics and AI separately.

A 60 FPS target allows 16.67 ms per frame. If GPU time is 22 ms while CPU time is 5 ms, reducing AI will not solve the GPU bottleneck. If main-thread time is 20 ms, lowering texture resolution may not solve it either.

## 11. Art production is part of optimization

A premium result requires authored assets and iteration, not just technical settings:
- visual bible with palette, shape language, material families, and scale rules;
- hero asset list (player, key fauna, major landmarks, signature flora);
- consistent high/medium/low asset pipeline;
- texture memory budgets and compression rules;
- animation quality standards and distance behavior;
- lighting studies for each biome;
- representative screenshots captured on minimum and recommended hardware.

Procedural generation should create variation within designed constraints, not replace deliberate composition. A thousand random props do not equal a believable ecosystem.

## 12. Acceptance criteria

This goal is not achieved until:
- a representative biome looks polished at minimum and high presets;
- hero creatures retain recognizable silhouette/material quality at minimum preset;
- no ray tracing is required;
- Linux and Windows builds render consistently on the declared GPU matrix;
- low-spec frame-time targets pass sustained benchmarks;
- visual LOD transitions do not pop distractingly;
- dense scenes remain bounded in draw calls, overdraw, lighting, and memory;
- screenshots and benchmark captures document the actual tested build.

## 13. Godot references

- [Godot 4.3 renderer feature list](https://docs.godotengine.org/en/4.3/about/list_of_features.html)
- [Godot renderer comparison](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html)
- [Godot 4.3 mesh LOD](https://docs.godotengine.org/en/4.3/tutorials/3d/mesh_lod.html)
- [Godot 4.3 visibility ranges/HLOD](https://docs.godotengine.org/en/4.3/tutorials/3d/visibility_ranges.html)
- [Godot 4.3 3D optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/optimizing_3d_performance.html)
- [Godot 4.3 MultiMesh](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multimesh.html)
- [Godot 4.3 viewport scaling](https://docs.godotengine.org/en/4.3/classes/class_viewport.html)
