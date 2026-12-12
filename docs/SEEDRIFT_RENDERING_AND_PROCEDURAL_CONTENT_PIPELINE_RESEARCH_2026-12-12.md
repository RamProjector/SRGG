# Seedrift Rendering and Procedural Content Pipeline Research

**Date:** 2026-12-12  
**Status:** Research and architecture proposal; no renderer implementation claimed  
**Repository scope:** Existing PR #97 only  
**Target:** Rust desktop engine, low-end capable, GPU acceleration optional

## 1. Research question

How can Seedrift approach high-end visual quality while retaining compact distribution, bounded memory use, low-end compatibility, and procedural planetary scale?

The answer is not to make every asset procedural or to move every operation to the GPU. The engine needs a hybrid content pipeline, a renderer with capability tiers, and explicit budgets that separate CPU submission, GPU execution, memory bandwidth, asset storage, and generation latency.

The target is high perceptual quality per byte and per unit of runtime work, not the smallest executable at any cost.

## 2. Findings from current graphics standards and samples

### 2.1 Texture distribution and runtime representation are different layers

KTX 2.0 provides a container for GPU textures, mip levels, metadata, and streaming. Basis Universal can provide a supercompressed transmission representation that is transcoded at runtime to a GPU-native compressed format supported by the target device.

This separates:
- **Distribution representation:** compact, portable content shipped with the game.
- **Runtime GPU representation:** a format the device can sample efficiently.
- **Residency representation:** only the mip levels and texture pages needed at the current quality and view are resident.

This can reduce distribution size and GPU memory compared with shipping ordinary PNG/JPEG assets and expanding everything to uncompressed pixels. It does not eliminate transcoding time, texture residency costs, or the need to measure quality and memory on actual devices.

KTX references:
- Khronos KTX 2.0 specification: https://registry.khronos.org/KTX/specs/2.0/ktxspec.v2.html
- Khronos KTX overview: https://www.khronos.org/ktx/
- Khronos Vulkan Basis Universal sample: https://docs.vulkan.org/samples/latest/samples/performance/texture_compression_basisu/README.html
- Khronos 3D Formats KTX developer guide: https://github.com/KhronosGroup/3D-Formats-Guidelines/blob/main/KTXDeveloperGuide.md

**Seedrift implication:** define an engine-owned texture asset manifest and loader contract first. Keep KTX2/Basis as a candidate import/distribution path behind an adapter; do not make the Rust simulation core depend on it, and do not commit to one runtime texture format before profiling desktop target GPUs.

### 2.2 GPU-driven rendering can reduce CPU submission overhead

Khronos' Vulkan multi-draw-indirect sample compares CPU-generated draw submission with GPU-generated indirect commands and GPU frustum culling. It demonstrates how the GPU can determine visibility and populate indirect draw commands, reducing repeated CPU-side command preparation and resource binding.

References:
- Khronos Vulkan multi-draw-indirect performance sample: https://docs.vulkan.org/samples/latest/samples/performance/multi_draw_indirect/README.html
- Vulkan performance sample index: https://docs.vulkan.org/samples/latest/samples/performance/README.html
- Khronos Vulkan tutorial on multi-draw indirect: https://docs.vulkan.org/tutorial/latest/Advanced_Vulkan_Compute/07_GPU_Driven_Pipelines/04_multi_draw_indirect_mdi.html

GPU-driven rendering is not a universal speedup. It shifts visibility and submission work; it does not make vertex processing, fragment shading, overdraw, bandwidth, or excessive geometry free. Feature support and driver quality vary. A CPU-driven fallback remains necessary.

**Seedrift implication:** design render extraction around batches and visibility records so either CPU or GPU can build the final draw list. Add GPU-generated indirect commands only after a representative scene demonstrates CPU submission pressure.

### 2.3 Mesh/amplification shaders are an optional advanced path

AMD GPUOpen describes amplification/mesh shader uses including meshlet/instance culling, dynamic LOD selection, and work amplification for procedural geometry.

Reference:
- AMD GPUOpen, From vertex shader to mesh shader: https://gpuopen.com/learn/mesh_shaders/mesh_shaders-from_vertex_shader_to_mesh_shader/

These features are useful candidates for high-end devices, but they must not become the baseline geometry path. Older or integrated GPUs may not support the required capabilities or may have weaker implementations.

