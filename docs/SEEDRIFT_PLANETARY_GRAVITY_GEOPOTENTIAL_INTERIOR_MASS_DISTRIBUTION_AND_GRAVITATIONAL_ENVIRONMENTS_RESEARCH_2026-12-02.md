# Seedrift Planetary Gravity, Geopotential, Interior Mass Distribution and Gravitational Environments Research

**Date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Status:** Research and proposed architecture only. No runtime implementation or validation is claimed.

## 1. Executive synthesis

Gravity in a planetary simulation should be represented as a field derived from mass distribution, distance, rotation and reference frame. A single scalar surface-gravity value is useful as a baseline, but it cannot describe an oblate rotating planet, local density anomalies, mountains, basins, subsurface structures, moons, orbital motion or tidal gradients.

The recommended architecture separates:
- **Gravitation:** attractive acceleration produced by mass.
- **Rotating-frame effects:** centrifugal and Coriolis terms used when equations are expressed in a rotating frame.
- **Effective gravity:** the apparent local acceleration field relevant to weight and hydrostatic balance in a specified frame.
- **Geopotential:** scalar potential whose gradient produces the relevant field, with explicit sign convention.
- **Gravity anomalies:** departures from a declared reference field.
- **Tidal forcing:** differential gravity across an extended body.
- **Domain response:** motion, deformation, fluid flow, biological mechanics and atmospheric escape.

Seedrift should begin with a planetary monopole plus a rotation-aware effective field, then add low-degree spherical harmonics and local anomaly patches only where they materially affect gameplay or scientific outcomes. Exact point-mass N-body simulation is not necessary for every entity. A deterministic hierarchy can combine analytic planetary fields, precomputed harmonic models, local mass approximations and domain-specific subgrid responses.

A crucial architecture rule: the gravity service supplies acceleration, potential and optionally gradients. It must not independently move creatures, erode terrain, circulate oceans or deform the mantle. Those systems own their state and consume gravitational forcing.

## 2. Scope and terminology

This study covers:
- Newtonian gravitation and limits of Newtonian approximation;
- gravitational potential, acceleration, gradients and tidal tensors;
- planetary mass, radius, density, shape and internal structure;
- rotating-frame effective gravity, centrifugal and Coriolis effects;
- geopotential, reference ellipsoids, geoid-like equipotentials and anomalies;
- spherical harmonics, gravity missions and local mass anomalies;
- gravity with altitude, depth and heterogeneous geology;
- hydrostatic equilibrium, isostasy and figure of rotating bodies;
- orbital dynamics, escape speed and atmospheric retention;
- tides, Roche limits, tidal deformation and heating;
- fluid, cryosphere, sediment, biology and locomotion responses;
- numerical methods, precision, streaming and proposed Seedrift contracts.

Terminology varies across physics and geodesy. This document states its conventions explicitly and recommends that code APIs do the same.

## 3. Newtonian gravitation

For two point masses, the attractive force magnitude is F = G m1 m2 / r², directed along the line joining them. The acceleration of a test mass due to a source mass is independent of the test mass in the ideal Newtonian model: a = -GM r_vector / |r_vector|³ when the vector points from source to test location.

The gravitational constant G and a body's gravitational parameter μ = GM are fundamental inputs. In planetary navigation and orbital mechanics, μ is often better constrained and numerically more convenient than separately estimating G and M.

For an extended body, the field is the vector sum/integral of contributions from all mass elements. Outside a perfectly spherically symmetric body, the field is exactly equivalent to a point mass at its center. Outside a non-spherical or heterogeneous body, higher-order terms remain.

The inverse-square approximation is excellent for many gameplay scales, but local geology, shape and rotation can create meaningful deviations in precision geodesy, low-altitude orbital motion and specialized surface environments.

## 4. Potential and field conventions

A gravitational potential is a scalar field. One common convention defines potential per unit mass as Φ = -GM/r, so acceleration is a = -∇Φ. Other geodetic conventions use a positive gravitational potential U = GM/r and define acceleration with the opposite gradient sign. Both can be valid if used consistently.

Seedrift APIs must document:
- potential sign convention;
- whether potential is per unit mass (J/kg or m²/s²);
- coordinate frame;
- whether centrifugal potential is included;
- whether the source is gravitation-only or effective gravity;
- reference epoch and model version for time-dependent fields.

The gravitational acceleration is a vector in m/s². The gradient of acceleration (gravity-gradient tensor) has units s⁻². Potential differences are especially useful for energy and escape calculations, while acceleration drives local dynamics.

Never mix a positive geodetic potential with a negative physics potential without an explicit conversion boundary.

## 5. Superposition and mass ownership

Newtonian gravity obeys superposition: total acceleration is the sum of each source contribution. This makes multi-source fields composable, but only if mass is not double-counted.

A world simulation should define which mass is represented by:
- planetary background monopole;
- global harmonic residual;
- local geological anomaly;
- explicit dynamic body (moon, asteroid, vehicle);
- atmosphere/ocean mass redistribution, if time-variable gravity is modeled.

