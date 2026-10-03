# Seedrift — Art Pipeline Standards

This document is the contract between art and engineering for Seedrift. It defines
the budgets every asset must respect, the shader standards every custom shader
must meet, the texture import rules, the LOD pipeline, and the VFX audit process.

Read this **before** modelling, texturing, or authoring a shader. Budgets are
communicated up front, not discovered at review.

---

## 1. Target platforms and frame budget

| Platform | Renderer | Target | Frame budget |
|---|---|---|---|
| Desktop (primary) | GL Compatibility | 60 FPS | 16.7 ms |
| Low-end / mobile | GL Compatibility | 30 FPS | 33.3 ms |

Rendering must stay inside **8 ms** on desktop and **16 ms** on mobile. VFX gets
**4 ms** of that on desktop and **2 ms** on mobile.

---

## 2. Asset budget spec sheet

### Characters (player, humanoid NPCs)

| LOD | Max Tris | Texture Res | Draw Calls |
|---|---:|---|---:|
| LOD0 | 15,000 | 2048×2048 | 2–3 |
| LOD1 | 8,000 | 1024×1024 | 2 |
| LOD2 | 3,000 | 512×512 | 1 |
| LOD3 | 800 | 256×256 | 1 |

### Creatures (grazer, lumen moth)

| LOD | Max Tris | Texture Res |
|---|---:|---|
| LOD0 | 9,000 | 1024×1024 |
| LOD1 | 4,500 | 512×512 |
| LOD2 | 1,600 | 256×256 |
| LOD3 | 500 | 128×128 |

### Environment — hero props (relay obelisk, giant fungus, root arch)

| LOD | Max Tris | Texture Res |
|---|---:|---|
| LOD0 | 4,000 | 1024×1024 |
| LOD1 | 1,500 | 512×512 |
| LOD2 | 400 | 256×256 |

### Environment — small props (tideglass cluster, rocks)

| LOD | Max Tris |
|---|---:|
| LOD0 | 500 |
| LOD1 | 200 |

### Foliage (veil reed)

| LOD | Max Tris |
|---|---:|
| LOD0 | 1,200 |
| LOD1 | 500 |
| LOD2 | 150 |

### VFX particles

- Max simultaneous particles on screen: **500 (mobile) / 2,000 (desktop) / 4,000 (high)**
- Max overdraw layers per effect: **3 (mobile) / 6 (desktop) / 8 (high)**
- All additive effects must use alpha clip where possible; additive blending only with budget approval.

### Texture compression

| Type | Desktop | Mobile |
|---|---|---|
| Albedo | BC7 | ASTC 6×6 |
| Normal Map | BC5 | ASTC 6×6 |
| Roughness / AO | BC4 | ASTC 8×8 |
| UI Sprites | BC7 | ASTC 4×4 |

---

## 3. Shader standards

Every custom shader in `res://shaders/` must:

1. **Ship a mobile-safe path.** No texture fetches, no per-pixel loops, and any
   motion that can be computed per-vertex is computed in `vertex()`.
2. **Be registered in `SeedriftShaderLibrary`.** Gameplay code never builds a
   `ShaderMaterial` by hand or guesses a uniform name.
3. **Document every exposed uniform** with a `hint_range` and an inline comment
   describing its valid range and effect.
4. **Pass the headless validator** (`tools/validate_art_pipeline.gd`) before merge.
5. **Be profiled** with the engine's shader complexity visualiser before sign-off.

### Shipped shaders

| Shader | Purpose | Mobile-safe |
|---|---|---|
| `terrain_biome.gdshader` | Clipmap / cube-sphere biome blend + distance detail fade | Yes (vertex-stage) |
| `creature_emissive.gdshader` | Bioluminescent creature / crystal parts | Yes (no textures) |
| `water_pool.gdshader` | Luminous pools with vertex ripples | Yes (vertex-stage) |
| `reed_wind.gdshader` | Wind-swayed veil reeds | Yes (vertex-stage) |
| `spore_mote.gdshader` | Additive spore-mote billboards | Yes (no textures) |
| `dissolve.gdshader` | Scan / sample materialisation | Yes (hash noise) |
| `scan_reticle.gdshader` | Additive scan reticle ring | Yes (UV maths) |