**Seedrift implication:** retain a conventional vertex/index-buffer path. Treat mesh shaders as an optional renderer capability, not an engine-wide content requirement.

## 3. Proposed engine boundaries

The renderer must consume presentation data derived from authoritative world state. It must not become the owner of geology, ecology, material truth, or organism state.

Recommended flow:

1. **World simulation:** produces authoritative terrain, material, atmosphere, organism and weather state.
2. **Presentation extraction:** converts relevant state into render instances, surface descriptors, visibility bounds, animation parameters and audio cues.
3. **Content generation:** creates bounded derived meshes, texture tiles, impostors and procedural variations from stable inputs and generator versions.
4. **Residency manager:** tracks CPU and GPU resources, prioritizes visible/nearby content, enforces budgets and evicts reconstructible data.
5. **Renderer backend:** submits work through a CPU baseline or optional GPU-driven path.
6. **Frame presentation:** resolves lighting, atmosphere, post-processing and display output.

The renderer may cache derived products, but caches are disposable. Cache loss must never change authoritative world state or save data.

## 4. Geometry strategy

Use multiple representations based on projected contribution and generation cost:

- **Authoritative surface representation:** stable world-space sampling and edit authority; independent of render mesh topology.
- **Near-field geometry:** higher tessellation and detail where silhouette, collision-adjacent appearance, or close inspection requires it.
- **Mid-field geometry:** coarser patches and reusable instances.
- **Far-field geometry:** low-cost planetary/biome summaries, horizon meshes, or impostors where the error is not perceptible.
- **Sub-pixel content:** omit or aggregate when it contributes no stable visible signal.

LOD selection should use projected screen-space error or projected object size, with hysteresis to avoid rapid switching. Distance is an input, not the only decision variable. Planetary curvature, camera projection, surface orientation, and silhouette importance must be considered.

Geometry generation must have deterministic inputs, bounded output, cancellation/obsolete-result handling, and explicit CPU/memory limits. Reuse generated patch results while their source revision remains valid. Terrain edits invalidate only dependent derived products.

Do not select cube-sphere, clipmap, quadtree, meshlet, or voxel architecture based on visual appeal alone. The existing planar clipmap, cube-sphere prototype and radial implicit field have different topology and authority gaps; preserve the documented migration gates until seam behavior, collision, edits, streaming and low-end performance are proven together.

## 5. Material and surface strategy

Avoid a separate unique high-resolution texture for every procedural surface variation.

Represent reusable materials with compact parameters and shared texture inputs:
- base reflectance/albedo;
- roughness and normal response;
- physically meaningful surface class;
- local moisture/wetness;
- temperature/frost/snow state;
- weathering, erosion and biological coverage;
- scale and variation controls.

The world model owns state such as wetness, temperature, snow cover, or material composition. Shaders visualize that state; they do not invent authoritative physical changes.

Use authored texture sets for distinctive materials and high-value close-up surfaces. Use procedural layering and parameter variation for large families of terrain, soil, rock, bark and foliage. Avoid relying on high-frequency shader noise to disguise repetition; it can create temporal instability, aliasing and expensive sampling.

Texture residency should be mip-aware and budgeted. A texture's compressed file size, transcoded GPU allocation, mip-chain allocation and temporary staging memory are separate measurements.

## 6. Vegetation and repeated natural objects

Vegetation is a strong candidate for procedural instancing because large populations share species-level structure while varying by age, local conditions and deterministic identity.

Recommended representation:
- species-level reusable geometry/material definitions;
- deterministic instance identity and placement;
- compact per-instance variation parameters;
- age/health/seasonal state supplied by biology;
- instanced near/mid-field representations;
- aggregated ground cover or impostors at distance.

Do not generate a unique full mesh for every plant if a shared mesh plus parameters is visually sufficient. Conversely, do not force a single low-detail mesh to represent every species. Silhouette and leaf architecture are perceptually important; maintain a small set of high-quality species archetypes and controlled variation.

Animation should be layered by relevance: detailed wind/interaction response nearby, simplified coherent motion at distance, and static or aggregated representations remotely. Visual animation must not change ecological state.

## 7. Lighting and atmosphere

Visual quality is strongly affected by coherent large-scale lighting and atmosphere, not only asset polygon count.