If a terrain chunk's density is already represented in a global gravity model, adding the same chunk again as a point mass double-counts it. Local anomaly patches must be defined as residuals relative to the background model.

Mass ownership is a cross-domain invariant: geology owns rock mass, hydrology owns water mass, atmosphere owns gas mass, and celestial dynamics owns the source-body ephemerides. A gravity aggregation layer reads mass summaries; it does not duplicate inventories.

## 6. Planetary mass, radius and bulk density

For a spherical body, mean density is ρ = 3M/(4πR³). Surface gravitational acceleration at radius R is g = GM/R². Escape speed from that radius is v_esc = sqrt(2GM/R), ignoring rotation, atmosphere and other bodies.

These equations reveal why gravity is not determined by radius alone. Two planets of equal radius can have different gravity because their bulk density differs; two planets of equal mass can have different surface gravity because their radii differ.

JPL's planetary physical-parameters table provides mass, radius, density, rotation, equatorial gravity and escape velocity for planets and dwarf planets. NASA's planetary fact sheet gives a convenient comparative table, including the Moon and Pluto. [1][2]

Use authoritative, versioned body parameters. Do not hard-code Earth values into generic planetary code.

## 7. Radial gravity inside and outside a body

Outside a spherical body, acceleration follows GM/r². Inside a spherically symmetric body, only the enclosed mass contributes to the net radial field; outer spherical shells exert zero net force in the ideal theorem.

For a uniform-density sphere, enclosed mass scales as r³, so interior gravity increases linearly with radius from the center. Real planets are not uniform: density generally varies with pressure, temperature, composition and phase. A layered planet therefore has a piecewise radial gravity profile.

At the exact center of a symmetric body, the gravitational acceleration is zero by symmetry, although the potential is finite. A numerical implementation must avoid division by zero and define stable behavior near the center.

## 8. Planetary interior density structure

Planetary interiors may contain:
- metallic cores with liquid/solid regions;
- silicate mantles;
- high-pressure mineral phases;
- crustal layers;
- volatile-rich layers;
- global or regional magma oceans;
- water/ice shells in ocean worlds;
- differentiated or partially differentiated bodies.

Density profiles are constrained by mass, radius, moment of inertia, rotation, seismic data, gravity harmonics, magnetic observations and thermal evolution. Different interior models can fit similar bulk data, so inferred structure has uncertainty.

Seedrift's planetary interior model should provide radial density and cumulative mass profiles at a coarse level. The gravity service can derive radial acceleration from enclosed mass without simulating each atom or cell.

## 9. Hydrostatic equilibrium and planetary figure

A sufficiently fluid body over long times tends toward hydrostatic equilibrium, where pressure gradients balance effective body forces. Rotation produces an equatorial bulge and polar flattening. The resulting equilibrium figure depends on mass, rotation rate, internal density distribution and material response.

Small, cold, rigid bodies can retain irregular shapes. Large differentiated planets tend to be closer to equipotential figures, but topography and dynamic departures remain.

A spherical terrain world can still use a spherical gravity baseline, but a rapidly rotating oblate planet needs a consistent ellipsoidal shape and orientation model if high-fidelity local gravity is required.

## 10. Rotation and effective gravity

In a frame rotating with angular velocity vector Ω, apparent acceleration includes centrifugal and Coriolis terms. For a point fixed in the rotating frame, centrifugal acceleration is -Ω × (Ω × r) when written as an outward pseudo-acceleration. Effective gravity combines gravitation with the centrifugal contribution under the chosen sign convention.

The centrifugal contribution is zero on the rotation axis and greatest at the equator for a rigidly rotating body. It reduces effective weight near the equator. The body also becomes oblate, increasing the equatorial distance from the center and further affecting surface gravity.

NOAA geodesy materials and ICGEM distinguish gravitational attraction from the rotating-frame gravity field that includes centrifugal potential. [3][4]

Coriolis acceleration acts on moving bodies in rotating frames and is velocity-dependent. It is not a static reduction in gravity. It matters for large-scale atmospheric and oceanic motion, projectile trajectories over long distances and rotating machinery, but is often negligible for short local creature movement.

## 11. Reference ellipsoid, geopotential and geoid-like surfaces

A reference ellipsoid is a smooth mathematical approximation of planetary shape. A geoid on Earth is an equipotential surface of Earth's gravity field conventionally associated with mean sea level. Other planets may have analogous reference equipotentials even without global oceans.

The gravity vector is normal to an equipotential surface. A terrain surface is not necessarily an equipotential and its local normal need not align with effective gravity.

For Seedrift, keep separate:
- geometric ellipsoid/shape reference;
- terrain elevation relative to a declared datum;
- gravitational potential;
- local gravity direction;
- equipotential height or geoid-like reference surface.

This prevents a common bug where "up" is always assumed to be the radial vector from the planet center. On an irregular rotating body, the physically relevant local vertical is aligned with effective gravity or a selected navigation reference, not necessarily radial.

## 12. Latitude, altitude and topographic effects

Surface gravity varies with latitude due to rotation and oblateness. It also decreases with altitude approximately according to inverse-square behavior in the monopole model.