---

## 4. Texture pipeline

- Import textures at **source resolution**; let the platform override system
  downscale. Never import at reduced resolution.
- Use **texture atlasing** for UI and small environment details — individual
  small textures are a draw-call budget drain.
- Mipmap rules: UI **off**, world textures **on**, normal maps **on** with the
  correct import settings.
- Default compression: **BC7** (desktop albedo), **ASTC 6×6** (mobile albedo),
  **BC5** for normal maps.

---

## 5. LOD pipeline

- Every hero mesh ships **LOD0 through LOD3 minimum**; small props ship LOD0–LOD1.
- LOD chains are validated at import by `tools/validate_lod_chain.py` against the
  budgets in section 2. A chain that fails validation is blocked at import, not
  fixed at ship.
- Runtime LOD switching is handled by `SeedriftLodManager`, which uses
  **hysteresis bands** (2.5 m) to prevent pop-in flicker at thresholds.
- LOD distances are biased globally by `SeedriftPerformanceDirector` so the
  adaptive quality tier can pull detail in or push it out without per-asset edits.

---

## 6. VFX audit checklist

Copy this into the review for every new effect.

```markdown
## VFX Effect Review: [Effect Name]

**Platform Target**: [ ] Desktop  [ ] Mobile

Particle Count
- [ ] Max particles measured in worst case: ___
- [ ] Within budget (mobile ≤ 500, desktop ≤ 2000): ___

Overdraw
- [ ] Overdraw visualiser checked — layers: ___
- [ ] Within limit (mobile ≤ 3, desktop ≤ 6): ___

Shader Complexity
- [ ] Complexity map checked (green/yellow OK, red = revise)
- [ ] Mobile: no per-pixel lighting on particles

Texture
- [ ] Particle textures in a shared atlas: Y/N
- [ ] Texture size: ___ (max 256×256 per particle type on mobile)

GPU Cost
- [ ] Profiled with the GPU profiler at worst-case density
- [ ] Frame time contribution: ___ ms (budget: 4 ms desktop / 2 ms mobile)
```

All effects are spawned through `SeedriftVfxManager`, which enforces the particle
and overdraw caps and drops low-priority effects instead of stalling the frame.

---

## 7. Asset handoff protocol

1. Artist receives the spec sheet for the asset type **before** modelling.
2. First import review: pivot, scale, UV layout, poly count against budget.
3. Lighting review: asset reviewed **in-engine under production lighting**, never
   from a DCC preview alone.
4. LOD review: fly through all LOD levels, validate transition distances.
5. Final sign-off: GPU profile with the asset at max expected density.

Broken UVs, incorrect pivot points, and non-manifold geometry are **blocked at
import**, not fixed at ship.

---

## 8. Validation commands

```bash
# Shader + VFX + LOD defaults (headless, no editor)
godot --headless --path . --script res://tools/validate_art_pipeline.gd

# LOD chain triangle budgets (DCC-agnostic, CI-friendly)
python3 tools/validate_lod_chain.py tools/lod_manifest.example.json

# Full integration + budget suite
godot --headless --path . --script res://tests/automated_test_runner.gd
```

---

## 9. Integration

Add `SeedriftArtPipelineBootstrap` to the main scene. It installs the VFX
manager, LOD manager, adaptive performance director and the F3 performance probe,
applies the shared terrain shader to the clipmap, decorates the environment prop
field, and forwards gameplay events to the VFX manager.

Press **F3** in-game to toggle the performance probe overlay (frame time, FPS,
draw calls, active VFX particles, overdraw layers, LOD group count, quality tier).
