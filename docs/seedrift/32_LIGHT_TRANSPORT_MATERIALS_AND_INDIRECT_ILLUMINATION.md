# Light Transport, Materials, and Indirect Illumination

**Document state:** PROPOSED ENGINEERING SPECIFICATION  
**Implementation status:** Not implemented or measured by this document.

## 1. What the renderer must represent

Visible appearance is not just a light value. It is the result of incoming illumination interacting with material and participating media, then reaching the camera. Seedrift needs a consistent vocabulary for:
- Emission: energy produced by a material or process.
- Absorption: energy removed from the light field and often converted to heat or chemical energy.
- Reflection: light redirected from a surface.
- Transmission: light passing through a material.
- Refraction: direction change through a refractive boundary.
- Scattering: redirection within a medium such as fog, water, dust, spores or tissue.
- Fluorescence: absorbed energy re-emitted at a different wavelength; usually delayed negligibly for game rendering.
- Phosphorescence/bioluminescence: persistent or biologically generated emission, not ordinary reflection.

These are different physical processes and should not all be implemented as a generic emissive shader.

## 2. Surface response and PBR

Use physically based material parameters where appropriate:
- Base color/albedo: diffuse reflectance color, not a light source.
- Roughness: distribution of microfacet orientations; controls highlight width.
- Metallic: whether the surface behaves like a conductor in the chosen metal/roughness workflow.
- Normal: small-scale surface orientation detail.
- Ambient occlusion: local visibility approximation, not a substitute for global illumination.
- Emission: material-generated radiance.

A simplified rendering equation is:

L_o(x, w_o) = L_e(x, w_o) + integral over hemisphere [ f_r(x, w_i, w_o) L_i(x, w_i) (n dot w_i) d w_i ]

This expresses outgoing radiance as emitted light plus reflected incoming radiance weighted by the BRDF and cosine term. A real-time game uses approximations; the equation is a conceptual contract for how the terms relate.

Avoid multiplying albedo by direct light and then adding arbitrary ambient brightness without a defined color/exposure pipeline. Keep lighting in linear space; tone map to display space only at the end.

## 3. Reflection is not the same as indirect illumination

A glossy surface can reflect the sky or bright objects without illuminating nearby objects. Screen-space reflections and reflection probes are primarily appearance tools. Global illumination approximates light bouncing between surfaces and can brighten indirect areas.

For Seedrift:
- Use environment/sky reflections for broad outdoor specular response.
- Use reflection probes or baked solutions for suitable static spaces.
- Consider SDFGI/VoxelGI only after profiling and renderer compatibility review.
- Use cheap ambient/hemisphere approximations for distant or low-priority regions.
- Do not assume an emissive material automatically lights nearby surfaces. In Godot, emission alone does not affect nearby objects unless an indirect-lighting solution captures it.

## 4. Energy bookkeeping

The simulation may care about absorbed energy, while the renderer cares about perceived radiance. These should share material properties but not be conflated:
- A leaf's photosynthetically active radiation (PAR) absorption is not the same as its visible brightness.
- A dark mineral may absorb energy and heat while appearing dark.
- A fluorescent organism can emit visible light after absorbing UV/blue energy.
- A reflective shell can look bright without generating energy.
- A translucent membrane may transmit and scatter light.

Define material/organism optical properties in data: spectral bands or a simplified RGB/band model, reflectance, transmittance, absorption and emission yield. The visual shader reads a presentation subset; biology/thermal simulation reads the physically meaningful subset.

For a coarse energy ledger, incident energy can be partitioned into reflected + transmitted + absorbed fractions. Enforce nonnegative values and a sum no greater than one, with any remainder documented as unmodeled loss. This is a useful validation invariant, not a complete wavelength-resolved radiative-transfer model.

## 5. Organisms and organic materials

Potential material families:
- Opaque mineral/rock: PBR surface response; high roughness variation.
- Wet skin/mucus: dielectric specular response, roughness varying with hydration.
- Membrane: thin translucent layer, controlled transmission and subsurface approximation.
- Leaf/pigment: diffuse reflectance, backlighting/subsurface approximation, spectral absorption for photosynthesis.
- Fungal tissue: porous, moisture-dependent roughness and translucency.
- Shell/chitin: layered dielectric response; avoid treating all biological shells as metal.
- Bioluminescent tissue: emission controlled by organism state, chemical energy and visibility rules.
- Suspended spores/plankton: participating-medium scattering and/or instanced visible particles.

