# Seedrift Planetary Interior, Mantle Convection and Volcanic-System Physics Research — 2026-12-01

**Scope:** planetary internal heat transport, mantle convection, lithosphere rheology, isostasy, magma generation and transport, volcanic reservoirs, eruption columns, pyroclastic density currents, and coupling between interior evolution and planetary magnetic fields.

**Status:** research only. Seedrift's existing tectonic sampler is a seeded spatial boundary model. This document does not claim that the project simulates mantle convection, evolving plate tectonics, magma plumbing, or geodynamo dynamics.

## 1. Why the planetary interior is a separate simulation layer

Surface geology is the long-term expression of internal energy transport and material deformation. A static tectonic boundary field can produce plausible spatial patterns, but it cannot represent how a planet cools, how lithosphere thickens, how mantle plumes evolve, how magma accumulates, or how volcanic systems change over geological time.

A coherent hierarchy separates:
- interior thermal evolution over geological timescales;
- mantle and lithosphere deformation over long regional timescales;
- magma transport and reservoir pressurization over event timescales;
- eruption columns and pyroclastic currents over seconds to hours;
- surface cooling, erosion, sedimentation, and ecological recovery over days to centuries.

The hierarchy should transfer conserved quantities between timescales rather than advance every process at the same rate.

## 2. Planetary heat budget and internal energy transport

A rocky planet's internal heat budget includes primordial accretion and differentiation heat, radiogenic heating, latent heat associated with crystallization, and secular cooling. The interior loses heat through the mantle and lithosphere; the mantle's ability to transport heat strongly influences tectonic style and core evolution.

A lumped global model can begin with mantle mean temperature, core temperature and core-mantle boundary heat flux, lithosphere thickness, radiogenic heat production, surface heat loss, and latent heat/melt fraction.

The first-law energy budget should close:

    dE_internal/dt = H_radiogenic + H_latent + H_tidal - Q_surface - Q_core_boundary

The exact signs and partitioning depend on the chosen control volumes. Core heat flow is an internal transfer in a whole-planet budget, but it is a boundary flux for the core or mantle subsystem. Avoid counting it as both a planetary source and sink.

## 3. Mantle convection

### 3.1 Governing ideas

Mantle convection is buoyancy-driven flow in a highly viscous, temperature-dependent solid that deforms over geological timescales. Hotter or compositionally lighter material tends to rise; cooler or denser material tends to sink. Mantle flow transports heat and can drive surface deformation, rifting, uplift, and volcanism.

The full problem involves conservation of mass, momentum, and energy, a constitutive rheology, and buoyancy. A common geodynamic approximation is the Boussinesq or anelastic framework, depending on compressibility and density variation. For a game-scale model, a reduced thermal convection proxy is more appropriate than a full mantle Stokes solver.

### 3.2 Rayleigh number and convection regime

The Rayleigh number compares buoyancy-driven transport with viscous and thermal diffusion effects. A representative form is:

    Ra = (rho * g * alpha * DeltaT * L^3) / (kappa * eta)

where rho is density, g gravity, alpha thermal expansivity, DeltaT temperature contrast, L length scale, kappa thermal diffusivity, and eta dynamic viscosity.

The cubic length dependence makes planetary-scale convection fundamentally different from small laboratory systems. Temperature-dependent viscosity, internal heating, composition, and lithosphere strength alter the regime. A single fixed critical Rayleigh number should not be used as a universal tectonic switch.

### 3.3 Practical reduced model

A bounded regional interior model could evolve mantle thermal anomaly, plume/upwelling and downwelling strength, lithosphere thickness and strength, regional heat flux, melt-generation potential, and long-term surface uplift/subsidence tendency.

Neighbor exchange should be conservative for heat and transported composition. A low-resolution spherical grid is preferable to reusing the surface region grid if the interior and surface have different spatial scales.

## 4. Lithosphere rheology and tectonic style

The lithosphere is not a rigid plate with one constant strength. Its response depends on temperature, pressure, strain rate, grain size, water content, mineralogy, and accumulated damage.

Important deformation mechanisms include elastic response over short times and low strain; brittle frictional failure in colder, shallow crust; ductile creep at elevated temperature and pressure; viscoelastic relaxation over intermediate timescales; and damage, healing, and localization along faults.

A simple Maxwell viscoelastic material combines elastic shear response and viscous flow. Its characteristic relaxation time is:

    tau_M = eta / G

