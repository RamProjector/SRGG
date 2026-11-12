# Atmospheric, Underwater, and Volumetric Rendering Architecture

**Document state:** PROPOSED ENGINEERING SPECIFICATION  
**Research reviewed:** 2026-11-12  
**Implementation status:** Not implemented, profiled, or visually validated.  
**Project constraint:** Godot 4.3 Compatibility renderer; Kharon is canonically sunless.  
**Purpose:** Define a scalable approach to atmospheric scattering, underwater attenuation, clouds, fog, dense particles, and biological light.

## 1. Executive decision

Seedrift should not attempt to simulate every photon or render every microscopic particle as a volume. Use a unified *data model* for participating media, but multiple rendering paths selected by scale and hardware:

1. **Global atmosphere / distant haze:** analytic or precomputed lookup approximation, plus depth/height fog.
2. **Local fog, spores, smoke and dust:** camera-aligned low-resolution volume integration where supported; otherwise bounded shader volumes and instanced motes.
3. **Underwater:** distance-dependent spectral absorption approximation, local scattering/haze, and a small number of hero caustic effects.
4. **Clouds / dense plumes:** layered density fields, weather-scale shadow approximation, and limited hero volume rendering.
5. **Biological light:** emissive surfaces and particles; only selected nearby sources contribute actual local illumination.
6. **Distant populations:** aggregate density and optical coefficients; representative instances are a visual sample, not the simulated population.

This is a hybrid architecture, not a mandate to implement a full Frostbite-class renderer. Start with simple, testable passes and only add custom rendering infrastructure when a scene benchmark proves a limitation.

## 2. Physical quantities and units

For each medium, store or derive:
- Absorption coefficient sigma_a (m^-1).
- Scattering coefficient sigma_s (m^-1).
- Extinction sigma_t = sigma_a + sigma_s (m^-1).
- Single-scattering albedo omega = sigma_s / sigma_t, for sigma_t > 0.
- Phase-function parameter(s), e.g. Henyey–Greenstein g in [-1, 1].
- Emission coefficient or source term with a documented unit convention.
- Density, temperature, composition and moisture in the authoritative simulation layer.

Do not confuse density with extinction. Density is a physical/chemical state; optical coefficients depend on density and composition. For a simple mixture, coefficients can be approximated as a weighted sum of species contributions. Keep coefficients in consistent world units; if game units are not metres, define a conversion factor once and test it.

## 3. Light transport along a view ray

For a homogeneous segment of length d:
T(d) = exp(-sigma_t d)

For a heterogeneous medium:
T(a,b) = exp(-integral_a^b sigma_t(x) dx)

Transmittance must remain between 0 and 1. It is multiplicative across adjacent segments, which allows front-to-back integration.

A practical front-to-back discrete integration maintains accumulated radiance L and transmittance T:
- Add the current segment's in-scattered/emitted radiance, attenuated by the transmittance accumulated before the segment.
- Multiply accumulated transmittance by exp(-sigma_t * segment_length).
- Composite the result over the opaque scene color.

Do not simply add fog color over the scene. Correct attenuation must reduce background radiance as well as add in-scattered light.

Single-scattering approximation at a sample depends on incident radiance, sigma_s, phase function, light-to-sample visibility/transmittance, and sample-to-camera transmittance. Multiple scattering becomes important in dense clouds, thick fog, snow, smoke and cloudy water. Real-time approximations may use ambient terms, precomputed tables, temporal accumulation or artist-controlled scattering boosts; label these as approximations.

## 4. Phase functions and particle type

The Henyey–Greenstein phase function is a useful one-parameter approximation for forward/backward scattering. It is not a universal material law. A positive g means forward scattering; g=0 is isotropic; negative g means backward scattering.

Seedrift should define optical profiles by medium class and tune against reference scenes:
- Clear air / fine aerosol: weak scattering, wavelength-dependent atmospheric contribution where needed.
- Water: wavelength-dependent absorption is especially important; suspended particles add scattering.
- Smoke/ash: composition-dependent absorption and scattering.
- Spores/pollen: small-scale particle scattering plus visible particle geometry close to camera.
- Snow/ice crystals: strongly directional/multiple scattering may require a special artistic model.
- Dense microbial/plankton bloom: aggregate density and scattering field; only a small visible subset is instanced.

