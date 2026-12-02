# Participating Media, Particles, and Biological Light

**Document state:** PROPOSED ENGINEERING SPECIFICATION  
**Implementation status:** Not implemented or measured by this document.

## 1. The central problem

Seedrift contains potentially enormous populations of organic and inorganic particles: dust, droplets, bubbles, spores, pollen, plankton, ash, snow, aerosols, suspended sediment, microbes and debris. Rendering each as a physically simulated light-interacting volume is not viable.

The solution is to separate:
- Ecological/chemical simulation state.
- Particle transport or statistical field state.
- Visible particle instances.
- Participating-medium density fields.
- Lighting integration.

A particle can affect ecology or chemistry without being rendered. A rendered particle need not be a unique physics body. A volume can scatter light statistically without containing millions of explicit particle nodes.

## 2. Four representation tiers

**Tier 0 — aggregate field:** density, composition, temperature, moisture and optical coefficients per spatial cell or volume. Used for far-field atmosphere, water columns, clouds, dust and dense populations.

**Tier 1 — instanced representative particles:** a bounded number of visible particles sampled from the field. Use GPU instancing/MultiMesh, deterministic placement and spatial chunks. These are visual representatives, not the complete population.

**Tier 2 — near-field particles:** individual visible particles with richer motion, collision or interaction only near the camera or when gameplay-relevant.

**Tier 3 — hero particles/organisms:** a very small set of close objects with detailed geometry, transparency, refraction, animation and possibly real local light contribution.

Promotion/demotion between tiers must not create or destroy simulated mass. It changes representation, not authoritative population counts.

## 3. Participating media and radiative transfer

For a homogeneous segment, Beer-Lambert transmittance is:

T(d) = exp(-sigma_t d)

where sigma_t is the extinction coefficient (absorption + out-scattering) and d is path length. Optical depth is tau = sigma_t d. For heterogeneous media, integrate sigma_t along the ray.

Single-scattering source contribution is conceptually proportional to:
- Incident radiance arriving at the sample.
- Scattering coefficient sigma_s.
- Phase function p(direction_in, direction_out).
- Transmittance from light to sample.
- Transmittance from sample to camera.

The Henyey–Greenstein phase function is a common compact approximation for anisotropic scattering:

p(cos(theta)) = (1-g^2) / (4 pi (1+g^2-2g cos(theta))^(3/2))

where g near 0 is isotropic, positive g is forward scattering, and negative g is backward scattering. Use calibrated ranges; do not assign a single universal g to water, smoke, spores and fog.

Multiple scattering is important in dense clouds, milkiness, underwater scenes and thick organic suspensions. Full path tracing is too expensive for the default real-time path. Approximate with temporal accumulation, low-resolution volume integration, precomputed lookup tables, ambient terms or artistically controlled multiple-scattering approximations.

## 4. Particle categories need different optics

- Clear droplets: refraction, Fresnel reflection and caustics are expensive; use a limited number of hero droplets and cheaper impostors for the rest.
- Dust/ash: often opaque or weakly translucent; represent aggregate density with scattering and visible instanced motes.
- Smoke: strongly participating medium; use volume density and phase-function approximation, not one light per smoke particle.
- Spores/pollen: combine visible instances near camera with aggregate density/optical field at distance.
- Plankton: use a population field plus visible representatives; some organisms may emit light.
- Bubbles: use instanced geometry and selected refraction; underwater fog/absorption handles the bulk water column.
- Snow/rain: GPU particles or instanced billboards; gameplay collision only for selected local interactions.
- Microbes: generally not individually rendered at planetary scale; display through microscope/inspection mode or aggregate visual fields.

## 5. Bioluminescence and fluorescence

Distinguish:
- Bioluminescence: chemical energy is converted into emitted photons by an organism.
- Fluorescence: incoming light is absorbed and re-emitted, commonly at a longer wavelength.
- Phosphorescence: delayed emission after excitation.
- Pure emissive art: visual effect with no modeled energy cost.

If biology is simulated, bioluminescence should draw from an organism's energy/chemical budget, have an emission spectrum approximation, intensity, duty cycle and state triggers (mating, defense, communication, stress). The shader's emission should be driven by that state. The ecological energy cost is calculated in simulation units; the renderer's HDR emission multiplier is only a calibrated display mapping.

Do not give every glowing spore an OmniLight. Use:
- Emissive material for the visible particle.
- A small number of selected local lights near camera when actual nearby illumination is important.
- A low-resolution glow/bloom pass for perceived glow.
- Volumetric scattering to show light shafts only where supported and affordable.
- An aggregate low-frequency illumination field for dense glowing colonies if needed.

Bloom makes bright pixels spread on screen; it does not physically illuminate nearby surfaces. Make that distinction explicit in visual design and testing.

## 6. Shadows and light shafts

Casting a shadow from every microscopic particle is wasteful and often visually noisy. Use:
- No individual shadow for most distant/small particles.
- Aggregate density shadowing or opacity maps for large clouds.
- Local shadowing for a few hero particles or large organisms.
- Directional shadow cascades focused on the player-visible region.
- Volumetric fog only for local/medium-range light shafts, not an entire planet-scale atmosphere.

Avoid hundreds of transparent overlapping billboards: overdraw can dominate GPU time even when draw calls are low. Prefer opaque or cutout where visually acceptable, sort transparent layers carefully, bound particle count by projected size and density, and use low-resolution volume rendering for dense effects.

