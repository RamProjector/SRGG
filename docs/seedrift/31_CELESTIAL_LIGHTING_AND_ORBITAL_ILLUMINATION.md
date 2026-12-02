# Celestial Lighting and Orbital Illumination

**Document state:** PROPOSED ENGINEERING SPECIFICATION  
**Scope:** Sun, moons, orbital geometry, day/night, eclipses, phase, irradiance and planet-scale illumination.  
**Implementation status:** Not implemented or measured by this document.

## 1. Core decision

Do not represent the Sun by placing an OmniLight thousands or millions of kilometres away. Use a celestial ephemeris/state model to calculate the direction and radiometric contribution of each star, then drive a DirectionalLight3D and sky representation from that state. The apparent position and the light direction must be derived from the same authoritative celestial state.

A directional light models parallel rays from a very distant source. Its transform origin is irrelevant; its orientation determines ray direction. This is exactly the useful approximation for sunlight over a local scene. Godot documents DirectionalLight3D as the distant-Sun model and notes that it is among the cheapest light types to compute. (Godot 4.3: 3D lights and shadows; DirectionalLight3D class.)

## 2. Separate astronomy from rendering

Maintain simulation state independently of Godot nodes:
- Body identifier, parent body, radius, mass (if needed), orbit/rotation parameters.
- Position and velocity in a consistent world coordinate system.
- Rotation axis/orientation and angular velocity.
- Stellar luminosity or reference irradiance.
- Atmospheric state and surface properties.
- Simulation time and time-scale.

For a circular orbit, a first approximation is position from orbital radius and angular phase. For more accurate eccentric orbits, solve Kepler's equation and transform orbital-plane coordinates into the world frame. Do not update orbital position by accumulating floating-point movement indefinitely; derive it from epoch + elapsed simulation time to limit drift.

Use double precision for large-scale astronomy calculations if the chosen world coordinate scale requires it, then convert local camera-relative vectors to renderer precision. Do not pass astronomical coordinates directly into ordinary scene transforms.

## 3. Solar irradiance and distance

For a star with luminosity L at distance r, the idealized irradiance normal to incoming rays is:

E(r) = L / (4 pi r^2)

If a reference irradiance E0 is known at reference distance r0:

E(r) = E0 (r0/r)^2

For a surface with unit normal n and direction toward the source s, direct illumination is proportional to:

E_surface = E(r) max(0, n dot s)

This is a simplified direct-light term. Atmospheric transmission, surface reflectance, shadowing, and exposure are separate factors. Keep physical irradiance values in simulation data; map them to engine exposure and light-energy controls through a calibrated renderer adapter. Never use artistic light-energy multipliers as the authoritative climate/biology energy input.

The finite angular radius of the star matters for the visible disk and soft penumbra. The Sun's angular diameter as seen from Earth is about 0.5 degrees; other Seedrift star/planet configurations should calculate angular radius from physical radii and distances rather than hard-code Earth's value.

## 4. Planet rotation, local solar time and terminator

Given planet center C, surface point P and star position S:
- Surface normal n = normalize(P - C) for a spherical approximation; use the terrain/geodetic normal for local surface shading.
- Direction to star s = normalize(S - P).
- Solar elevation follows asin(n dot s).
- Day/night classification should use the sign and a twilight band around n dot s = 0, with atmosphere determining twilight duration and color.

The renderer's directional light direction, sky disk direction, solar clock, solar heating input, and ecological day/night schedules must all use the same calculated s and simulation time. This prevents visual noon disagreeing with plant photosynthesis or creature circadian schedules.

## 5. Moonlight is reflected sunlight

The Moon is not a second star. Its visible illumination is sunlight reflected from its surface. Model it as:
1. A body with orbit and rotation.
2. A visible phase determined by the star–moon–observer geometry.
3. A reflected-light contribution derived from incident stellar irradiance and lunar reflectance/albedo/phase response.
4. A visible disk and optional surface detail.
5. An indirect environmental contribution, approximated separately.

For a simplified diffuse moon, reflected radiance depends on incident irradiance, reflectance, and the angle between illumination and surface normal. A more realistic phase function is required to reproduce opposition surge, roughness and non-Lambertian regolith behavior. Do not equate the Moon's full-disk brightness with a point light's arbitrary energy.

For local real-time rendering, a second DirectionalLight3D can approximate moonlight because moonlight arrives from a distant body. Set its direction from the moon position and calibrate its intensity from reflected sunlight. The moon should be much dimmer than daylight under Earth-like conditions, but do not hard-code an Earth ratio for an alien moon: derive it from stellar irradiance, albedo, phase, distance and atmosphere. The visual moon disk and the illumination light are two renderings of one moon state, not unrelated objects.

## 6. Eclipses and occultation

A solar eclipse occurs when the moon blocks part or all of the star as seen from a surface point. A physically grounded model computes angular disks and overlap, or uses a cheaper scalar eclipse factor from their apparent angular radii and angular separation. Multiply direct solar irradiance by the visible fraction of the stellar disk. A lunar eclipse occurs when the planet's shadow intersects the moon; the moon's reflected-light input then changes, with atmospheric refracted light optionally represented as a red tint.

Do not create eclipse effects from a timed post-processing animation detached from orbital geometry. That produces visual/physical disagreement.

## 7. Two-scale solution for a spherical world

A single directional light can illuminate a local camera region, but a spherical planet has changing surface normals and a terminator across its global surface. Use:
- Global astronomy state for star/moon positions and illumination.
- Per-region or per-chunk local solar direction and day/night data.
- Local renderer light orientation for the player's current region.
- Material/biome shading and atmospheric horizon treatment.
- Simulation-side solar flux per habitat cell for climate and biology.