Do not assume one scalar g and one neutral albedo will make all media convincing.

## 5. Camera-aligned froxel architecture

A froxel is a truncated-frustum voxel: a 3D grid aligned to the camera. A practical real-time pipeline can:
1. Inject global/local medium coefficients into froxels.
2. Inject or evaluate light sources and shadow visibility.
3. Integrate scattering and extinction along depth.
4. Composite the resulting in-scattered radiance and transmittance with the opaque scene.

Advantages:
- Work scales with a bounded screen-space grid rather than world particle count.
- Multiple medium types can contribute to one optical field.
- Particles can be voxelized/accumulated into the field.
- Volumetric shadows can be approximated without each particle becoming a shadow-casting mesh.

Costs and failure modes:
- Resolution is limited; thin features disappear.
- Camera movement and temporal reprojection can ghost.
- Moving lights and animated density fields can leave trails.
- Large depth ranges reduce near-camera detail.
- Every light integrated into the volume adds cost.
- Transparent geometry and post-process ordering need explicit treatment.

The SIGGRAPH 2015 Frostbite presentation describes a unified approach using cascaded extinction volumes, particle voxelization, volumetric shadow maps, froxel light scattering and temporal integration. Treat it as an architectural reference, not a drop-in Godot feature or a target that must be recreated.

## 6. Godot 4.3 renderer decision

The project currently uses Compatibility. Godot 4.3's built-in volumetric fog is Forward+ only, not Compatibility or Forward Mobile. Compatibility does support depth/height fog and fullscreen custom post-processing; it does not expose all Forward+ GI/SSR/volumetric features.

Therefore:
- Do not design the whole game around built-in FogVolume or volumetric fog.
- Keep a Compatibility path as a first-class fallback.
- Evaluate Forward+ in a separate benchmark branch only if target hardware supports Vulkan reliably and the visual benefit is worth the loss of hardware coverage.
- A renderer migration must include Linux driver checks, integrated GPU checks, memory/performance measurements, and a fallback decision.

### Compatibility path (initial recommendation)

A. Use Environment depth/height fog for inexpensive large-scale distance treatment.
B. Use a small number of local fog meshes/volumes with custom spatial shaders, bounded extents and conservative overdraw.
C. Use GPU particles for motes and visible droplets; keep their optical contribution in aggregate density fields or simple shader effects.
D. Use fullscreen depth-aware integration only if the current render pipeline exposes the required depth texture and the implementation is tested for opaque/transparent ordering. Avoid assuming access to renderer internals.
E. For underwater, use depth-dependent color absorption and fog approximation; reserve refractive distortion and caustics for hero views.
F. Use glow/bloom for perceived bioluminescent halo, not as proof that an emitter lights nearby geometry.

### Forward+ evaluation path

Test built-in volumetric fog and FogVolumes using:
- Low, medium and high froxel resolutions/depth slices.
- Different fog lengths and densities.
- Static and moving lights.
- Moving camera and moving fog volumes.
- Dense particles and transparent geometry.
- Temporal reprojection on/off.
- GPU timing on discrete and integrated Vulkan devices.

Godot's docs note that temporal reprojection reduces noise but moving FogVolumes and lights can ghost. Thin FogVolumes may flicker; increasing depth slices costs performance, while reducing fog length trades range for quality. These are core design constraints.

## 7. Underwater optical model

Underwater scenes should not be treated as ordinary air fog with a blue tint.

Use a distance-dependent attenuation model:
C_out(lambda,d) = C_surface(lambda) * exp(-c(lambda) * d) + C_scattered(lambda,d)

where c(lambda) varies by wavelength. In clear water, longer red wavelengths are attenuated more strongly than blue/green; turbidity and dissolved material change the curve. Avoid a universal blue filter: Kharon's water composition must determine the palette.

Implementation tiers:
- Far water: depth-dependent absorption/fog and simplified surface shading.
- Mid-range: suspended-particle density, light shafts approximation and reduced-resolution scattering.
- Near camera: selected visible particles, bubbles, hero caustics/refraction and detailed translucent organisms.
- Deep/dark zones: local biological emitters and environmental glow, with a clear separation between visible emission and actual light contribution.

Caustics should be a projected animated light-pattern approximation or baked/procedural texture for the initial implementation. Full refractive light focusing through every wave and particle is out of scope for low-spec hardware.