Nearby mountains, basins, dense intrusions, voids, ice sheets, oceans and sediment bodies perturb the local field. The effect depends on their mass, density contrast, shape and distance.

Topography has two distinct effects:
1. changing the observation point's distance and direction relative to the global mass;
2. representing actual excess/deficit mass relative to a reference body.

Do not simply add a height-based gravity correction and a topographic attraction term if both represent the same mass/geometry change. Define a reference model and residuals carefully.

## 13. Gravity anomalies and Bouguer/free-air concepts

A gravity anomaly is a difference between observed gravity and a declared reference prediction after specified reductions. Common geodetic concepts include:
- free-air anomaly: height correction without fully removing topographic mass;
- Bouguer anomaly: includes a simplified correction for intervening topographic mass;
- isostatic anomaly: also accounts for an assumed compensation model;
- gravity disturbance: difference between actual and normal gravity at a common point;
- geoid undulation: separation between equipotential surface and reference ellipsoid.

The exact formula and sign convention depend on definition. These quantities are not interchangeable. ICGEM offers calculations of gravity, anomalies, disturbances, geoid height and related functionals from spherical harmonic models. [4][5]

For game simulation, anomalies should be converted into a physically meaningful acceleration residual or potential correction before use. A colorful gravity-anomaly texture is not itself a force field.

## 14. Spherical harmonic gravity models

A planetary gravity potential outside a body can be represented as a spherical harmonic expansion in latitude, longitude and radius. Coefficients describe zonal, tesseral and sectoral structure. Degree controls spatial scale; higher degrees represent shorter-wavelength structure and decay more rapidly with altitude.

JPL's planetary gravity resources describe gravity fields as spherical harmonic models and provide data for planets, moons and small bodies. NASA planetary geodesy references provide the mathematical formulation and body-fixed coordinate dependence. [6][7]

Advantages:
- compact global representation;
- smooth differentiable potential;
- efficient evaluation at many locations;
- consistent field and gradient derivation;
- natural fit for orbital and geodetic models.

Limitations:
- high degree/order can be expensive;
- coefficients require correct normalization, reference radius, frame and GM;
- global truncation can ring or blur localized features;
- high-degree models may be poorly constrained in some regions;
- interior points require separate treatment or special continuation.

Use potential derivatives to obtain acceleration and gravity gradients rather than separately interpolating unrelated acceleration components that may not form a conservative field.

## 15. Degree, order and spatial resolution

Spherical harmonic degree is related to angular wavelength. Increasing degree resolves smaller spatial features but requires more coefficients and greater numerical care. The influence of high-degree terms falls rapidly with altitude, so detailed near-surface fields do not necessarily affect distant orbital motion.

A practical multiresolution strategy:
- low-degree global harmonics for all positions;
- regional residual grids for important areas;
- local mass primitives for nearby dynamic objects;
- detailed gravity-gradient calculations only for specialized tasks.

The NASA GRAIL lunar field achieved exceptionally high resolution. Published lunar models reach degrees/orders of 1200 and beyond in particular solutions; the GRAIL mission revealed dense mass concentrations (mascons) associated with impact structures. [8][9][10]

This is an example of why the Moon's gravity cannot be represented accurately by one smooth sphere at low altitude.

## 16. Local mass anomalies and mascons

A mass concentration (mascon) is a region of anomalous mass distribution that creates a measurable gravity signature. Lunar mascons are associated with large impact basins and the Moon's interior response to impacts.

Other planetary anomalies can arise from:
- dense ore/mineral bodies;
- magma intrusions;
- crustal thickness variations;
- mantle density anomalies;
- buried impact structures;
- volcanic edifices and calderas;
- sedimentary basins;
- ice and water redistribution;
- voids, caves and low-density deposits.

For gameplay, local anomalies can be modeled as analytic residual potentials (e.g., softened spherical or ellipsoidal masses) or precomputed fields. Avoid hard discontinuities at region boundaries.

## 17. Time-variable gravity

Gravity changes when mass redistributes. On Earth, hydrology, atmosphere, ocean, ice and solid Earth contribute to time-variable gravity. GRACE/GRACE-FO and related missions infer mass changes from satellite tracking and gravity-field variations.

NASA/JPL data products describe monthly spherical harmonic estimates of static and time-variable gravity from GRACE observations. [11]

Seedrift can support optional time-varying low-degree coefficients or regional mass residuals. However, the baseline game should not recompute global gravity from every raindrop or creature. Domain systems can aggregate mass changes by region and update a bounded gravity residual on a slower cadence.

Mass conservation is essential: transferring water from soil to river and then ocean changes regional gravity distribution, but total water mass must not appear twice.

## 18. Gravity gradients and tidal tensors

Gravity gradient describes how acceleration changes with position. The tidal tensor is related to the spatial derivative of the gravitational acceleration field. It describes differential acceleration across an extended object.

For a point mass, tidal effects scale approximately with GM/r³, one power of distance faster than acceleration's r⁻² scaling. This is why nearby massive bodies can create strong tidal deformation even when their absolute pull is not dominant over the primary body's gravity.