Prioritize:
- stable physically interpretable sun/sky inputs;
- atmospheric scattering and horizon behavior;
- cloud and fog depth cues;
- shadow quality scaled by hardware;
- water/ice response;
- consistent exposure and color management;
- restrained post-processing that does not hide poor source data.

Advanced global illumination, ray tracing, high-cost volumetrics and expensive reflections should be optional enhancements. A carefully designed raster baseline with scalable shadowing, probes/approximations and atmospheric rendering must remain visually coherent on low-end hardware.

## 8. CPU/GPU division and fallback policy

**CPU remains authoritative** for world state, simulation, persistence, deterministic identity and correctness.

**GPU is an optional accelerator and presentation processor** for rendering, visibility, material evaluation and other non-authoritative tasks.

Recommended capability tiers:
- **Baseline:** CPU render-list construction, conventional indexed geometry, instancing where supported, conservative culling, bounded material complexity.
- **Enhanced:** compute-assisted culling, indirect drawing, larger instance batches and more advanced texture residency.
- **Advanced:** meshlet/mesh-shader paths, more sophisticated GPU-driven LOD, optional advanced lighting.

All tiers consume the same world state and should produce equivalent world behavior. Capability detection must be explicit; unsupported features need a tested fallback rather than a startup failure.

## 9. Resource budget contract

Every pipeline stage should expose or record:
- source content bytes;
- generated output bytes;
- peak temporary CPU memory;
- persistent CPU cache bytes;
- GPU allocation bytes;
- generation/transcode time;
- upload time and bytes;
- per-frame CPU time;
- per-frame GPU time;
- cache hit/miss and eviction counts;
- fallback activation and reason.

Budgets are per subsystem and per quality tier. Count of instances or vertices is not a substitute for measured memory. A smaller download is not a win if transcoding, generation, upload or shader execution causes stalls.

Generation and uploads should be incremental, cancellable, and bounded per frame. Avoid unbounded job queues and caches. Prioritize visible content, likely near-future content, and player-critical geometry. Avoid blocking the simulation tick on disposable presentation work.

## 10. Recommended first implementation sequence

1. Define renderer-independent presentation records and resource handles in Rust without choosing a graphics API.
2. Define a small deterministic geometry-generation test harness with fixed input, output bounds and reproducibility checks.
3. Define asset manifests with source format, semantic usage, mip policy, generator/import version and expected runtime capabilities.
4. Prototype one terrain patch and one instanced vegetation field using a conventional indexed geometry path.
5. Measure generation time, CPU memory, upload bytes, GPU memory and frame time on a low-end integrated GPU and a higher-end desktop GPU.
6. Add CPU frustum culling and projected-size LOD with image-based stability checks.
7. Compare CPU submission with instanced and indirect submission on the same scene.
8. Only then evaluate GPU compute culling, mesh shaders, texture transcoding and more advanced residency systems.

The first milestone is a repeatable benchmark scene, not a production renderer.

## 11. Acceptance gates

A proposed feature is accepted only when:
- output is deterministic for the same stable inputs and generator version where determinism is required;
- output size and generation work are bounded;
- cancellation and stale-result handling are tested;
- visual quality is compared at fixed camera paths and screen resolutions;
- CPU time, GPU time, RAM, VRAM, storage and upload cost are measured separately;
- low-end fallback produces the same authoritative world and acceptable visual continuity;
- cache eviction/rebuild does not change world state;
- terrain edits invalidate the correct render products without corrupting collision or persistence;
- unsupported hardware does not lose access to essential content.

## 12. Current implementation boundary

This document is research and design guidance only. The Rust core currently has no renderer, asset manager, geometry pipeline, texture loader, GPU backend, render graph, or benchmark scene. No performance gain is claimed. The existing Godot project remains the playable game and a source of systems to audit for reusable behavior and reference outputs.

## 13. Research conclusion

Seedrift should not chase one fashionable rendering technique. Its durable advantage should come from a layered content and presentation architecture:

- compact deterministic descriptions for high-volume natural variation;
- authored high-value content where it materially improves perception;
- GPU-native compressed textures with portable distribution options;
- reusable geometry and instancing;
- screen-space-driven LOD and visibility;
- CPU baseline with optional GPU-driven acceleration;
- independent simulation and rendering fidelity;
- explicit bounded generation, residency and cache budgets.

This is how Seedrift can pursue high visual quality and planetary scale without equating quality with enormous stored asset libraries or requiring the newest GPU.