## 8. Clouds, plumes and large-scale density

For large clouds, ash plumes or spore blooms:
- Represent density at multiple spatial scales.
- Use low-frequency shapes for silhouette and high-frequency noise only near the camera.
- Use light-facing phase response for silver lining/backscatter.
- Use shadow maps or a low-resolution light-space transmittance approximation for cloud shadowing.
- Do not use thousands of transparent overlapping sprites as the only density representation.
- Let far clouds become layered impostors or sky/terrain-integrated representations.

Cloud shadowing should affect surface illumination only when it matters to gameplay/visual composition. For Kharon, cloud/plume illumination sources must obey the sunless canon; local geothermal or biological sources may create localized scattering, but no ordinary solar shaft should appear without a canon-approved source.

## 9. Biological and emissive media

Bioluminescent colonies need two outputs:
- Visible emission in the material/particle shader.
- Optional actual illumination from a tightly budgeted set of nearby sources or an aggregate local illumination approximation.

Emission is not automatically indirect lighting. Godot's volumetric fog emission also does not illuminate nearby surfaces; it adds an ambient color to the volume. Bloom spreads bright pixels on screen but does not physically illuminate scene objects.

A colony's light output can depend on organism state, chemical energy, duty cycle, temperature and signaling behavior. The simulation computes the energy cost. Renderer exposure and HDR multipliers only control display mapping.

## 10. Performance and memory model

The key cost terms differ:
- Froxel volume: screen grid width × height × depth slices × light samples.
- Transparent particles: covered screen pixels × overdraw × shader cost.
- GPU particles: simulation/render cost and collision/attractor complexity.
- Volumetric shadows: volume resolution × number of shadowed sources.
- Temporal reprojection: history buffers, motion validity and filtering.
- 3D density textures: voxel count × channel format × mip levels.

A low draw-call count does not guarantee cheap rendering. Transparent overdraw and volume integration can dominate.

Use adaptive controls:
- Reduce volume resolution before reducing all world geometry.
- Reduce depth slices for distant/low-priority effects.
- Limit local lights that affect media.
- Disable volumetric shadows for weak or tiny sources.
- Use temporal accumulation only where motion artifacts are acceptable.
- Clamp near-field transparent particle count by screen coverage, not just object count.
- Coarsen density grids with distance.
- Update slow media at lower cadence and interpolate.
- Use deterministic noise and stable world-space sampling to avoid swimming patterns.

No numeric performance target in this document is a measured result. Establish target budgets from actual devices.

## 11. Proposed visual benchmark scenes

Create separate benchmark scenes so one effect cannot hide another:
1. Empty baseline and opaque geometry.
2. Height fog and depth fog only.
3. Sparse dust lit by one local source.
4. Dense spore field with moving camera.
5. Smoke/plume with animated density.
6. Underwater clear water, then turbid water.
7. Bioluminescent colony with no external light.
8. Local emitter illuminating fog and nearby surfaces.
9. Dense particle field with transparent overdraw stress.
10. Large cloud/plume casting approximate shadow.
11. Compatibility custom-volume fallback.
12. Forward+ built-in volumetric comparison, if supported.

Record CPU/GPU frame time, p50/p95/p99, resolution, volume dimensions, light count, particle count, overdraw proxy, memory, temporal artifacts and visual score. Capture identical camera paths and seeds for comparisons.

## 12. Acceptance tests

- Transmittance is in [0,1] and monotonically decreases with path length for nonnegative extinction.
- Splitting a homogeneous ray segment into two pieces produces the same transmittance within numerical tolerance.
- Increasing density increases extinction and does not brighten the background through a sign error.
- Medium composition changes optical response, not just arbitrary tint.
- Particle population can greatly exceed rendered particle count.
- Moving camera/light/volume does not create unacceptable temporal trails.
- Underwater color changes with depth and material composition.
- Bloom does not substitute for actual nearby illumination.
- Kharon has no solar lighting unless canon changes.
- Compatibility path remains visually coherent without volumetric fog.
- All quality tiers have measured results on named hardware.

## 13. Visual references and image inclusion policy

The previous chat's image panels were generated search previews for visual discussion. They were not downloaded, embedded, or committed to this repository.