where eta is viscosity and G is shear modulus. Short observation times relative to tau_M appear more elastic; longer times permit viscous relaxation.

For Seedrift, a material profile can store elastic modulus, viscosity class, friction/cohesion, temperature sensitivity, damage, and healing rate. Do not represent all geological deformation as instantaneous rigid-body movement.

## 5. Isostasy, flexure, and surface response

Isostasy describes gravitational compensation of lateral density and thickness variations in a planetary lithosphere. A simplified Airy model balances columns of crust and mantle; a flexural model allows a strong lithosphere to distribute loads over a finite wavelength.

A load from volcanic construction, sediment deposition, ice, or impact ejecta can produce subsidence. Unloading through erosion, melting ice, or caldera evacuation can produce uplift. These responses can be delayed by viscous relaxation.

A reduced surface coupling should compute regional load change from deposited/removed mass, estimate local compensation and flexural spreading, update elevation at a slow geodynamic cadence, and feed changed elevation to hydrology, drainage, terrain sampling, and slope stability.

Do not independently modify the visual mesh. The authoritative planetary sampler or a versioned geological deformation layer must own the changed elevation signal.

## 6. Magma generation and melt extraction

Magma generation depends on pressure, temperature, composition, volatile content, and solidus/liquidus relations. Common mechanisms include decompression melting in upwelling mantle, flux melting where volatiles lower the solidus, and heat-transfer melting where hot intrusions heat surrounding crust.

A reduced melt model should distinguish melt fraction generated, melt retained in source rock, melt extracted into connected pathways, melt crystallized during ascent or storage, and volatile exsolution as pressure falls.

Melt fraction is not the same as eruptible magma volume. Extraction efficiency, permeability, crystallinity, and storage geometry determine how much melt can migrate.

## 7. Magma transport and reservoir mechanics

### 7.1 Dikes and conduits

Magma can move through fractures and conduits. Buoyancy, magma overpressure, viscous resistance, wall-rock stress, fracture toughness, and cooling/crystallization affect propagation. Dikes can arrest, branch, deflect, or reach the surface.

The fracture and THMC research already documented for Seedrift provides relevant contracts: stress, pore pressure, fracture aperture, permeability, heat transport, and reactive mineral changes. Magma requires additional high-temperature melt rheology and volatile exsolution state.

### 7.2 Reservoir pressure and eruption transitions

A magma reservoir is not a simple tank with one pressure number. It has geometry, compressibility, wall-rock compliance, magma compressibility, crystal fraction, volatile content, and connection to feeder pathways. Gas exsolution can increase buoyancy and drive expansion; crystallization can increase viscosity; recharge can change pressure and composition.

A compact reservoir state might include magma mass and volume, temperature and crystal fraction, dissolved and exsolved volatile fractions, pressure and reservoir compliance, conduit conductance, and wall-rock damage/permeability.

An eruption trigger should arise from the state and thresholds of the system, not from a random timer alone. The reduced model should remain probabilistic where geology cannot uniquely determine eruption timing.

## 8. Eruption columns and atmospheric coupling

An eruption column is a buoyant, turbulent mixture of hot gas, ash, and entrained atmosphere. Its rise depends on source mass flux, temperature, particle loading, entrainment, atmospheric stratification, and wind. A column can rise while buoyant, spread laterally near neutral buoyancy, or collapse when particle loading and cooling overwhelm buoyancy.

Seedrift's atmosphere model could receive bounded source terms for volcanic gas species already represented by the atmospheric composition model; ash/aerosol mass in a separate particulate field; water vapor and heat; and source momentum/plume-rise tendency.

Ash must not be silently treated as a gas concentration. It has settling velocity, particle-size distribution, aggregation, wet scavenging, and deposition behavior. A first implementation should use a few particle-size bins and bounded regional transport rather than pretending the existing gas profiles resolve ash.

## 9. Pyroclastic density currents

Pyroclastic density currents are hot gas-particle mixtures that move under gravity. Their dynamics span dilute turbulent suspensions and dense granular-fluid flows. Particle-gas drag dominates momentum exchange in dilute regimes; particle collisions, friction, and gas pore pressure become important at high concentration. Entrainment of ambient air and substrate changes mass, temperature, and momentum as the current moves.