Tidal gradients can stretch along one direction and compress in perpendicular directions. They influence satellite attitude, deformation, orbital dynamics and disruption of weakly bound bodies.

NASA's spaceflight mechanics material explains gravity gradients and tidal forces as differences in gravitational attraction across an extended object. [12]

## 19. Tidal forcing and planetary deformation

Tides are generated by differential gravity from external bodies, especially moons and stars. The solid planet responds elastically/anelastically; oceans respond dynamically; ice shells and interiors can dissipate energy.

The tide-raising potential depends on the mass and position of external bodies and the location on the deformed body. The actual displacement and heating depend on rheology, internal structure, frequency, ocean/ice geometry and dissipation parameters.

A gravity service should provide tidal potential or gradient inputs. Geophysics owns solid deformation and tidal dissipation; ocean systems own dynamic tides; cryosphere systems own ice-shell response.

## 20. Roche limits and tidal disruption

The Roche limit is a characteristic distance inside which tidal forces can overcome self-gravity and material cohesion for a satellite or ring-like aggregate. Its value depends on densities, rigidity, internal strength, spin and orbit assumptions.

A fluid Roche limit is not the same as a rigid body's disruption threshold. Real bodies can survive inside simplified limits due to material strength, rubble-pile structure, cohesion or non-synchronous rotation.

For Seedrift, use Roche-limit estimates as a classification or hazard envelope, not a universal binary switch. Tidal disruption should depend on internal cohesion, porosity, spin, structural strength and encounter history.

## 21. Escape velocity and gravitational binding

Escape velocity is the ideal speed needed to reach infinite separation with zero residual speed in a static isolated potential, ignoring drag, propulsion and other bodies. For a spherical point-mass model, v_esc = sqrt(2GM/r).

For non-spherical or rotating bodies, local escape energy depends on the full potential and the chosen frame. In a multi-body system, restricted three-body dynamics and Lagrange points can make escape pathways more complex than a single-body speed threshold.

Atmospheric escape is not equivalent to every molecule moving at escape speed. Thermal, hydrodynamic, photochemical, ion pickup and nonthermal processes all matter.

## 22. Atmospheric retention and exosphere

A planet's gravity helps retain gases, but atmospheric lifetime also depends on:
- molecular mass and upper-atmosphere temperature;
- stellar EUV/XUV input;
- magnetic field and plasma interaction;
- atmospheric composition and photochemistry;
- replenishment by volcanism and impacts;
- nonthermal escape mechanisms;
- surface sinks and chemical sequestration.

NASA's discussion of rocky planets around red dwarfs highlights the interaction between gravity, stellar radiation, atmospheric heating and escape. [13]

Seedrift's atmospheric escape model should use exobase conditions and species-specific escape mechanisms. Do not infer atmosphere retention from surface gravity alone.

## 23. Orbital motion and gravitational dynamics

For two-body motion, gravity supplies centripetal acceleration and determines orbital energy and angular momentum. Multi-body systems require perturbations from other bodies. Orbital trajectories are coupled to ephemerides, rotation, mass parameters and reference frames.

A gravity architecture should expose consistent acceleration and potential for:
- planetary surface motion;
- moons and satellites;
- spacecraft/vehicles;
- ballistic trajectories;
- orbital perturbations;
- tidal interactions.

Do not have one solver use a point-mass planet while another uses a different mass/radius/GM configuration. Shared body parameters and frame conventions are required.

## 24. General relativity: when it matters

General relativity describes gravity as spacetime curvature. Newtonian gravity is an extremely useful approximation for most planetary surface gameplay, ecological processes and ordinary planetary simulation.

Relativistic corrections matter for precision timing, high-accuracy spacecraft navigation, strong gravitational fields, compact objects and some long-term orbital calculations. Post-Newtonian approximations can correct Newtonian trajectories where needed without implementing a full numerical relativity solver.

For Seedrift's present planet-scale gameplay, general relativity should remain a high-fidelity extension. The timekeeping/ephemeris layer should retain frame and time-scale metadata so later relativistic corrections are not structurally blocked.

## 25. Equivalence principle and free fall

In a sufficiently small freely falling laboratory, uniform gravitational acceleration can be locally transformed away; tidal gradients remain measurable. This is the conceptual distinction between uniform gravity and gravity gradients.

For gameplay, this means an orbiting astronaut and nearby objects are all in free fall, producing apparent weightlessness despite strong planetary gravity. Microgravity is not the absence of gravity; it is a low-residual-acceleration environment.

## 26. Microgravity and low-gravity environments

Microgravity environments can occur in orbit, free fall, small-body operations or dynamically balanced locations. Low gravity occurs on small moons, asteroids and low-mass planets.

Consequences include:
- altered gait, jumping and traction;
- longer ballistic flight time;
- different fall and impact dynamics;
- dust lofting and reduced settling;
- changed granular angle-of-repose behavior;
- fluid capillarity becoming relatively important;
- altered biological loading and growth;
- changed atmospheric scale height and escape.

