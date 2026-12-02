# Linux Support and High-Quality Low-Spec Rendering Strategy

**Status:** RESEARCH + PROPOSED platform requirement. No Linux export or low-end benchmark is claimed to have passed.
**Engine baseline:** Godot 4.3, Compatibility renderer, unless a measured renderer decision changes this.

## 1. Decision

Linux desktop should be a first-class supported platform. Godot 4.3 officially supports Linux exports, including x86 and ARM variants. Exporting a Linux build is a normal engine workflow, not a port to a different engine.

Low-spec support and high visual quality should be designed together. The goal is high *perceived* quality at a low rendering cost—not maximum settings on hardware that cannot sustain them.

## 2. What Godot's published requirements do and do not mean

Godot 4.3's system-requirements documentation gives minimum and recommended requirements for simple exported projects and explicitly warns that real requirements vary with project scope, renderer, resolution, graphics settings, and competing applications. Those figures are not Seedrift hardware promises.

The current Compatibility renderer is a sensible baseline for broad hardware reach, but it has trade-offs:
- OpenGL 3.3 / OpenGL ES 3.0 class support is the compatibility baseline.
- It lacks some high-end rendering features and many post-processing effects.
- The documented Compatibility renderer lighting limits include up to 8 OmniLights and 8 SpotLights per mesh resource; exceeding limits can cause light popping.
- A renderer change must be justified by actual target-device testing, not by a feature checklist.

Linux compatibility also depends on graphics drivers and display stack. Test real distributions and both AMD/Intel open drivers and NVIDIA proprietary drivers where those GPUs are in the target population. Record Wayland/X11, driver version, GPU, and renderer in bug reports.

## 3. Proposed hardware goals (not yet measured)

Use two explicit product goals, not one vague “low spec” label:

| Profile | Proposed baseline goal | Target |
|---|---|---|
| Minimum playable | 4-core CPU class, 8 GB system RAM, integrated GPU with supported OpenGL 3.3 driver, 720p internal render | Stable 30 FPS in representative traversal |
| Recommended | 6-core CPU class, 16 GB RAM, modest discrete GPU or recent integrated GPU, 1080p | Stable 60 FPS in representative traversal |
| High-end | Modern 8-core class, 16–32 GB RAM, discrete GPU | Higher resolution, density, and optional effects |

These are planning targets, not current measured minimum specs. The game must not publish final requirements until a representative build is profiled on named hardware. If the minimum target proves too ambitious, reduce the target honestly rather than hiding the cost.

## 4. Graphics quality without expensive rendering

### Spend polygons only where silhouettes need them
- Use mesh LODs for creatures, rocks, and large props.
- Use impostors/billboards for distant non-interactive forms where art direction permits.
- Keep terrain clipmap resolution local and distance-dependent.
- Avoid high subdivision on silhouettes that occupy only a few screen pixels.

### Reuse geometry and materials
- Batch repeated flora, crystals, stones, and ambient objects with spatially partitioned MultiMeshes.
- Reuse shared materials and texture atlases/arrays where practical.
- Keep MultiMesh bounds spatially small: all instances in one MultiMesh share a visibility bound, so a planet-wide batch destroys useful culling.
- Do not mistake instancing for simulation; visual instances do not provide AI, collision, or population state.

### Make Kharon's light an art-direction advantage
Kharon is sunless and bioluminescent. Use emissive surfaces, carefully placed hero lights, and authored value/color contrast to create a strong look. Do not make every glowing organism a shadow-casting dynamic light.
- Reserve dynamic lights for nearby player-critical sources.
- Use emissive materials for distant glow.
- Use baked/static lighting where it suits fixed geometry and is compatible with the renderer.
- Fade lights by distance and limit shadow casters.
- Avoid a large number of overlapping real-time shadows.
- Keep glow readable through material and composition, not only bloom/post-processing.

### Reduce pixel cost
- Offer render scale separate from window resolution.
- Prefer a well-composed 720p internal render with sensible upscaling over an expensive native-resolution effect stack on minimum hardware.
- Use temporal/spatial upscaling only where supported and visually stable; do not assume a particular FSR integration exists in the current project.
- Avoid full-screen effects on the minimum preset.
- Keep transparency, overdraw, volumetric effects, and large particle layers bounded.