They are related to, but not identical with, the granular-fluid catastrophes already researched:
- the mixture is hot and often compressible;
- gas expansion and thermal buoyancy matter;
- particle concentration can vary strongly with height;
- the current can transition between dense basal flow and dilute overriding cloud.

A gameplay-scale depth-averaged model can track mixture depth, bulk density, depth-averaged velocity, temperature/enthalpy, and particle concentration. It should include terrain slope, basal friction, entrainment, deposition, and heat loss. A more detailed two-phase model can be reserved for local offline reference cases.

## 10. Volcanic deposits and long-term landscape change

Eruption deposits change more than surface color. They alter elevation and slope; grain size and porosity; permeability and infiltration; thermal state; soil chemistry and nutrient availability; vegetation/fungal colonization; and erosion resistance and sediment supply.

Ash deposition should be represented as a mass transfer with thickness and grain-size class. Subsequent rain can remobilize deposits into lahars or sediment-laden runoff. The existing granular-fluid and hydrology research gives a foundation, but volcanic sediment should retain provenance and thermal/chemical properties.

## 11. Caldera collapse and volcanic deformation

Large magma withdrawal can reduce support beneath a volcanic edifice. If roof strength is exceeded, faults can bound a collapsing block or ring-fault system. The collapse changes topography, creates new fractures, and may alter magma and hydrothermal pathways.

A reduced model should track reservoir volume/pressure change; estimate roof support and damage; trigger a bounded collapse event when a calibrated failure condition is reached; update surface displacement and fracture state; and transfer displaced material and released energy into debris, seismic, and atmosphere ledgers.

Avoid a cinematic sinkhole animation as the authoritative event. Surface deformation should be the consequence of a mass/volume and mechanical state change.

## 12. Planetary core convection and geodynamo coupling

A planetary magnetic dynamo is sustained by motion of electrically conductive fluid, usually in a liquid metallic core. Convection can be driven by secular cooling, latent heat from inner-core growth, and compositional buoyancy. Rotation organizes the flow, while mantle heat extraction controls the thermal boundary condition at the top of the core.

A dynamo model requires magnetic induction coupled to conducting fluid motion. The full magnetohydrodynamic problem is far beyond the ordinary regional atmosphere runtime. A Seedrift world-generation or geological-timescale proxy could instead evolve core heat flux, convective power or buoyancy flux, rotation rate, magnetic dipole strength and orientation, polarity state and reversal history, and magnetosphere coupling parameters.

The magnetic field should not be inferred from tectonic plate boundaries alone. It is an interior energy-transport consequence. Its slow evolution can then influence the existing space-weather/upper-atmosphere model as an external boundary condition.

## 13. Multiscale scheduling and data contracts

Recommended clocks:
- planetary thermal evolution: geological epochs or coarse world-generation steps;
- mantle/lithosphere response: long regional intervals;
- magma reservoir and intrusion: minutes to years in simulated event time;
- eruption column and pyroclastic current: seconds to minutes;
- ash settling and landscape recovery: hours to centuries.

These clocks must not all be simulated continuously at frame rate. Use deterministic event advancement, bounded catch-up, and persisted epochs. A dormant geological region can store integrated fluxes and state transitions rather than every intermediate step.

Suggested contracts:
- PlanetInteriorState: core/mantle thermal state, heat budget, dynamo proxy;
- LithosphereRegionState: thickness, rheology, stress, damage, uplift/subsidence;
- MagmaSystemState: source, reservoir, conduit, melt and volatile budgets;
- EruptionEvent: source mass, enthalpy, momentum, particle distribution, gas emissions;
- DepositLayer: mass, thickness, grain-size class, temperature, porosity, provenance.

Transfers should be explicit: interior heat to crust; melt mass from source to reservoir; gas/ash from eruption to atmosphere; deposit mass from plume/current to terrain; load and deformation back to the elevation field.

## 14. Conservation and numerical safeguards

- Track internal energy, radiogenic heat, latent heat, surface heat loss, and inter-layer heat flux.
- Track magma mass, erupted mass, retained mass, and crystallized mass.
- Track ash mass through plume, airborne transport, deposition, and remobilization.
- Track pyroclastic mixture mass and momentum including entrainment and deposition.
- Keep temperature, density, pressure, melt fraction, and mass nonnegative and within authored bounds.
- Do not use a single global timestep for geodynamics and eruption flow.
- Use slope-aware finite-volume transport for ash/debris and preserve mass across region boundaries.
- Use uncertainty ranges for reservoir failure and eruption onset; avoid false precision.
- Ensure a saved event cannot reapply the same magma/ash/heat transfer after restore.

