# Seedrift Physical Simulation and Collision Research

**Date:** 2026-12-01  
**Repository:** `RamProjector/SRGG`  
**Target branch:** `feature/biome-ground-cover-instancing` (existing PR #97)  
**Engine baseline:** Godot 4.3, Compatibility renderer  
**Document type:** Research synthesis and implementation guidance; not a claim that the proposed physics systems are implemented.

## 1. Executive finding

Seedrift should evolve toward a **conservation-aware, multiscale planetary simulation**, not attempt to simulate every physical particle or solve every scientific equation everywhere. The core design problem is to make local high-detail simulation, regional approximations, and persistent planetary state exchange compatible quantities without creating discontinuities, runaway drift, or unbounded work.

The strongest architecture is:

```text
planetary boundary conditions and seeded fields
        ↓
shared state and material properties
        ↓
local mechanics / contact / fluids / heat / waves
        ↓
regional ecology / atmosphere / hydrology / chemistry
        ↓
slow geology / climate / population aggregates
        ↓
persistent cell state and deterministic reconstruction
```

Every subsystem should declare: state variables and units; spatial ownership; update cadence; inputs and outputs; conservation rules; numerical stability limits; persistence rules; and the fidelity tier at which it runs.

A physically grounded game simulation is not necessarily a high-fidelity scientific solver. It is a coherent approximation whose assumptions, units, transfers, and limits are explicit.

## 2. Current Seedrift baseline and evidence boundaries

The current branch already contains meaningful environmental simulation. The following are **source-inspection findings from earlier repository review**, not fresh runtime verification in this research update:

- `planet_sampler.gd` provides seeded elevation, temperature, moisture, erosion, ocean-depth, cave, and biome suitability signals, plus shared surface identity and tectonic signals.
- `planetary_geology.gd` supplies static seeded plate-boundary, uplift, trench, rift, and volcanism fields. It is not evolving plate tectonics or mantle convection.
- `RegionSimulation` advances bounded regional ecology and hydrology on deterministic fixed steps. It includes dormant fauna, fungal ecology, nutrient cycling, detritus, and aggregate ecological populations.
- `WeatherController` cycles weighted weather states; it is not a resolved atmospheric fluid solver.
- `AtmosphereController` models regional gas composition, layered profiles, wind transport, simplified reactions, cloud-water/precipitation behavior, emitters, and persistence. It is a regional approximation, not 3D CFD or a calibrated chemical-thermodynamic model.
- Creature simulation has distance-tier scheduling and a bounded event-driven cache. Distant ecological proxies exist, but a complete player-view residency system and safe suppression of every actor physics callback remain unfinished.
- Acoustics use bounded sound events, obstruction queries, material absorption, weather/wind coupling, and multiple obstruction surfaces. Frequency-dependent propagation, diffraction, reverberation, and full wave solving are not implemented.
- Terrain collision is currently closely coupled to generated clipmap/terrain meshes: the reviewed clipmap path derives concave/trimesh collision from ring meshes, while the terrain streamer also creates concave chunk collision. Visual rebuilds can therefore cause collision geometry rebuild work.
- The player uses `CharacterBody3D` and `move_and_slide()`; existing physical-material support provides gameplay surface/traction handling.
- Creature AI and movement remain coupled in actor physics processing. Disabling far-actor physics callbacks safely requires separating decision/physiology from movement and collision first.

Do not relabel these approximations as complete physical simulations. Do not treat a proposed equation, API, or architecture in this document as an implemented feature.

## 3. Conservation and state contracts

The central coupling layer should track conserved or explicitly non-conserved quantities.

### 3.1 Mass and species

For each material or chemical species (i):

[
rac{partial ho_i}{partial t} + \nabla\cdot(\rho_i\mathbf{u})
= \nabla\cdot(D_i\nabla\rho_i) + S_i + R_i
]

where advection transports material with a flow, diffusion smooths gradients, (S_i) represents external sources/sinks, and (R_i) represents chemical or biological conversion.

For a closed transfer between cells, the mass removed from the source must equal the mass added to the destination, apart from a documented boundary flux or reaction. Track carbon, nitrogen, sulfur, phosphorus/mineral nutrients, water, biomass, and detritus as distinct pools when their gameplay roles differ.

### 3.2 Momentum

For a continuum:

[
\rho\frac{D\mathbf{u}}{Dt} = \nabla\cdot\boldsymbol{\sigma} + \rho\mathbf{g} + \mathbf{f}
]

Momentum is relevant to fluids, impacts, moving debris, and structural response. The game does not need to globally conserve momentum for scripted character locomotion, but should not accidentally mix force, acceleration, velocity, and impulse units.

### 3.3 Energy

Use an explicit energy budget:

[
\frac{dE}{dt}=P_{in}-P_{out}+Q_{in}-Q_{out}+W
]

Heat, chemical energy, solar input, metabolic energy, and mechanical work should not be silently conflated. A system may intentionally discard energy for gameplay simplification, but the sink should be explicit.

### 3.4 Coupling contract

Every cross-system transfer should define:
- quantity, unit, and sign convention;
- source and destination state;
- whether it is a flux, impulse, reaction, or parameter change;
- conservation expectation;
- update cadence and time interval represented;
- clamping/overflow behavior;
- deterministic ordering and persistence.

This is the key protection against ecological energy inflation, nutrient duplication, water appearing during region transfers, and time-step-dependent outcomes.

## 4. Collision and rigid-body mechanics

### 4.1 Terrain collision: decouple physics from visual LOD

Current terrain collision is derived from terrain mesh generation. The recommended direction is a separate collision representation with its own resolution and lifecycle:

1. Keep visual rings free to rebuild and change detail.
2. Generate collision from a stable sampler and dedicated collision grid.
3. Use coarse static collision tiles at the edge of the gameplay bubble.
4. Use finer collision only near the player and active physical actors.
5. Share exact border samples between neighboring tiles to prevent cracks and ledges.
6. Reuse unchanged collision resources; avoid replacing active shapes merely because a visual mesh changed.
7. Budget collision cooking/replacement separately from visual mesh generation.

Godot 4.3 supports primitive, convex, and concave shapes with different performance and accuracy tradeoffs. Its guidance favors primitive shapes for dynamic bodies and concave/trimesh shapes for static level geometry; concave shapes are slower and should not be used as moving character/rigid-body collision. It also recommends keeping shape counts low and avoiding unnecessary transforms on collision shapes. [G1][G2]

### 4.2 Character contact and grounding

Keep `CharacterBody3D` as the basis for player locomotion. Improve reliability through measured tuning rather than indiscriminately enlarging shapes:

- capsule profile matched to actual body clearance;
- explicit floor-angle and up-direction behavior for the local planetary surface;
- ground snap and a short downward support probe;
- carefully scaled `safe_margin`;
- step-up/step-down handling for traversable ledges;
- slope-aware acceleration, braking, and traction;
- initial-overlap recovery distinct from forward movement tests;
- stable spawn/fall-recovery support and seam-crossing continuity.

Godot documents `safe_margin` as a collision-recovery margin that trades flexible contact detection against precision; very low scales may require smaller margins. `move_and_slide()` handles wall/slope detection and modifies velocity after slide collisions. [G3]

### 4.3 Predictive shape queries

Godot 4.3 `PhysicsDirectSpaceState3D` exposes `cast_motion()`, `collide_shape()`, `get_rest_info()`, and `intersect_shape()`. These can support predictive movement, landing checks, ledge probes, and contact inspection. Important caveat: `cast_motion()` ignores shapes the query shape is already overlapping, so overlap detection/recovery must be handled separately. Physics-space queries should be made at a safe point in the physics frame. [G4][G5]

### 4.4 Contact mechanics beyond arcade collision

For a future higher-fidelity local contact model, distinguish:
- normal contact and penetration correction;
- tangential friction and static/dynamic transition;
- restitution and impact energy loss;
- rolling resistance;
- contact compliance and damping;
- material hardness and fracture thresholds.

A simple Coulomb friction limit is:

[
|F_t|\leq \mu F_n
]

A restitution coefficient (e) describes the ratio of separating to approaching normal speed for an idealized impact. These parameters should be gameplay-tuned and bounded; full Hertz-Mindlin contact is unnecessary for ordinary character movement but may become useful for rocks, granular piles, or deformable props.

### 4.5 Collision layers and masks

Design collision categories from actual interaction requirements, then define each body's mask explicitly. Candidate conceptual groups are terrain, static environment, player, active fauna, interactables, triggers, projectiles/moving hazards, and specialized environment geometry. These are a design proposal, not a statement about the current project's exact layer bit assignments.

## 5. Fluids, atmosphere, and weather

### 5.1 Navier–Stokes and practical CFD tiers

For an incompressible Newtonian fluid:

[
\rho(\partial_t\mathbf{u}+\mathbf{u}\cdot\nabla\mathbf{u})
=-\nabla p+\mu\nabla^2\mathbf{u}+\rho\mathbf{g},
\qquad \nabla\cdot\mathbf{u}=0
]

This governs fluid momentum and mass continuity. NASA's CFD overview explains that practical solutions use numerical approximations such as finite difference, finite volume, finite element, and spectral methods. [F1]

Seedrift should not run full DNS across the planet. A practical hierarchy is:
- planetary: seeded climate and pressure boundary fields;
- regional: coarse wind, humidity, pressure, and moisture transport;
- local: small fluid/particle effects around the player, vents, streams, or storms;
- visual: shader/VFX representation that does not claim to be the physical state.

RANS-style mean-flow approximations or simple semi-Lagrangian advection can be considered for regional weather if the current regional model needs stronger flow coherence. LES/DNS are not justified as a default game-world solver.

### 5.2 Hydrology and porous soil

Surface runoff, infiltration, soil storage, groundwater recharge, evaporation, and stream flow should be connected by water accounting. A useful porous-flow foundation is Darcy's law:

[
\mathbf{q}=-K\nabla(h+z)
]

For unsaturated soil, Richards' equation provides a more detailed moisture-flow model:

[
\frac{\partial\theta}{\partial t}
=\nabla\cdot[K(\theta)\nabla(h+z)]-S
]

where (	heta) is volumetric water content, (K) hydraulic conductivity, (h) pressure head, (z) elevation head, and (S) a sink such as root uptake. USGS material documents Darcy-Buckingham/Richards approaches for unsaturated-zone flow. [F2]

For Seedrift, use a regional soil bucket first: rainfall input, infiltration capacity, runoff overflow, evaporation, root uptake, drainage, and groundwater exchange. Upgrade to a Richards-like solver only where local wet ground, landslides, or subsurface gameplay needs it.

### 5.3 Sediment and erosion

Erosion should move sediment rather than merely lower terrain height. Track sediment production, transport capacity, deposition, and export. Stream power:

[
\Omega=\rho g Q S
]

is a useful qualitative indicator of a stream's capacity to do geomorphic work. USGS and USACE sources describe stream power and sediment transport relationships. [F3]

Use bounded regional sediment pools and local visual erosion decals/mesh updates. Do not mutate the whole planet mesh continuously.

### 5.4 Cloud and precipitation state

Cloud-water condensation, evaporation, precipitation, and surface hydrology should share water mass. Avoid allowing the atmosphere and hydrology systems to each create independent rain totals. The existing cloud-water approximation can become more physically coherent by making water transfer explicit between vapor, cloud liquid/ice, precipitation, soil, surface water, and groundwater.

## 6. Thermodynamics, climate, and phase change

### 6.1 Energy balance

A planetary energy budget begins with incoming stellar radiation, reflected shortwave energy, absorbed energy, outgoing longwave radiation, and redistribution by atmosphere and surface. NASA's Earth energy-budget material is a useful conceptual reference, though Seedrift parameters must be derived for its fictional planet. [F4]

[
C\frac{dT}{dt}=F_{absorbed}-F_{emitted}+F_{transport}
]

Use this as a slow climate/region budget, not as a complete climate model.

### 6.2 Heat transfer

Conduction follows Fourier's law:

[
\mathbf{q}=-k\nabla T
]

Radiative exchange can be approximated by Stefan–Boltzmann emission:

[
P=\epsilon\sigma A T^4
]

Convection is represented through a heat-transfer coefficient or a local fluid solver. Distinguish material temperature from air temperature and avoid applying the same temperature delta independently in several subsystems.

### 6.3 Phase changes

Melting, freezing, evaporation, condensation, and sublimation require latent heat:

[
Q=mL
]

A phase change can consume or release energy without an immediate temperature change. This matters for frost, snow/ice, wet surfaces, clouds, and thermal hazards.

### 6.4 Planetary seasons and rotation

Stellar flux scales with inverse-square distance:

[
F=\frac{L}{4\pi r^2}
]

Axial tilt, orbital eccentricity, and precession change the spatial and temporal distribution of insolation. Rotation introduces Coriolis and centrifugal terms in a rotating reference frame. These are potential world-generation/climate features, not requirements for the current bounded cyclic surface slice.

## 7. Soil, geology, granular matter, and structures

### 7.1 Effective stress and slope stability

Pore-water pressure reduces effective stress:

[
\sigma'=\sigma-u
]

A rise in pore pressure can reduce soil strength and trigger slope failure. Couple rainfall infiltration, soil saturation, pore pressure, slope, and material cohesion/friction. USGS and geotechnical sources document this relationship in landslide and slope-stability contexts. [F5]

### 7.2 Granular physics

Sand, ash, loose soil, and debris behave as granular materials. Useful state includes packing fraction, grain-size class, friction, cohesion, water content, and slope. Start with cellular or regional transport rules; reserve discrete element methods (DEM) for small local piles if physically interactive granular flow becomes a central feature.

### 7.3 Geomechanics and fracture

Stress and strain provide a basis for rock/structure deformation. A simple elastic relation is:

[
\boldsymbol{\sigma}=\mathsf{C}:\boldsymbol{\varepsilon}
]

Fracture mechanics can use a stress-intensity threshold (K_I\geq K_{IC}) for crack growth. Full finite-element structural simulation is likely unnecessary globally, but local breakable structures or unstable rock formations could use simplified beams/springs or a bounded FEM patch.

### 7.4 Planetary interior

Mantle convection, crustal stress, volcanism, and geothermal gradients are coupled processes. The current static tectonic fields should not be described as evolving plate mechanics. A future slow interior model could track regional heat, plate-boundary stress, uplift/subsidence, magma/volatile reservoirs, and event probabilities. It should advance far more slowly than player physics.

## 8. Chemistry and biogeochemical cycles

### 8.1 Reaction kinetics

A simple reaction rate can be represented as:

[
r=k[A]^m[B]^n,
\qquad
k=A_0e^{-E_a/(RT)}
]

Temperature dependence via Arrhenius behavior is important, but a game should use a small curated reaction network rather than attempting unrestricted chemistry. EPA materials discuss atmospheric photolysis and oxidation pathways; NIST resources cover combustion and fire science. [F6][F7]

### 8.2 Carbon, nitrogen, sulfur, and mineral nutrients

Represent ecosystem material as linked pools:
- atmospheric gases;
- dissolved/soil inorganic nutrients;
- living plant and fungal biomass;
- animal biomass;
- detritus and carcasses;
- mineral/rock reservoirs.

Transfers should use stoichiometric coefficients and explicit yields. Decomposition returns only a bounded fraction to available nutrients; the remainder may remain in stable organic matter, be respired, or leave the modeled region. Nitrogen fixation, nitrification/denitrification, sulfur oxidation/reduction, and phosphorus weathering are candidate processes, each gated by environmental conditions.

### 8.3 Fire and combustion

Fire requires fuel, oxygen, heat, and a propagation mechanism. Heat release can be approximated by:

[
\dot Q=\dot m_f\Delta H_c
]

Fuel moisture, fuel geometry, oxygen availability, wind, and heat transfer affect spread and extinction. NIST fire-dynamics research is a useful grounding source. [F7] Fire should consume biomass and oxygen, release heat and gases, create ash/char/detritus, and feed back into soil and atmospheric state. Do not add a fire visual effect that leaves the underlying fuel and gas state unchanged.

## 9. Plant and fungal biophysics

### 9.1 Photosynthesis and transpiration

Plant growth should be limited by light, water, temperature, carbon availability, and nutrients. A simplified photosynthetic production model can use a minimum/limiting-factor formulation:

[
P_{net}=\min(P_{light},P_{water},P_{nutrient},P_{temperature})-R
]

Transpiration links soil water, root uptake, stomatal conductance, humidity, and atmospheric vapor. This is a useful bridge between flora, soil, and atmosphere.

### 9.2 Plant structure and biomechanics

Plant stems/branches respond to gravity, wind drag, stiffness, and breakage. For gameplay, use procedural bending and threshold-based damage; do not simulate a full finite-element plant for every instance. Roots can affect soil cohesion and erosion resistance at aggregate scale.

### 9.3 Fungal and microbial networks

Fungal biomass, decomposition, nutrient uptake, spore dispersal, and plant interactions should use mass-balanced regional transfers. A future network model could represent sparse hyphal connections between habitat patches, with bounded transport of nutrients/water and explicit costs. Do not imply that current regional fungal aggregates already model a spatially continuous mycelial network.

## 10. Fauna and ecological energetics

Individual-based simulation is appropriate near the player; aggregate population dynamics are appropriate at distance. The current regional model already includes dormant physiology, movement, predation, detritus, nutrient feedback, fungal ecology, and aggregate guilds. Further research should focus on consistent energy and biomass transfer across active and dormant states.

A basic predator-prey model is:

[
\frac{dN}{dt}=rN-aNP,
\qquad
\frac{dP}{dt}=eaNP-mP
]

It is useful for reasoning about population feedback, not a substitute for species-specific behavior, resource limits, climate stress, reproduction, and stochastic events.

For each animal, distinguish stored energy, metabolic expenditure, movement cost, growth/reproduction cost, damage, and energy gained from consumed biomass. A successful attack must not grant a full meal if only a fraction of prey biomass was removed. Dormant proxies and active actors must share compatible state and transfer rules.

## 11. Waves, acoustics, optics, and electromagnetism

### 11.1 Acoustics

Sound propagation depends on medium density, compressibility, temperature, and flow. A simplified sound speed is:

[
c=\sqrt{K/\rho}
]

Realistic acoustic behavior also includes frequency-dependent absorption, reflection, diffraction, refraction, occlusion, and reverberation. Seedrift's bounded event-and-ray system is a reasonable game architecture; future extensions should add frequency bands/material spectra and bounded reverberation rather than a full wave solver for every sound.

### 11.2 Seismic waves

Seismic P/S waves and surface waves can communicate tectonic events over long distances. A game model can use distance, attenuation, material layers, and event magnitude to drive warning cues, environmental responses, and discovery. This can reuse the same event propagation architecture as sound, but should not be mistaken for audible sound physics.

### 11.3 Optics and radiative transfer

Beer-Lambert attenuation:

[
I=I_0e^{-\tau}
]

can approximate fog, spores, dust, and water visibility. Rayleigh scattering has stronger wavelength dependence at shorter wavelengths, which helps explain sky color. Keep rendering effects separate from physical concentration and optical depth state.

### 11.4 Electromagnetism, plasma, and aurora

The Lorentz force is:

[
\mathbf{F}=q(\mathbf{E}+\mathbf{v}\times\mathbf{B})
]

A full magnetohydrodynamic model couples conducting fluid flow to magnetic fields and is far beyond the current need. A plausible aurora or electrical storm can instead use a reduced model driven by magnetic-field regions, charged-particle input, atmospheric composition, and energy deposition. Treat it as a controlled visual/region event model unless a gameplay system truly needs plasma dynamics.

## 12. Additional physics domains worth retaining for future research

These domains were identified as extensions beyond the initial collision and environmental work:

- **Crystallography and mineral formation:** nucleation, crystal growth, temperature/pressure/chemistry-dependent mineral phases; suitable for deposits and scan discoveries.
- **Geochemistry:** mineral dissolution, precipitation, oxidation state, pH/redox approximations, and water-rock interaction.
- **Tides and orbital mechanics:** tidal forcing, dissipation, and tidal heating where moons/oceans are part of the world design.
- **Planetary dynamo:** slow conductive-fluid motion and magnetic-field generation; likely represented by seeded fields and regional events, not a live MHD solver.
- **Radiation and particle transport:** attenuation, shielding, dose accumulation, and energy deposition for solar/cosmic hazards; only implement if radiation is a real survival mechanic.
- **Poroelasticity and thermoelasticity:** coupling pore pressure/temperature to deformation; valuable for a small set of landslide, vent, or unstable terrain patches.
- **Uncertainty and sensitivity:** parameter ranges, sensitivity analysis, calibration, and confidence labels so procedural parameters are not mistaken for measured physical constants.

## 13. Numerical methods and stability rules

### 13.1 Choose methods by state type

| Problem | Suitable method family | Seedrift-scale use |
|---|---|---|
| Scalar fields (temperature, concentration) | finite difference / finite volume | regional grids or cell aggregates |
| Conservation-heavy transport | finite volume | water, sediment, gases, nutrients |
| Local deformable structures | finite element | selected breakable/interactive objects |
| Local fluids/free surfaces | SPH or grid-particle hybrid | small bounded effects only |
| Granular piles | DEM / position-based methods | small local areas |
| Character movement | kinematic collision queries | player and active fauna |
| Planet-wide slow state | deterministic regional aggregates | climate, geology, populations |

### 13.2 Stability and timestep

Explicit diffusion schemes have timestep restrictions tied to cell size and diffusivity. Advection schemes should respect a CFL-like condition:

[
C=\frac{|u|\Delta t}{\Delta x}\lesssim 1
]

The exact bound depends on the scheme and dimensionality. Do not assume that a stable one-second regional step remains stable after increasing velocity, diffusivity, or grid resolution.

### 13.3 Multirate scheduling

Use separate clocks:
- fast: collision, player movement, active actor movement;
- medium: local fluids, weather, atmosphere, chemistry, water;
- slow: vegetation, population aggregates, decomposition, groundwater;
- very slow: climate drift, tectonic/interior state, mineral formation.

When a slow system advances, it must consume the elapsed interval consistently. Do not apply a single large delta to nonlinear processes without substeps or a stable approximation.

### 13.4 Determinism and region boundaries

- Use stable cell/region IDs and deterministic seeds.
- Define a canonical update order for transfers between neighboring regions.
- Prevent double-processing at shared boundaries.
- Use conservative remapping when changing resolution or moving state between active and proxy tiers.
- Persist sufficient state to reproduce future random outcomes.
- Clamp invalid/non-finite input at system boundaries and record meaningful diagnostics.
- Avoid hidden dependence on frame rate or scene-tree iteration order.

## 14. Collision, visual, navigation, and simulation residency are separate

A visible object does not necessarily need collision; a collidable object does not necessarily need detailed rendering; a distant animal does not need a full actor node to retain ecological identity.

Maintain separate residency decisions for:
- render and animation;
- collision;
- navigation;
- AI/decision updates;
- physiology/ecology;
- audio/listening;
- persistence.

The proposed tiering is:

| Tier | Rendering | Collision/navigation | Simulation |
|---|---|---|---|
| Near gameplay | detailed | full required set | full actor behavior |
| Mid-distance | simplified | selective | lower-frequency proxy |
| Far region | optional distant representation | none by default | aggregate regional state |
| Dormant/persistent | none | none | event-time/aggregate updates |

The distance values in prior player-view research (for example, near gameplay around 0–25 m, proxy tiers beyond that) are starting hypotheses only, not validated project constants. Relevance should also include camera direction, velocity prediction, interaction/mission importance, sound events, and persistence priority. Hysteresis prevents rapid tier oscillation.

## 15. Recommended implementation sequence

This is a dependency-ordered research recommendation, not authorization to change code or a declaration of scheduled work.

1. **Publish a shared physical-state contract:** units, material IDs, conserved pools, transfer rules, and fixed-step ownership.
2. **Decouple terrain collision from visual LOD:** dedicated collision sampling, stable chunk borders, and bounded collision rebuilds.
3. **Complete actor simulation tiers:** separate decisions/physiology from movement so far actors can stop physics callbacks without losing ecological continuity.
4. **Unify soil-water-nutrient state:** water balance, infiltration/runoff/drainage, nutrient availability, plant uptake, decomposition, and erosion.
5. **Strengthen energy and biomass accounting:** flora, fauna, fungi, detritus, predation, reproduction, and atmospheric gas fluxes.
6. **Improve atmosphere and fluid coherence:** shared water and gas budgets, bounded advection/diffusion, and explicit approximation levels.
7. **Add local material/contact features only where gameplay needs them:** granular piles, fracture, deformable terrain patches, or fluid interactions.
8. **Add slow planetary processes only after regional conservation is dependable:** orbital climate forcing, evolving geology, interior heat, and magnetic/auroral events.

The first practical milestone is not full CFD or a planet-wide finite-element model. It is a single coherent regional control volume that can account for water, energy, carbon/nutrients, biomass, and sediment across atmosphere, soil, flora, fauna, and detritus.

## 16. Explicit non-goals and cautions

- Do not simulate every gas molecule, water particle, soil grain, or organism globally.
- Do not replace Godot's character collision with a bespoke rigid-body solver.
- Do not equate visual LOD with physics or AI residency.
- Do not rebuild collision meshes whenever visual terrain changes.
- Do not use unbounded per-particle/per-agent simulation for scalar planetary fields.
- Do not claim a physically plausible approximation is a validated scientific model.
- Do not tune constants from equations alone; fictional planetary parameters require authored ranges and gameplay calibration.
- Do not claim performance gains without representative hardware profiling.
- Do not treat this research document as evidence that any proposed system has been implemented or validated.

## 17. References

The following primary technical references ground the equations and engine-specific guidance. The references support general methods; they do not validate Seedrift's fictional planetary parameters.

- [G1] Godot 4.3, **Collision shapes (3D)**: https://docs.godotengine.org/en/4.3/tutorials/physics/collision_shapes_3d.html
- [G2] Godot 4.3, **PhysicsBody3D / collision-shape guidance**: https://docs.godotengine.org/en/4.3/classes/class_physicsbody3d.html
- [G3] Godot 4.3, **CharacterBody3D**: https://docs.godotengine.org/en/4.3/classes/class_characterbody3d.html
- [G4] Godot 4.3, **PhysicsDirectSpaceState3D**: https://docs.godotengine.org/en/4.3/classes/class_physicsdirectspacestate3d.html
- [G5] Godot 4.3, **Ray-casting and physics-space access**: https://docs.godotengine.org/en/4.3/tutorials/physics/ray-casting.html
- [F1] NASA Glenn Research Center, **Navier–Stokes Equation**: https://www1.grc.nasa.gov/beginners-guide-to-aeronautics/navier-strokes-equation/
- [F2] USGS, **Unsaturated-zone flow and Richards equation**: https://www.usgs.gov/
- [F3] USGS / USACE, **Stream power and sediment transport**: https://www.usgs.gov/ and https://www.usace.army.mil/
- [F4] NASA, **Earth's Energy Budget**: https://science.nasa.gov/earth/earth-observatory/earths-energy-budget/
- [F5] USGS, **Landslide hazards and groundwater / pore pressure**: https://www.usgs.gov/programs/landslide-hazards
- [F6] US EPA, **Atmospheric chemistry and photochemical processes**: https://www.epa.gov/
- [F7] NIST, **Fire Dynamics and combustion research**: https://www.nist.gov/
- [F8] TEOS-10, **Thermodynamic Equation of Seawater**: https://www.teos-10.org/

## 18. Change and verification record

- This file consolidates research from Seedrift conversations on collision architecture, rigid-body mechanics, fluid dynamics, soil physics, hydrology, sediment transport, planetary climate, combustion, atmospheric chemistry, ecology, optics, acoustics, electromagnetism, phase changes, numerical methods, and multiphysics coupling.
- Repository implementation statements are explicitly marked as source-inspection findings from earlier review.
- No gameplay code, scenes, physics settings, or runtime systems are changed by this document.
- No Godot import, parser check, test suite, gameplay run, performance benchmark, or audit was run for this documentation commit.