## 7. Godot 4.3 renderer limitation that affects the current project

The project currently uses the Compatibility renderer. Godot 4.3's volumetric fog is supported only by the Forward+ rendering backend, not Compatibility or Forward Mobile. Therefore a design that depends on built-in volumetric fog cannot be adopted without a renderer migration or a custom alternative. This is a major architectural constraint, not a minor setting.

Possible paths:
A. Stay on Compatibility: use depth/height fog, custom shader-based local volumes, particles and impostor effects. Validate OpenGL driver support and low-end GPUs.
B. Evaluate Forward+: test Vulkan support, volumetric fog and lighting quality on target Linux/Windows hardware. Do not assume it works on every integrated GPU.
C. Hybrid custom solution: implement low-resolution camera-aligned volume integration or localized shader volumes only if a benchmark demonstrates the need and performance is acceptable.

Do not switch renderer before a representative test scene exists and the minimum supported hardware/OS matrix is defined.

## 8. Performance model

Approximate volume cost grows with screen pixels × depth slices × light samples × temporal/history overhead. Transparent particle cost grows with covered pixels and overdraw, not only particle count. Instancing reduces CPU submission/draw-call overhead but does not make fragment shading or transparency free.

Control budgets by:
- Maximum visible projected area per effect class.
- Maximum near-field individual particle count.
- Spatial chunking and culling.
- Density mipmaps / coarser far-field grids.
- Reduced update frequency outside the near field.
- Limited shadow casters and light contributors.
- Temporal update cadence for slow media.
- Deterministic representative sampling to avoid popping.

## 9. Validation scenes

Create independent scenes for:
1. Sparse dust in sunlight.
2. Dense fog with one directional light.
3. Smoke with dark albedo and emission.
4. Underwater suspended particles and depth absorption.
5. Bioluminescent colony in darkness.
6. Dense spores backlit at grazing angles.
7. Rain/snow in front of a complex background.
8. Mixed opaque/translucent particles with shadows.
9. Compatibility renderer fallback.
10. Low-resolution and integrated-GPU stress test.

Record GPU frame time, CPU frame time, overdraw, visible instance count, transparency coverage, volume resolution, memory, and visual artifacts. A stable FPS alone is insufficient.

## 10. Acceptance rules

- Particle count in simulation can exceed visible instance count by orders of magnitude.
- Promotion/demotion preserves population and mass.
- No one-light-per-particle architecture.
- Bloom is not treated as real indirect lighting.
- Density-field scattering and visible representatives are consistent enough to avoid obvious contradictions.
- Renderer fallback exists for features unavailable in Compatibility.
- Volumetric effects have distance, resolution and quality controls.
- Bioluminescence consumes modeled energy only when the biological simulation enables that rule.
- Performance is measured on actual target hardware.

Sources:
- Godot 4.3, Volumetric fog and fog volumes: https://docs.godotengine.org/en/4.3/tutorials/3d/volumetric_fog.html
- Godot 4.3, Environment and post-processing: https://docs.godotengine.org/en/4.3/tutorials/3d/environment_and_post_processing.html
- Godot 4.3, MultiMesh and performance guidance: https://docs.godotengine.org/en/4.3/tutorials/optimization/using_multimesh.html
- PBRT, Volume Scattering Processes: https://pbr-book.org/4ed/Volume_Scattering
- Scratchapixel, Volume Rendering: https://www.scratchapixel.com/lessons/3d-basic-rendering/volume-rendering-for-developers/intro-volume-rendering.html


## 11. Peer-reviewed biological photonics basis

Duchatelet and Dupont's open-access review of marine eukaryote bioluminescence (published online 2024; journal issue 2025) catalogues luminous species and distinguishes intrinsic from symbiotic emission, emission wavelengths, luciferin/luciferase systems, photogenic structures, physiological control and demonstrated versus suggested functions. It is important not to turn a proposed ecological function into a universal biological fact.

Jacques' tissue-optics review and Gul et al.'s cell-refractive-index review provide a scientific basis for treating cells and tissues as wavelength-dependent optical media rather than opaque colored meshes. Cell refractive index is related to intracellular mass distribution and affects light propagation; it is a candidate parameter for a high-fidelity microscope mode, not a requirement to simulate every cell optically at runtime.

Design consequences:
- Separate bioluminescent chemistry/energy state from rendered emission.
- Represent intrinsic and symbiotic light production as distinct biological mechanisms.
- Track emission wavelength/intensity/duration at a useful abstraction level.
- Treat fluorescence as absorbed excitation energy re-emitted at a different spectrum; do not conflate it with bioluminescence.
- Reserve refractive-index-aware cell rendering for selected microscope/hero views; aggregate ordinary cells into optical/statistical fields at world scale.

Research references:
- Duchatelet, L. & Dupont, S. (2024/2025), *Marine eukaryote bioluminescence: a review of species and their functional biology*, Marine Life Science & Technology 7, 366–381. https://doi.org/10.1007/s42995-024-00250-0
- Jacques, S.L. (2013), *Optical properties of biological tissues: a review*, Physics in Medicine & Biology 58(11), R37–R61. https://doi.org/10.1088/0031-9155/58/11/R37
- Gul, B. et al. (2021), *Cell refractive index: Models, insights, applications and future perspectives*, Photodiagnosis and Photodynamic Therapy 33, 102096. https://doi.org/10.1016/j.pdpdt.2020.102096