### Design expensive effects as optional
- Screen-space effects, expensive reflections, volumetrics, depth of field, motion blur, high shadow resolution, and dense particle effects must be optional or quality-tiered.
- A disabled effect must not change gameplay or world simulation.
- Prefer baked or authored alternatives where they preserve the visual intention.

## 5. Separate simulation quality from graphics quality

The settings menu should expose independent controls:
- **Graphics preset:** Low / Balanced / High / Custom.
- **Render scale:** independent of output resolution.
- **Shadow quality/distance:** separate from lighting quality.
- **Vegetation and ambient density:** visual density only.
- **Creature simulation detail:** controls nearby non-critical decision cadence and proxy fidelity, never removes critical gameplay.
- **World simulation detail:** controls coarse background simulation cadence within deterministic bounds, never changes authoritative story outcomes arbitrarily.
- **Effects:** particles, transparency, post effects, and optional screen-space effects.

A user selecting High graphics must not force 100,000 live AI agents. A user selecting Low graphics must not make the ecosystem stop being logically coherent.

## 6. Linux release engineering

A Linux release pipeline should:
1. Pin the project engine version and export template version.
2. Produce a native Linux x86_64 export initially; add ARM64 only after dependency and performance validation.
3. Export a self-contained game package using Godot's Linux export workflow.
4. Include a concise README with supported distributions, GPU/driver expectations, launch instructions, save path, and troubleshooting.
5. Test clean launches without the editor installed.
6. Test file permissions, case-sensitive paths, Unicode paths, save locations, controller input, audio devices, and window/fullscreen behavior.
7. Validate both Wayland and X11 where feasible.
8. Test Mesa Intel/AMD and NVIDIA driver paths.
9. Capture logs and renderer/device info in a support bundle that excludes personal data.
10. Keep Linux CI export/import checks separate from actual GPU performance tests; headless CI cannot prove visual performance.

Do not bundle proprietary driver components or assume a universal Linux distribution package. Keep platform dependencies explicit.

## 7. Benchmark matrix

Minimum representative Linux matrix:
- Intel integrated graphics + Mesa;
- AMD integrated/discrete graphics + Mesa;
- NVIDIA discrete graphics + supported driver;
- Wayland and X11 where available;
- 720p low, 1080p balanced, 1080p high;
- cold launch and warmed traversal;
- 30-minute sustained run to expose thermal/driver/memory problems.

Measure p50/p95/p99 frame time, CPU main/render thread, GPU time, memory, VRAM if available, draw calls, visible instances, light/shadow counts, physics bodies, actor counts, and streaming spikes. Record exact hardware and driver versions.

## 8. Acceptance gates

A platform is not “supported” because an export file exists. Linux support requires:
- clean native export launches on the declared distribution matrix;
- no missing resources due to case-sensitive paths;
- save/load and settings persist correctly;
- input/audio/window behavior passes manual checks;
- no critical driver-specific rendering defects;
- representative gameplay meets its published frame target;
- long-run memory and frame-time behavior are bounded.

Low-spec support requires measurements on actual low-end hardware. Do not claim 60 FPS at high settings without a recorded benchmark on the minimum target.

## 9. Godot 4.3 references

- [System requirements and exported project caveats](https://docs.godotengine.org/en/4.3/about/system_requirements.html)
- [Exporting for Linux](https://docs.godotengine.org/en/4.3/tutorials/export/exporting_for_linux.html)
- [Godot platform support](https://docs.godotengine.org/en/4.3/about/list_of_features.html)
- [3D lights and shadows](https://docs.godotengine.org/en/4.3/tutorials/3d/lights_and_shadows.html)
- [3D rendering limitations](https://docs.godotengine.org/en/4.3/tutorials/3d/3d_rendering_limitations.html)
- [MultiMesh optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multimesh.html)
- [CPU optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/cpu_optimization.html)
- [Visibility ranges and HLOD](https://docs.godotengine.org/en/4.3/tutorials/3d/visibility_ranges.html)

## 10. Open decisions

- Confirm desktop Linux x86_64 as a release target and decide whether ARM64 is in scope.
- Establish named minimum/recommended test machines.
- Benchmark Compatibility renderer against any alternative only if visual requirements cannot be met within Compatibility constraints.
- Decide if mobile is a real release target; do not assume desktop Linux settings map directly to mobile.
- Implement the graphics/simulation settings independently and verify that each preset has a measurable cost and clear fallback.