A low-gravity body does not automatically have no atmosphere or no liquid water. Retention depends on thermal and escape processes, replenishment and timescale.

## 27. Creature biomechanics under variable gravity

Gravity affects support force, muscle demand, gait, jumping, falling, balance and skeletal loading. The same body plan can have different feasible locomotion strategies under different gravitational acceleration.

Creature systems should consume local gravity vector and magnitude. Species traits may encode:
- preferred gravity range;
- limb strength and support geometry;
- center-of-mass height;
- gait transitions;
- jump impulse and muscle power;
- attachment/climbing strategies;
- buoyancy and swimming;
- developmental plasticity and evolutionary adaptation.

Do not simply multiply all movement speed by a gravity scalar. Acceleration, muscle force, power, traction, contact stability and body mass interact differently.

A useful first approximation: gravitational load scales with mass × local g; jump height from a given takeoff speed scales inversely with g; fall time from a fixed height scales approximately with 1/sqrt(g). These are mechanics baselines, not complete biological models.

## 28. Plant growth and gravity sensing

Plants sense gravity through gravitropism and mechanosensory pathways. Roots and shoots exhibit different growth responses; gravity interacts with light, moisture, touch, mechanical impedance and developmental state.

Seedrift vegetation can use gravity direction to orient root/shoot growth and use magnitude as one influence on support and architecture. Do not assume a simple proportional rule for all species. Plant morphology also depends on tissue stiffness, hydraulic state, wind, size and evolutionary traits.

Microgravity experiments show that plant growth and development can proceed but gravity-dependent orientation and transport responses are altered. A model should distinguish growth from orientation.

## 29. Fluids and hydrostatic pressure

In a static fluid, pressure gradients balance body acceleration: ∇p = ρg under a conventional vector sign convention. Hydrostatic pressure therefore depends on fluid density, gravity magnitude and depth, but in a variable gravity field the pressure distribution need not be a simple linear function of vertical depth.

Gravity drives buoyancy, stratification, sediment settling, convection and free-surface shape. In microgravity, capillary and surface-tension forces become comparatively important.

Hydrology, ocean and atmosphere should query gravity for local vertical and pressure calculations. They should not each maintain independent copies of the planetary gravity field.

## 30. Ocean circulation and tides

Gravity restores displaced free surfaces and creates pressure gradients. Rotating-frame Coriolis acceleration influences large-scale ocean currents. Tidal forcing from moon/star gravity produces periodic deformation, while basin geometry and friction determine local tides.

A planet with different rotation, gravity, ocean depth and basin geometry can have radically different tidal and circulation regimes. The same astronomical forcing does not produce identical local sea-level response.

Seedrift's ocean model should consume:
- local effective gravity vector;
- gravitational potential gradients;
- planetary rotation vector;
- tide-raising potential from external bodies;
- bathymetry and coast geometry.

## 31. Atmosphere and atmospheric scale height

For an isothermal atmosphere with ideal gas behavior and approximately constant gravity, scale height H = kT/(mg), where k is Boltzmann's constant, T temperature and m molecular mass. In a more general atmosphere, integrate hydrostatic balance with altitude-varying temperature, composition and gravity.

Lower gravity tends to increase scale height for otherwise identical conditions. But atmospheric structure also depends on heating, chemistry, circulation, escape and condensation.

Atmospheric sampling should use local gravitational acceleration and planetary radius when converting altitude to pressure. A fixed Earth scale height is inappropriate for arbitrary worlds.

## 32. Geological processes and gravitational loading

Gravity influences:
- lithostatic pressure and overburden;
- slope stability and landslide driving stress;
- sediment transport and settling;
- lava and pyroclastic flow motion;
- glacier flow and basal traction;
- compaction and subsidence;
- isostatic compensation;
- crustal loading/unloading.

A slope's stability depends on geometry, friction, cohesion, pore pressure, material strength and gravity direction. A universal slope-angle threshold is insufficient.

When gravity changes across a world, geological material properties remain domain-owned; gravity changes the forces acting on them.

## 33. Cryosphere and ice dynamics

Ice deformation and basal sliding depend on stress, temperature, pressure, water, bed roughness and gravity-driven driving stress. Lower gravity reduces gravitational driving stress for a given geometry, but thermal conditions and ice rheology may dominate.

Ice-sheet loading depresses lithosphere; unloading produces isostatic rebound. Ice mass redistribution also changes gravity and sea level. These are coupled but distinct processes.

The cryosphere model should provide mass and geometry summaries; geophysics computes loading response; gravity service may optionally update regional field residuals at coarse cadence.

## 34. Sediment, granular materials and landslides

Gravity drives particle settling, granular flow, slope failure and sediment transport. The normal component of gravity sets contact loading; tangential component drives downslope motion. In nonuniform gravity, both vary spatially.

Granular flow depends on particle size distribution, cohesion, friction, packing, fluid saturation and impact history. A simple gravity multiplier cannot capture all changes in granular behavior.

The existing sediment-ledger architecture should remain conserved: gravity changes transport rates and trajectories, not material ownership or mass accounting.