When the player moves far enough that local basis changes materially, update the renderer's local light frame smoothly or rebuild the local scene origin. Avoid trying to illuminate an entire sphere with one flat local scene light and assuming its orientation is correct everywhere.

## 8. Multiple stars and moons

Represent multiple stars as a list of sources with independent position, spectrum/color approximation, luminosity and eclipse geometry. Rendering support and cost must be profiled: the primary star can be the primary directional light; secondary stars may be approximated in sky/material/ambient contribution or a small number of additional lights.

Multiple moons should not automatically become one shadow-casting light each. Select the dominant visible/illuminating moon for direct real-time lighting; represent weaker moons through sky disks and a combined low-cost illumination term unless profiling supports more.

## 9. Physical simulation versus visual rendering

Solar flux should feed climate and biological systems on their own simulation cadence. The renderer may update every frame for smooth celestial motion, while ecology and thermal models update at coarser scheduled intervals. They share the same authoritative ephemeris state, not the same update frequency.

Store physical units and assumptions in data. Keep art-direction overrides explicit and separate. If the star is fictional, document its luminosity, spectrum approximation, radius and orbital parameters as world canon.

## 10. Validation cases

- Equinox and solstice (if axial tilt exists).
- Polar day/night and twilight behavior.
- Correct sunrise/sunset direction while orbit/rotation advances.
- Full, quarter and new moon phases.
- Moon position and phase agree with illumination direction.
- Solar and lunar eclipses occur only at valid alignments.
- Solar irradiance follows inverse-square distance.
- Rotating the planet changes local illumination but not star ephemeris.
- Save/load at a fixed simulation time reproduces celestial state.
- Renderer and climate solar flux agree within a defined tolerance.

## 10.1 Kharon canon constraint: sunless rogue planet

The current world-bible record describes Kharon as a sunless rogue planet. Therefore the general star/planet/moon model above is an engine capability, not permission to add an ordinary local Sun, solar day, or sunlight-driven ecology to Kharon.

For Kharon specifically:
- Do not create a nearby sun or Earth-like day/night cycle unless the world bible is deliberately revised.
- Distant background stars can provide sky appearance, but their illumination at interstellar distances is extremely weak. Do not use a distant star as a bright directional key light without a physically justified nearby source.
- A moon can reflect incident starlight, but if the only source is distant stars its reflected illumination will be correspondingly faint. The visible moon disk may be detectable while contributing negligible surface lighting.
- The primary environmental illumination should be derived from established canon: internal/geothermal sources where exposed, atmospheric/mineral/chemical glow if supported by the setting, and bioluminescent organisms. These are distinct sources with different spatial ranges and shadow behavior.
- The documented four-minute pulse must remain its own canon-defined phenomenon until its physical cause and emitted spectrum are established. Do not silently reinterpret it as sunlight, a stellar cycle, or a global light pulse.
- If a future story/world revision introduces a luminous companion, captured star, artificial orbital source, or other bright external illuminant, add its physical parameters and update the celestial model explicitly.

This distinction affects gameplay and ecology: photosynthesis-like organisms cannot be assumed to use ordinary solar PAR. Their energy source must be specified (chemosynthesis, geothermal gradients, thermal/chemical gradients, weak stellar input, or biologically captured light) and validated against the world-bible rules.

## 11. Godot 4.3 constraints

Godot 4.3 DirectionalLight3D is the appropriate distant-source representation. PhysicalSkyMaterial uses the first DirectionalLight3D and supports one sun; its sky model is Preetham analytic daylight, not a full arbitrary planetary atmosphere simulator. The sky can be customized when the game's atmosphere requires more control. Directional shadows have a cost and resolution tradeoffs; tune shadow distance and split count for the camera's relevant region.

Sources:
- Godot 4.3, 3D lights and shadows: https://docs.godotengine.org/en/4.3/tutorials/3d/lights_and_shadows.html
- Godot 4.3, DirectionalLight3D: https://docs.godotengine.org/en/4.3/classes/class_directionallight3d.html
- Godot 4.3, PhysicalSkyMaterial: https://docs.godotengine.org/en/4.3/classes/class_physicalskymaterial.html
- NASA, Moon phases and reflected sunlight: https://science.nasa.gov/moon/moon-phases/
- NASA, Moon facts and reflectance context: https://science.nasa.gov/moon/facts/


## 12. Peer-reviewed atmospheric-scattering basis

The atmospheric model in this document is grounded in Bruneton and Neyret's precomputed atmospheric scattering work (Eurographics Symposium on Rendering, 2008), which treats Rayleigh and Mie scattering and multiple scattering through precomputed transport data. Hillaire's production-oriented sky/atmosphere method (Computer Graphics Forum, 2020) is a complementary real-time design reference.

These methods support the architecture of a compact atmosphere representation, but neither paper justifies inventing a bright solar sky for Kharon. Their incident-light assumptions must be supplied by the world model. In a sunless environment, a scattering medium redistributes the radiance it receives; it is not an energy source.

Research references:
- Bruneton, E. & Neyret, F. (2008), *Precomputed Atmospheric Scattering*, Computer Graphics Forum 27(4). https://doi.org/10.1111/j.1467-8659.2008.01245.x
- Hillaire, S. (2020), *A Scalable and Production Ready Sky and Atmosphere Rendering Technique*, Computer Graphics Forum 39(4). https://doi.org/10.1111/cgf.14050