## 15. Suggested Seedrift research scenarios

1. Compare a stagnant-lid planet and an actively mobile-lid planet with identical initial heat budgets.
2. Simulate a mantle plume beneath oceanic versus continental lithosphere and compare melt extraction and uplift.
3. Compare dry and volatile-rich magma reservoirs under the same recharge history.
4. Simulate an eruption column under stable versus unstable atmospheric stratification and different wind profiles.
5. Compare dilute and dense pyroclastic currents over a steep volcanic flank and a broad low-gradient plain.
6. Deposit ash on wet versus dry terrain, then compare runoff, infiltration, erosion, and ecological recovery.
7. Compare a planet with strong core cooling to one with weak core cooling and examine dynamo persistence as a long-term proxy.
8. Withdraw magma from a reservoir and compare elastic subsidence with delayed viscoelastic/caldera response.

For each scenario, define the control volume, initial conditions, material model, timestep, expected conservation residual, and uncertainty before implementation.

## 16. Recommended implementation order

1. Add a world-generation-only interior thermal budget, without changing the live terrain.
2. Add a slow geodynamic state that outputs bounded heat-flux, uplift, and melt-potential fields.
3. Define lithosphere rheology and isostatic/flexural response as a separate, versioned elevation modifier.
4. Add magma source/reservoir state and explicit mass/volatile budgets.
5. Connect volcanic gas emissions to the atmosphere and ash to a distinct particulate transport field.
6. Add a local depth-averaged pyroclastic density-current model using existing granular-fluid concepts, but with thermal and gas-particle coupling.
7. Add core dynamo proxy and space-weather coupling only after core thermal state and magnetic boundary conditions are defined.

Do not begin with a global mantle CFD solver or fully resolved multiphase eruption simulation. The reduced models must first be calibrated against physical reference cases.

## 17. Limitations

- Mantle viscosity and rheology are uncertain and vary strongly with temperature, pressure, composition, water, and deformation mechanism.
- Planetary tectonic style may evolve over geological time; Earth is not a universal template for all rocky planets.
- Magma reservoirs are geometrically and rheologically complex; simple chamber models cannot predict eruption timing reliably.
- Eruption columns and pyroclastic currents are turbulent multiphase flows with difficult field constraints.
- A depth-averaged current model cannot resolve vertical segregation and complex turbulence.
- Geodynamo generation is a magnetohydrodynamic problem; a scalar strength proxy is not a simulated magnetic field.
- This research does not authorize runtime changes or claim any of these systems are already implemented.

## 18. References

- Mulyukova & Bercovici (2020), *Mantle Convection in Terrestrial Planets*, Oxford Research Encyclopedia of Planetary Science. https://doi.org/10.1093/acrefore/9780190647926.013.109
- Tikoo & Evans (2022), *Dynamos in the Inner Solar System*, Annual Review of Earth and Planetary Sciences. https://doi.org/10.1146/annurev-earth-032320-102418
- Landeau et al. (2022), *Sustaining Earth's magnetic dynamo*, Nature Reviews Earth & Environment. https://doi.org/10.1038/s43017-022-00264-1
- *Rheology of the Earth's mantle: A historical review* (2010), Gondwana Research. https://doi.org/10.1016/j.gr.2010.03.004
- Dufek (2016), *The Fluid Mechanics of Pyroclastic Density Currents*, Annual Review of Fluid Mechanics. https://doi.org/10.1146/annurev-fluid-122414-034252
- Lube et al. (2020), *Multiphase flow behaviour and hazard prediction of pyroclastic density currents*, Nature Reviews Earth & Environment. https://doi.org/10.1038/s43017-020-0064-8
- U.S. National Park Service, *Pyroclastic Flows and Ignimbrites, and Pyroclastic Surges*. https://www.nps.gov/articles/000/pyroclastic-flows-and-ignimbrites-and-pyroclastic-surges.htm

---
**Research conclusion:** The next planetary-physics layer should connect interior heat transport to evolving lithosphere, magma systems, eruption multiphase flows, surface deposits, and core magnetic evolution. Keep the geodynamic clock separate from active gameplay and preserve explicit heat, mass, and momentum transfers at every boundary.