## 35. Gravity and planetary habitability

Gravity affects atmospheric retention, surface pressure potential, topographic relief, fluid behavior, organism size/support, ocean depth and escape. But habitability is not determined by gravity alone.

A useful planetary context vector includes:
- mass, radius and density;
- surface effective gravity distribution;
- escape velocity and exobase escape conditions;
- rotation and obliquity;
- atmospheric composition/temperature;
- stellar spectrum/activity;
- magnetic environment;
- volatile inventory and geological replenishment.

NASA's planetary fact sheets show large variation in surface gravity and escape velocity across Solar System bodies; NASA's atmospheric-retention discussion stresses the role of stellar radiation and composition alongside gravity. [2][13]

## 36. Numerical methods for gravity

Candidate methods:
- **Analytic monopole:** fastest global baseline.
- **Low-degree spherical harmonics:** efficient smooth planetary field.
- **High-degree spherical harmonics:** precision global field at higher computational cost.
- **Regional residual grids:** localized anomalies with bounded interpolation.
- **Point-mass/softened primitives:** nearby dynamic bodies or simplified local anomalies.
- **Tree methods:** hierarchical approximation for many interacting masses.
- **Fast multipole methods:** scalable long-range N-body interactions.
- **Particle-mesh/PM and hybrid P3M:** grid-based long-range plus local short-range interactions.
- **Direct summation:** simple and accurate for small body counts, O(N²).
- **N-body symplectic integration:** long-term orbital dynamics with suitable Hamiltonian structure.

The best method depends on number of sources, required spatial accuracy, temporal evolution, determinism and whether the problem is a static planetary field or dynamic self-gravitating system.

Seedrift likely does not need self-gravitating particle simulation for ordinary ecology. A fixed planetary field plus a small set of dynamic celestial bodies is a better first architecture.

## 37. Numerical stability and singularity handling

Point-mass fields diverge at zero distance. Dynamic bodies need collision/merge handling, finite-radius contact or a physically motivated softening model. Softening alters the force law near the source and must not be used casually where precise orbital dynamics matter.

Other risks:
- catastrophic cancellation when subtracting large nearby potentials;
- loss of precision in large world coordinates;
- discontinuities at regional field boundaries;
- inconsistent interpolation of potential and acceleration;
- frame mismatch between body-fixed coefficients and inertial positions;
- stale anomaly data after mass transfers;
- nondeterministic floating-point summation order.

Use double precision for authoritative celestial calculations where practical, stable local coordinates for physics, deterministic source ordering and continuous blending of residual fields.

## 38. Deterministic and scalable Seedrift architecture

Recommended hierarchy:
1. **Global body model:** GM, reference radius, rotation, shape, radial density profile.
2. **Global gravity field:** monopole plus selected low-degree harmonics.
3. **Regional residual layer:** local gravity anomalies and mass redistribution summaries.
4. **Dynamic source layer:** moons, asteroids, vehicles or other bodies where required.
5. **Domain consumers:** physics, atmosphere, hydrology, ocean, geology, cryosphere, ecology and navigation.

Evaluation should be deterministic for a given state, model version and instant. Cache only derived samples with explicit invalidation keys. Update time-variable residuals at bounded cadence rather than per render frame.

For streamed terrain, gravity must be independent of visual chunk residency. Unloading a region cannot remove its mass contribution from the authoritative field.

## 39. Proposed Seedrift service boundaries

### PlanetaryGravityService
Provides gravitational acceleration, potential and optional gradient at a world position and instant. Composes body baseline, global harmonics and regional residuals. Does not own source mass inventories or move entities.

### PlanetaryMassModel
Provides body GM, mass, radial density profile, shape and mass distribution metadata. Owned by planetary interior/geology.

### RotatingFrameService
Provides rotation vector, frame transforms, centrifugal and Coriolis terms for a declared frame. Uses planetary orientation/timekeeping services.

### GravityAnomalyRegistry
Registers bounded regional residual models with provenance, validity interval, frame, units and mass-accounting basis. Prevents double-counting against global coefficients.

### TidalForcingService
Computes tide-raising potential, gravity gradients and source-body geometry. Domain owners calculate deformation, ocean tides and heating.

### GravitySamplingCache
Caches field samples keyed by body, position region, altitude, time/model version and requested precision. Cache is disposable and never authoritative.

## 40. Proposed data contracts

**GravityBodyDefinition:** body ID, GM, mass estimate, reference radius, shape model, rotation model ID, radial density profile ID, frame and version.

**GravityFieldModel:** body ID, model type, reference radius, GM, coefficient normalization, maximum degree/order, frame, epoch, valid altitude range, uncertainty and provenance.

**GravitySample:** position/frame, instant, gravitational acceleration, effective acceleration (optional), potential, gradient tensor (optional), model composition, uncertainty and validity.

**GravityResidualRegion:** stable region ID, residual potential/acceleration representation, bounds, reference background model, mass-accounting basis, time validity, blend boundary and source owner.

**MassSummary:** source owner, region, total mass, center of mass, optional multipole moments, timestamp and version.