Subsurface scattering is costly and should be reserved for close hero organisms or use a cheaper wrap/backlight approximation at distance. Avoid per-cell unique materials; use shared shader variants and per-instance parameters.

## 6. Light hierarchy

Use a hierarchy rather than thousands of physical lights:
1. Primary star: one dominant directional light.
2. Secondary celestial sources: limited directional contribution or ambient approximation.
3. Sky/environment: broad indirect and specular illumination.
4. Local gameplay lights: few, short-range, relevant sources.
5. Emissive organisms/particles: visible emission; only selected nearby hero emitters contribute actual light.
6. Distant aggregate glow: baked/probe/volume or screen-space approximation, not thousands of OmniLight nodes.

Light selection must be deterministic and budgeted. Rank candidate local emitters by projected influence, distance, intensity and gameplay relevance. Hysteresis prevents rapid flickering as emitters enter/leave the budget.

## 7. Exposure and color management

Use a stable linear-light workflow and a deliberate exposure/tone-mapping policy. If automatic exposure is used, clamp its range and adaptation speed so bright bioluminescence does not cause the entire scene to pulse. Separate artistic night adaptation from biological photon/energy calculations. Validate day, twilight, moonlight, cave, underwater and bioluminescent scenes under the same pipeline.

## 8. Acceptance tests

- A neutral material under neutral light appears neutral.
- Doubling source irradiance increases linear illumination predictably before tone mapping.
- Roughness changes highlight shape, not the material's energy source.
- Emission is visible but does not silently create physical energy in the ecology model.
- Reflection-only effects do not claim to illuminate other objects.
- Absorbed, reflected and transmitted energy fractions remain bounded.
- Camera exposure changes do not alter simulated photosynthesis or organism energy budgets.
- Close, medium and distant representations preserve recognizable material identity.

## 9. Godot-specific notes

Godot's lighting documentation distinguishes direct light nodes, material emission, environment ambient/reflected light and global illumination. Its docs explicitly warn that emission does not light nearby objects unless baked or an indirect-lighting method captures it. Reflection from the background/sky is image-based specular lighting, not full scene-wide light transport. Choose GI according to renderer, scene mobility and measured hardware cost.

Sources:
- Godot 4.3, 3D lights and shadows: https://docs.godotengine.org/en/4.3/tutorials/3d/lights_and_shadows.html
- Godot 4.3, Environment and post-processing: https://docs.godotengine.org/en/4.3/tutorials/3d/environment_and_post_processing.html
- Godot 4.3, StandardMaterial3D: https://docs.godotengine.org/en/4.3/tutorials/3d/standard_material_3d.html
- PBRT, Physically Based Rendering, Reflection Models: https://pbr-book.org/4ed/Reflection_Models


## 10. Peer-reviewed translucent-material and tissue-optics basis

Jensen et al. (SIGGRAPH 2001) introduced a practical dipole-diffusion BSSRDF model for subsurface transport. The 2023 Computer Graphics Forum survey by Wang et al. explains that diffusion/BSSRDF approaches are useful for optically thick translucent materials but rely on geometry and illumination assumptions and are not general participating-media solvers. Jacques' review of tissue optical properties documents wavelength-dependent absorption and scattering, including dependence on chromophores and tissue microstructure.

Design consequence: do not assign one generic translucent shader to every organism. Thick tissue, thin membranes, transparent fluids, mineralized structures and particulate colonies need different approximations. In particular, diffusion can fail for thin layers and structures whose dimensions are comparable to the transport mean free path.

Research references:
- Jensen, H.W. et al. (2001), *A Practical Model for Subsurface Light Transport*, ACM SIGGRAPH. https://graphics.stanford.edu/papers/bssrdf/
- Wang, L. et al. (2023), *State of the Art in Efficient Translucent Material Rendering with BSSRDF*, Computer Graphics Forum. https://doi.org/10.1111/cgf.14998
- Jacques, S.L. (2013), *Optical properties of biological tissues: a review*, Physics in Medicine & Biology 58(11), R37–R61. https://doi.org/10.1088/0031-9155/58/11/R37