This document intentionally uses source links and Mermaid architecture diagrams instead of hotlinking arbitrary image-search thumbnails. External image hotlinks can disappear, change, or have unclear reuse rights. If actual image assets are requested, add properly licensed/reference-attributed images under a dedicated directory (for example `docs/seedrift/assets/lighting/`) with source, author, license, retrieval date, and a clear label stating whether each is a reference or Seedrift's own render. Do not present reference images as implemented game screenshots.

### Architecture overview

```mermaid
flowchart TD
  A[Authoritative world state] --> B[Medium fields: density, composition, temperature]
  C[Light sources and visibility] --> D[Lighting inputs]
  B --> E[Optical coefficient injection]
  D --> F[Light scattering]
  E --> F
  F --> G[Transmittance and in-scattered radiance integration]
  G --> H[Composite with opaque scene]
  I[Visible representative particles] --> H
  J[Exposure and tone mapping] --> K[Final image]
  H --> J
```

## 14. Research sources

- Godot 4.3, Volumetric fog and fog volumes: https://docs.godotengine.org/en/4.3/tutorials/3d/volumetric_fog.html
- Godot 4.3, Environment class: https://docs.godotengine.org/en/4.3/classes/class_environment.html
- Godot 4.3, FogVolume class: https://docs.godotengine.org/en/4.3/classes/class_fogvolume.html
- Godot 4.3, Environment and post-processing: https://docs.godotengine.org/en/4.3/tutorials/3d/environment_and_post_processing.html
- Godot 4.3, renderer feature matrix: https://docs.godotengine.org/en/4.3/tutorials/rendering/renderers.html
- Godot 4.3, 3D particles: https://docs.godotengine.org/en/4.3/tutorials/3d/particles/index.html
- PBRT v4, Volume Scattering: https://www.pbr-book.org/4ed/Volume_Scattering
- PBRT v4, Transmittance: https://pbr-book.org/4ed/Volume_Scattering/Transmittance
- PBRT v4, Phase Functions: https://www.pbr-book.org/4ed/Volume_Scattering/Phase_Functions
- Bruneton & Neyret (2008), Precomputed Atmospheric Scattering: https://doi.org/10.1111/j.1467-8659.2008.01245.x
- Hillaire / Frostbite, SIGGRAPH Advances in Real-Time Rendering, unified physically based volumetric lighting presentation: https://advances.realtimerendering.com/s2015/


## 15. Peer-reviewed validation: underwater optics and world-space media caches

Akkaynak and Treibitz (IEEE CVPR 2018) demonstrate with oceanographic measurements and in-situ experiments that the coefficients governing direct underwater transmission differ from those governing backscatter. The familiar atmospheric-dehazing form that reuses one coefficient family for both terms is therefore not a sound physical basis for underwater rendering. Seedrift's underwater model must keep direct transmission and backscatter separate and wavelength dependent.

Stadlbauer et al. (Computer Graphics Forum, 2025) present an adaptive world-space hierarchical spherical-harmonics radiance-probe cache for heterogeneous participating media. Their paper identifies reprojection artifacts and limited spatial detail as weaknesses of common frustum-aligned/froxel methods, and demonstrates world-space sharing across views. This does not prove it is the right implementation for Seedrift: it is a research candidate whose memory, update and GPU costs must be measured on target hardware.

Cosin Ayerbe et al. (Computer Graphics Forum, 2025 issue; first published 2024) present dynamic voxel-based single-bounce GI for diffuse materials and dynamic geometry. Their reported performance is tied to their own Vulkan/C++ implementation and RTX 2060 test system. It must not be used as a performance promise for Godot Compatibility or low-end devices.

Research references:
- Akkaynak, D. & Treibitz, T. (2018), *A Revised Underwater Image Formation Model*, IEEE CVPR, 6723–6732. https://doi.org/10.1109/CVPR.2018.00703
- Stadlbauer, P. et al. (2025), *Adaptive Multi-view Radiance Caching for Heterogeneous Participating Media*, Computer Graphics Forum 44(2), e70051. https://doi.org/10.1111/cgf.70051
- Cosin Ayerbe, A., Poulin, P. & Patow, G. (2025), *Dynamic Voxel-Based Global Illumination*, Computer Graphics Forum 44(1), e15262. https://doi.org/10.1111/cgf.15262