**TidalForcingSample:** source body, target body, instant, tide-raising potential, gradient/tensor, reference frame and model version.

**GravityQueryPolicy:** requested accuracy tier, allowed model components, maximum latency, determinism mode and fallback policy.

## 41. Fidelity tiers

- **Tier 0 — Constant local gravity:** one vector/magnitude for the whole playable region.
- **Tier 1 — Spherical planetary gravity:** inverse-square radial field and altitude dependence.
- **Tier 2 — Rotating oblate planet:** rotation-aware effective gravity and ellipsoidal surface reference.
- **Tier 3 — Global harmonic field:** low-degree spherical harmonics and smooth anomaly variation.
- **Tier 4 — Regional geophysical gravity:** local residual grids, geology/ice/water mass summaries and gradients.
- **Tier 5 — Coupled celestial dynamics:** multiple source bodies, tides, time-variable fields and orbital perturbations.
- **Tier 6 — Advanced precision:** high-degree fields, covariance/uncertainty, relativistic corrections and high-fidelity N-body dynamics.

The first major improvement is Tier 1–2. Tier 3 adds spatial realism. Higher tiers should be justified by actual gameplay or scientific needs.

## 42. Cross-domain integration and conservation

**Geodesy/navigation:** use gravity potential and field to define local vertical, inertial navigation corrections and orbital state propagation.

**Timekeeping/ephemerides:** query source-body positions and rotation at a common instant and declared frame.

**Atmosphere:** use gravity in hydrostatic balance, scale height and escape models.

**Hydrology/ocean:** use effective gravity for pressure, buoyancy, free surfaces, tides and circulation.

**Cryosphere:** use gravitational driving stress, basal pressure and isostatic loading.

**Geomorphology:** use gravity direction/magnitude for slope failure, sediment transport and erosion.

**Biology:** use gravity for support, locomotion, plant orientation and buoyancy.

**Planetary interior:** supply radial density/mass profiles and receive tidal/rotational loading.

All mass transfers must remain paired and conserved. Gravity is a derived consequence of authoritative mass, not a parallel mass ledger.

## 43. Calibration and future evaluation plan

When implementation is explicitly authorized, compare:
- monopole acceleration against GM/r² analytic values;
- interior radial field against enclosed-mass integrals;
- spherical harmonic potential/acceleration against reference model samples;
- potential gradients against finite-difference checks;
- rotating-frame effective gravity at equator and poles;
- local anomaly blending continuity and mass accounting;
- field and gradient convergence with harmonic degree;
- altitude attenuation of high-degree terms;
- gravity queries across streamed region boundaries;
- orbital energy/angular momentum behavior for selected integrators;
- tide-generating potential against analytic two-body cases;
- atmospheric scale height under varied g;
- hydrostatic pressure and fluid free-surface behavior;
- creature and granular response under low/high gravity.

This is a proposed evaluation plan, not a statement that tests or audits were run.

## 44. Failure modes and anti-patterns

1. Treating surface gravity as a universal scalar.
2. Confusing gravitation with rotating-frame effective gravity.
3. Applying centrifugal acceleration twice.
4. Treating Coriolis acceleration as a static gravity reduction.
5. Mixing potential sign conventions.
6. Using a gravity anomaly without defining its reference field.
7. Double-counting mass already included in global harmonics.
8. Assuming gravity direction is always radial.
9. Using terrain normals as the gravity vector.
10. Using a high-degree field outside its valid altitude/model domain.
11. Interpolating acceleration independently from potential and breaking conservative consistency.
12. Rebuilding global gravity from every local object each frame.
13. Losing gravity contributions when terrain chunks unload.
14. Assuming escape velocity alone predicts atmospheric lifetime.
15. Treating Roche limits as universal hard disruption boundaries.
16. Using gravity scalar multipliers as complete creature biomechanics.
17. Allowing different domains to invent inconsistent planetary GM or rotation parameters.
18. Updating time-variable fields without mass provenance and conservation.
19. Using single precision for long-range celestial calculations without error analysis.
20. Claiming relativistic precision while using Newtonian models.

## 45. Existing Seedrift foundations versus proposed mechanisms

Known project context includes a seeded planetary sampler, spherical/planetary terrain, deterministic regional simulation, atmosphere/hydrology, geology-related research and a planetary spatial reference study. These are conceptual and technical foundations for gravity-aware systems.

This does not establish that Seedrift currently has a shared gravity-field service, planetary GM registry, rotating-frame effective gravity, spherical harmonic coefficients, local anomaly model, gravity gradients, tidal tensor, time-variable gravity, gravity-aware atmospheric escape or variable-gravity creature biomechanics.

Those remain proposals. The existing movement, terrain, physics and coordinate paths should be inspected before any implementation. No runtime behavior beyond the supplied project context is asserted.

## 46. Implementation sequencing recommendation

