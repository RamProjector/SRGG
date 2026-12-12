# Seedrift asset intake — 2026-11-29

## Source package

- Uploaded archive: `Archive.zip`
- SHA-256: `70b7dfa0ce568aafa082253123cbf72fc32ee73a45bd0b4b6c4522f5fedfb325`
- Inventory: 1,502 ZIP entries including macOS metadata; 678 project files after excluding `__MACOSX` and directory entries.
- This document records a compatibility, licensing, and integration review. It does not claim that the full archive has been copied into the game.

## Selected candidates

| Package | Evidence in supplied files | Seedrift decision |
|---|---|---|
| Sky3D 2.1 | README says Godot 4.3+, Forward/Mobile/Compatibility; dynamic sun, moon, stars, atmosphere, fog, clouds, and game time. MIT addon license. ESO Milky Way panorama is CC BY 4.0; MoonMap has a separate MIT notice. | Highest-priority candidate for the existing Godot 4.3-compatible renderer. Integrate only after a standalone Compatibility-renderer smoke test, then verify cloud/fog cost and keep a low-cost profile. Preserve all third-party notices and add an in-game credits entry for the ESO panorama. |
| Clouds for Little Planets v1.1 | README explicitly says Godot 4.6 later; volumetric multi-layer clouds and depth-aware compositing; MIT license. | Do not add to the current Godot 4.3 runtime. Revisit only after an intentional engine upgrade and renderer/performance tests. |
| Chunked LOD Planet | README says Godot 4.6+; MIT; independent cubed-sphere chunk hierarchy with split/merge LOD. | Research/reference only. Do not replace Seedrift's current planetary clipmap or duplicate its world authority. Extract transferable ideas only after a measured terrain bottleneck. |
| Universal Animation Library — Standard | README and license identify CC0 1.0; includes standard and root-motion GLB variants. | Approved candidate for character animation. Retarget and test clips against Seedrift skeletons before shipping; root-motion and in-place variants must not be mixed accidentally. |
| Aurora UI Free 0.2.1 | Package terms allow inclusion/modification in finished personal/commercial products, but prohibit standalone asset-pack redistribution. Demo states Godot 4.6.3. Font is separately OFL 1.1. | Use selected UI art only inside the game, never republish it as a standalone pack. Do not import the demo project or assume its Godot 4.6.3 code is compatible with the current project. Preserve font notices if the font is used. |
| ShaderV2 | Supplied MIT license; 364 project files. | Do not bulk-import. Select individual shaders only after reviewing their source, render mode, uniforms, target renderer, and measurable GPU cost. Preserve MIT notice with any adopted source. |
| Clouds/console-related native extension (`addons 2/crabbyconsole`) | Supplied MIT and Apache-2.0 notices, GDExtension descriptor and prebuilt `.so`/`.dll` binaries. | Exclude from runtime for now. Native binaries need platform/architecture and Godot ABI validation; a debug console is not a reason to add an unverified native dependency to release builds. |

## Integration guardrails

1. Keep the existing planetary world, clipmap, collision, and creature systems authoritative. Demo planets are references, not drop-in replacements.
2. Maintain Compatibility-renderer support and a low-end hardware profile. Do not enable expensive volumetric effects by default without GPU-time and memory measurements.
3. Keep each third-party license adjacent to the vendored asset. Add required attributions to the game's credits screen where the license requires them.
4. Import only assets that are actually referenced by a shipped scene/resource or a documented optional feature. Avoid committing unrelated demo projects, duplicate addons, editor caches, or unused binaries.
5. Validate clean import, shader compilation, scene startup, rendered captures, and Linux export after every adopted asset group.

## Current implementation status

- The previous commit added a native Godot ProceduralSkyMaterial to the main scene and a regression assertion that the scene uses a sky instead of a flat background.
- No supplied third-party binary assets or addons are represented as integrated by this intake record.
- Sky3D is the next candidate to prototype because its stated minimum version matches the current Godot 4.3 validation target. The current procedural sky remains the safe fallback until the Sky3D prototype passes clean import and Compatibility-renderer validation.