1. Inventory existing gravity constants and movement/physics assumptions.
2. Define body mass, GM, radius, rotation and coordinate-frame contracts.
3. Establish a single gravity query API with explicit frame and sign convention.
4. Add analytic spherical gravity with altitude dependence.
5. Add rotating-frame effective gravity where needed.
6. Connect local vertical to player/creature grounding without assuming radial up.
7. Add atmospheric hydrostatic/scale-height use.
8. Add gravity-aware hydrology, ocean and cryosphere calculations.
9. Add low-degree harmonics and local anomaly residuals.
10. Add tidal forcing from ephemerides.
11. Add time-variable mass residuals only with paired mass accounting.
12. Extend to high-degree fields or N-body gravity only when requirements justify the cost.

Do not start with a universal all-particle gravity solver. It would be expensive and difficult to reconcile with streaming, determinism and domain-owned mass.

## 47. Further research topics exposed

- Planetary interior equations of state and high-pressure mineral physics.
- Isostasy, lithospheric flexure and glacial rebound.
- Tidal dissipation, Love numbers and ocean/ice-world heating.
- Roche limits, rings, rubble piles and binary asteroid evolution.
- Self-gravitating granular aggregates and asteroid cohesion.
- General relativity, relativistic time transfer and precision navigation.
- Magnetic-field generation and magnetosphere coupling.
- Atmospheric escape, exospheres and stellar-wind interaction.
- Gravity-aware fluid dynamics and rotating planetary atmospheres.
- Gravity sensing in plants and animal mechanobiology.
- Gravity gradients and spacecraft attitude dynamics.
- Planetary mass redistribution from hydrology, ice and ocean changes.
- Gravity mapping from orbital tracking and geophysical inversion.
- Multi-rate N-body integration and deterministic parallel summation.

## 48. Conclusion

A robust planetary simulation should model gravity as a versioned, frame-aware field derived from mass distribution, shape and rotation. A hierarchy from monopole to harmonics to regional residuals provides a scalable path from ordinary gameplay to geophysical fidelity.

The gravity service should expose potential, acceleration and gradients while domain systems retain ownership of matter and physical response. This connects Seedrift's planetary interior, geodesy, timekeeping, atmosphere, ocean, hydrology, cryosphere, geomorphology and biological mechanics without creating competing physics authorities.

## References

1. NASA/JPL Solar System Dynamics, Planetary Physical Parameters: https://ssd.jpl.nasa.gov/planets/phys_par.html
2. NASA NSSDC, Planetary Fact Sheet (Metric): https://nssdc.gsfc.nasa.gov/planetary/factsheet/
3. NOAA, Geodesy for the Layman, gravity and centrifugal effects: https://geodesy.noaa.gov/PUBS_LIB/Geodesy4Layman/geo4lay.pdf
4. International Centre for Global Earth Models (ICGEM), gravity field concepts and services: https://icgem.gfz.de/faq
5. IAG/GGOS, ICGEM gravity-field models and calculation services: https://geodesy.science/ggos/services/icgem/
6. NASA/JPL, Planetary Geodesy: Gravitational Potentials and Fields: https://descanso.jpl.nasa.gov/monograph/series14/06_App_3A.pdf
7. NASA/JPL Solar System Dynamics, Gravity Fields: https://ssd.jpl.nasa.gov/tools/gravity.html
8. NASA Goddard, Lunar Gravity Field GRGM1200A: https://pgda.gsfc.nasa.gov/products/50
9. NASA Science, GRAIL mission: https://science.nasa.gov/mission/grail/
10. Goossens et al. (2020), High-Resolution Gravity Field Models from GRAIL Data and Implications for Models of the Density Structure of the Moon's Crust: https://doi.org/10.1029/2019JE006086
11. NASA/JPL, GRACE Field Geopotential Coefficients CSR Release 6.0: https://catalog.data.gov/dataset/grace-field-geopotential-coefficients-csr-release-6-0
12. NASA Science, Gravity & Mechanics — Gravity Gradients and Tidal Forces: https://science.nasa.gov/learn/basics-of-space-flight/chapter3-3/
13. NASA Science, Can Rocky Worlds Orbiting Red Dwarf Stars Maintain Atmospheres?: https://science.nasa.gov/mission/webb/science-overview/science-explainers/can-rocky-worlds-orbiting-red-dwarf-stars-maintain-atmospheres/
14. NASA Planetary Data System, Gravity Model Description: https://pds-geosciences.wustl.edu/dataserv/gravity_model_desc.htm
15. NASA/JPL, GRAIL Moon LGRS Derived Gravity Science Data Products V1.0: https://catalog.data.gov/dataset/grail-moon-lgrs-derived-gravity-science-data-products-v1-0-50713
16. NOAA, The Downs and Ups of Gravity Surveys: https://prod-01-alb-www-noaa.woc.noaa.gov/heritage/resource-collections/downs-and-ups-of-gravity-surveys
17. ICGEM, Gravity Field Model FAQ: https://icgem.gfz.de/faq
18. Wieczorek and related planetary gravity field modelling literature, Lunar mascons and spherical harmonic gravity inversion: https://doi.org/10.1029/2019JB017691

**Research-only status:** no runtime code changes, tests, parser checks, audits, gameplay validation or implementation claims are included.
