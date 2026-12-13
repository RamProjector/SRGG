# Seedrift Research: Planetary Geodynamics, Tectonic Regimes, Dynamo Evolution, and Surface–Interior Cycling

**Research date:** 2026-12-13  
**Status:** Research and architecture proposal. No mantle-convection, tectonics, core-dynamo, climate, hydrology, or weathering runtime solver is claimed.

## Executive summary

A differentiated planet is not a static collection of a core, mantle, crust, atmosphere, and ocean. It is a coupled heat engine. Primordial and radiogenic heat, core formation, tidal dissipation, impacts, and stellar boundary conditions drive interior transport. The resulting mantle and core evolution can change lithospheric strength, tectonic style, magmatism, magnetic-field generation, volatile cycling, surface water, climate, and geochemical environments.

The central causal chain is:

1. Internal heat and material rheology determine convection and heat loss.
2. Mantle convection, lithospheric strength, crustal buoyancy, volatiles, surface temperature, and magmatic intrusion/extrusion influence tectonic regime.
3. Tectonic and magmatic activity transport heat and material between mantle, crust, surface, and atmosphere.
4. Core cooling and compositional evolution determine whether liquid-core convection can sustain a dynamo.
5. Volcanic outgassing, atmospheric escape, condensation, weathering, water-rock reaction, erosion, sedimentation, and crustal recycling evolve surface reservoirs.
6. Orbital forcing, stellar radiation, impacts, and tides interact with these endogenous processes to produce changing climate and environments.

Earth-like plate tectonics, a long-lived magnetic field, an ocean, and a carbonate–silicate cycle are not universal starting conditions or habitability checkboxes. Stagnant-lid planets can still experience volcanism, liquid water, ancient magnetic fields, and potentially habitable environments. Planetary histories must be generated from physical properties and initial conditions.

## 1. Planetary interiors as heat engines

The 2026 review “Rocky Planets as Heat Engines” integrates mantle convection, tectonic regimes, magmatism, crust formation, volatile cycling, and magnetic evolution. It emphasizes that the same broad formation processes can lead to very different planetary pathways because of variations in heat sources, internal structure, rheology, composition, and surface boundary conditions.

Major energy sources:
- Primordial heat retained from accretion and giant impacts.
- Gravitational and thermal energy released during core formation and differentiation.
- Radiogenic heat from long-lived isotopes, with short-lived radionuclides important early.
- Tidal dissipation from orbital and rotational forcing.
- Later impacts and other external forcing.
- Latent heat and chemical buoyancy associated with melting, crystallization, and phase changes.

Major sinks and transports:
- Conductive heat flow through lithosphere and thermal boundary layers.
- Convective transport in mantle and core.
- Magmatic transport through intrusions and eruptions.
- Surface heat loss through atmosphere and radiation.
- Energy carried by volatile and material transport.

A planetary energy equation must define the system boundary and avoid double counting:

\[
\frac{dE_{\mathrm{planet}}}{dt}
=Q_{\mathrm{radiogenic}}+Q_{\mathrm{tidal}}+Q_{\mathrm{impact}}
+Q_{\mathrm{external}}-L_{\mathrm{surface}}.
\]

Internal redistribution terms (core–mantle exchange, crystallization, melt migration) cancel in a whole-planet energy ledger but must appear in subsystem ledgers. Accretional and differentiation energy must not be counted twice.

## 2. Mantle convection and rheology

A common first-order measure of convective vigor is the Rayleigh number:

\[
Ra=\frac{\rho g\alpha\Delta T h^3}{\kappa\eta},
\]

where density is \(\rho\), gravity \(g\), thermal expansivity \(\alpha\), temperature contrast \(\Delta T\), layer thickness \(h\), thermal diffusivity \(\kappa\), and viscosity \(\eta\).

The 2026 heat-engine review estimates Earth's mantle Rayleigh number at approximately \(4\times10^6\) to \(4\times10^7\), far above a representative onset threshold near 10^3. It argues that mantle convection is likely common in rocky planets; a thin mantle or exceptionally high viscosity can be exceptions.

A major numerical and physical challenge is that rock viscosity is strongly temperature- and pressure-dependent. A simplified Arrhenius form is:

\[
\eta(T,p)=\eta_0\exp\left(\frac{E+pV}{RT}\right).
\]

Real mantle rheology also depends on composition, grain size, stress, water content, melt fraction, deformation mechanism, and damage/healing. The review notes that mantle viscosity may vary by more than ten orders of magnitude within a planet. A single constant-viscosity fluid is therefore only a deliberately limited benchmark, not a final planetary model.

Important constitutive behavior:
- Diffusion creep and dislocation creep.
- Brittle/plastic yielding in lithosphere.
- Grain-size evolution and damage/healing.
- Water/volatile weakening.
- Partial melting and melt extraction.
- Phase transitions and density changes.
- Temperature- and pressure-dependent thermal properties.

Seedrift should expose rheology as material laws with declared calibration and uncertainty, not as one global “mantle viscosity” slider.

## 3. Tectonic regimes are outcomes, not planet classes

The 2025 Cawood et al. review and Lyu et al. 2025 thermochemical convection study support a spectrum of possible tectonic behaviors:

- **Mobile/plate-tectonic lid:** relatively rigid plates, focused deformation boundaries, and lithosphere recycling such as subduction.
- **Sluggish lid:** mobile and deforming lithosphere, but less rigid and with more distributed deformation.
- **Stagnant lid:** an outer shell with limited lateral mobility and weak global recycling; mantle convection can continue beneath it.
- **Episodic lid:** long-lived stagnant behavior interrupted by episodes of lithospheric mobility or resurfacing.
- **Plutonic-squishy lid:** intrusive magmatism weakens lithosphere, producing distributed deformation, drips, delamination, and movement of blocks or small plates.
- **Heat-pipe behavior:** high extrusive magmatism transports interior heat through volcanic pathways, potentially building an insulating volcanic lid over time.
- **Episodic-squishy behavior:** Lyu et al. (2025) identify a modeled regime alternating between plutonic-squishy and mobile-lid behavior.

These categories are model abstractions; a real planet may have spatially heterogeneous or transitional behavior. The 2025 study used two-dimensional hemispheric thermochemical convection with self-consistent magmatism. Its regime map is valuable, but it is not a universal phase diagram for all possible compositions and geometries.

Tectonic style depends on competition among:
- Convective stresses and lithospheric yield strength.
- Lithospheric buoyancy and crustal density.
- Temperature-dependent rheology.
- Water and other volatile content.
- Surface temperature and climate boundary conditions.
- Crustal thickness and composition.
- Magmatic intrusion/extrusion balance.
- Planet size, gravity, mantle depth, and heat production.

Do not choose a tectonic regime at planet creation. Determine it from evolving constitutive properties and force/energy balances, with uncertainty where models are unresolved.

## 4. Magmatism, crust formation, and planetary cooling

Magmatism is not merely a visual volcano effect. It transports mass, heat, chemical elements, and volatiles.

Melt can:
- Intrude into crust and lithosphere as plutons or dikes.
- Erupt onto the surface.
- Extract incompatible elements from mantle.
- Form primary, secondary, and evolved crustal materials.
- Alter lithospheric strength and density.
- Transfer volatiles from interior to atmosphere.
- Change mantle cooling rates.

The 2026 heat-engine review stresses the intrusion/extrusion ratio. On Earth, intrusion efficiency is commonly estimated around 80–90% in cited compilations, although it varies by setting and is uncertain through geological time. High intrusive magmatism can weaken and thin lithosphere and promote plutonic-squishy behavior; high extrusive heat-pipe activity can efficiently transport heat but may build a thick insulating volcanic lid over time.

A 2026 JGR: Planets study explicitly compares fully intrusive and fully extrusive magmatism in models of Mercury-, Mars-, Moon-, and Venus-like bodies. In its modeled cases, intrusive magmatism produces hotter/thinner lithospheres but colder deep mantles and core–mantle boundaries than extrusive cases. This illustrates that the *style* of magma transport can matter, not merely total melt production.

Crust formation should be derived from partial melting, melt segregation, crystallization, intrusion, eruption, recycling, and impacts. Crust should have spatially varying age, thickness, density, composition, and thermal state. Do not prescribe Earth-like continents or ocean basins.

## 5. Core cooling and magnetic dynamos

A planetary dynamo is generated by fluid motion in an electrically conducting region, typically a liquid metallic core. It is not produced simply because a planet has an iron core or rotates.

Potential sources of buoyancy and flow:
- Secular cooling of the core.
- Latent heat released during inner-core crystallization.
- Compositional buoyancy as light elements partition into the liquid during solidification.
- Possible exsolution or chemical transfer processes.
- Mechanical stirring and tides/impacts in some special regimes.

Core convection is coupled to mantle evolution because the mantle controls heat extraction across the core–mantle boundary. If the outward heat flow is insufficient relative to the core's adiabatic conductive requirement, thermal convection may be suppressed and a stably stratified layer can develop. A chemical dynamo may still be possible under different conditions.

Dynamo modeling needs:
- Core composition and phase diagram.
- Liquid/solid fraction and inner-core growth.
- Thermal and compositional buoyancy.
- Electrical and thermal conductivity.
- Rotation rate and geometry.
- Magnetic induction and diffusion.
- Core–mantle boundary heat flux.
- Possible stable stratification and double-diffusive convection.

A dynamo solver is a specialized magnetohydrodynamics problem; it should not be replaced by a boolean “magnetic field enabled” switch. For early engine development, a parameterized dynamo-history model can estimate whether conditions support a field and its uncertainty, while full 3D dynamo MHD remains a high-fidelity subsystem.

Comparative evidence is important: Mercury has a weak present field; Venus lacks a detected present intrinsic global field; Mars and the Moon preserve evidence for ancient dynamos. The 2025 review “Puzzles in Planetary Dynamos” and the 2026 heat-engine review emphasize that field histories constrain core and mantle evolution, but the physical details remain uncertain.

A magnetic field is not a universal prerequisite for liquid water or life. Mars demonstrates that liquid water and potentially habitable environments can exist without a present-day global dynamo. Atmospheric retention and escape depend on many processes beyond intrinsic magnetism.

## 6. Interior–atmosphere volatile cycling

The atmosphere is coupled to geology. Sources and sinks include:
- Volcanic and intrusive degassing.
- Impact delivery and impact erosion.
- Dissolution into magma and surface fluids.
- Mineral hydration and carbonation.
- Weathering and sediment formation.
- Crustal burial, metamorphism, and subduction where present.
- Photochemistry and atmospheric escape.
- Condensation, precipitation, and surface reservoirs.

Jakosky and Byrne (2025) compare Venus, Earth, and Mars and emphasize that stellar atmospheric stripping alone cannot predict volatile evolution. Geological and geophysical processes can both remove/sequester atmospheric gas and replenish it. Relative timescales of stellar activity, escape, outgassing, and crustal cycling matter.

Atmospheric evolution must therefore be coupled to:
- Interior volatile inventory.
- Melt production and eruption/intrusion.
- Surface temperature and pressure.
- Solubility and chemical speciation.
- Stellar EUV/XUV and wind history.
- Atmospheric photochemistry and escape.
- Condensation and surface reservoirs.
- Water-rock and gas-rock reactions.

Do not infer surface climate from stellar flux alone or infer magnetic protection as a single atmosphere-retention factor.

## 7. Hydrology, oceans, and water-rock interaction

Surface liquid water, if present, becomes an active geochemical transport system. Its chemistry depends on temperature, pressure, pH, redox state, salinity, dissolved gases, rock composition, and circulation.

Important processes:
- Rainfall/condensation and evaporation.
- Runoff, infiltration, groundwater and hydrothermal circulation.
- Dissolution and precipitation.
- Silicate weathering and carbonate formation.
- Oxidation/reduction and mineral alteration.
- Erosion, sediment transport, and deposition.
- Ocean–atmosphere gas exchange.
- Hydrothermal vent circulation and water–rock reactions.
- Freezing, brines, ice cover, and phase transitions.

The 2025 Nature Geoscience article “Earth’s silicate weathering continuum” argues for connected weathering processes from mountains through terrestrial transport to marine sedimentary environments. Dissolution–precipitation transfers major, minor, and trace elements and influences ocean acid–base chemistry and atmospheric CO2. Weathering fluxes depend on material provenance, erosion history, and local environmental conditions. This supports spatially connected geochemical transport, rather than a single global weathering coefficient.

The 2026 review “The chemistry of habitable oceans in the Solar system” emphasizes that water-rock interactions govern ocean chemistry and depend on temperature, pressure, pH, redox, and rock composition. Oceans on Earth, Mars, Europa, Enceladus, Titan, and Ceres cannot be assumed chemically equivalent.

Water is a solvent and transport medium, not a life switch. An ocean can be chemically energy-poor, isolated, too acidic/alkaline, or lacking essential feedstocks. A non-ocean environment can still have reactive water in pores, films, brines, or transient hydrothermal systems.

## 8. Climate and long-term feedbacks

Climate emerges from the interaction of:
- Stellar spectral irradiance and variability.
- Orbital eccentricity, obliquity, rotation, and tidal state.
- Atmospheric mass and composition.
- Greenhouse absorption, scattering, clouds, and aerosols.
- Surface albedo, heat capacity, topography, and oceans.
- Volcanic outgassing and atmospheric escape.
- Weathering, carbonate precipitation, and crustal burial.
- Ice-albedo, water-vapor, cloud, and other feedbacks.

The carbonate–silicate cycle is a major long-term Earth climate feedback, but should not be assumed to operate identically on all planets. It requires appropriate silicate weathering, carbon reservoirs, water transport, carbonate formation/burial, and geological return pathways. A stagnant-lid planet may have limited recycling and a different carbon cycle; it may still have other climate stabilizing or destabilizing feedbacks.

The 2025 Venus–Earth–Mars volatile review stresses that planetary atmospheric histories are shaped by both stellar and geological processes. The 2025 terrestrial-planet review also shows how Mars could have supported liquid water for substantial periods despite not having Earth-like plate tectonics.

## 9. Spatially coupled geochemical environments

For Seedrift's long-term abiogenesis ambition, planetary geodynamics should produce a changing distribution of chemical environments, not a single global habitability score.

Potential environment nodes:
- Ocean basins and shallow water.
- Hydrothermal vents and circulation systems.
- Volcanic fields and lava–water interfaces.
- Weathering profiles and mineral surfaces.
- Sedimentary basins and pore waters.
- Ice/brine interfaces.
- Atmospheric aerosols and deposition.
- Impact-generated hydrothermal systems.
- Subsurface fracture networks.

Edges connect them through water flow, groundwater, rivers, ocean currents, gas exchange, aerosols, sediment transport, tectonic burial, and episodic events. Each environment has its own temperature, pressure, pH, redox, mineralogy, salinity, energy gradients, and chemical inventory.

This provides the planetary boundary conditions for the previously researched prebiotic reactor network. Geodynamics should create and destroy environments through physical processes; it must not declare any environment alive or automatically prebiotic.

## 10. Proposed Seedrift architecture

### 10.1 Coupled state layers

1. **Interior thermal state:** radial or spatial temperature, pressure, enthalpy, heat sources, heat flux, phase fractions.
2. **Rheology/material state:** viscosity, elasticity/plasticity, yield strength, grain size, water content, composition, melt fraction.
3. **Mantle flow:** velocity, density, pressure, temperature, composition, convection and boundary layers.
4. **Lithosphere/crust:** thickness, stress, deformation, age, composition, density, heat flow, faults, crustal production/recycling.
5. **Magmatism:** melt generation, segregation, transport, intrusion/extrusion, crystallization, volatile release.
6. **Core/dynamo:** core temperature, composition, solid fraction, convection, magnetic field and uncertainty.
7. **Surface reservoirs:** atmosphere, hydrosphere, cryosphere, minerals, soils, sediments, groundwater.
8. **Climate:** radiation balance, atmospheric state, clouds/aerosols, circulation, surface temperature, hydrological cycle.
9. **Geochemical transport:** dissolved/solid species, reaction/transport fluxes, weathering, precipitation, burial, degassing.
10. **Provenance:** origin and age of material, reservoir transfers, tectonic/magmatic events, model fidelity, uncertainty.

### 10.2 Candidate multiscale architecture

- Low fidelity: coupled global energy budgets, parameterized mantle convection, tectonic regime probabilities/transition models, volatile reservoirs, climate boxes.
- Medium fidelity: 2D/3D thermal convection, evolving lithosphere, melt extraction, crust production, atmosphere–surface exchange.
- High fidelity: localized geodynamic domains, reactive transport, hydrothermal circulation, ocean/atmosphere circulation, core evolution.
- Very high fidelity: coupled 3D mantle convection, non-linear rheology, magmatic transport, reactive multiphase systems, dynamo MHD, and climate models in selected regions/times.

Do not attempt to run full mantle, core, atmosphere, ocean, and chemistry simulations at their smallest physical scales simultaneously. Use conservative exchange interfaces, declared closures, adaptive fidelity, and uncertainty propagation.

### 10.3 Numerical method candidates

- Finite volume / finite element for conservative heat and species transport.
- Finite element / finite difference / spectral methods for mantle flow, selected by geometry and rheology.
- Incompressible or anelastic formulations for low-Mach mantle convection where assumptions are valid; compressible formulations for regimes where density variation matters.
- Nonlinear viscosity and viscoplastic constitutive solvers for lithosphere.
- Multiphase/porous flow for melt and hydrothermal transport.
- Reactive transport and stiff chemical ODE solvers for water-rock chemistry.
- Radiative transfer and atmospheric dynamics models for climate.
- MHD induction and dynamo solvers for liquid conducting cores.

The solver stack should share units, state contracts, conservation accounting, and time coordination, but not force all physical domains into one universal solver.

## 11. Conservation contracts and causal history

Across interior, crust, atmosphere, ocean, and sediment boundaries:
- Conserve mass and chemical elements, accounting for explicitly modeled escape and external delivery.
- Conserve energy across conduction, convection, radiation, latent heat, chemical reactions, and material transport.
- Track water among mantle, atmosphere, ocean, ice, minerals, and escaped reservoirs.
- Track carbon among mantle, atmosphere, ocean, carbonate, organic/abiotic sediment, and space.
- Track sulfur, nitrogen, phosphorus, iron, and other species where relevant.
- Track magnetic flux and enforce divergence constraints in MHD.
- Track angular momentum and tidal energy exchange.
- Preserve material age and provenance through melting, crystallization, weathering, burial, and recycling.

The simulation must distinguish real reservoir exchange from numerical diffusion or mass leakage. A geochemical cycle is a network of measurable fluxes, not a descriptive label.

## 12. Verification, validation, and uncertainty

Suggested verification:
- Conduction through a spherical shell.
- Rayleigh–Bénard convection benchmark and critical onset.
- Temperature-dependent viscosity and manufactured-solution tests.
- Boundary-layer heat-flux scaling and Nusselt–Rayleigh relations.
- Thermal evolution with analytic/simple parameterized limits.
- Viscoplastic lithosphere yielding and deformation tests.
- Magma production/extraction mass and energy balance.
- Core thermal/compositional convection and magnetic induction benchmarks.
- Dynamo onset/decay against reference simulations.
- Reactive transport advection–diffusion and dissolution/precipitation benchmarks.
- Water and carbon reservoir conservation.
- Climate radiative-equilibrium and simple energy-balance tests.
- Coupled reservoir response to outgassing, weathering, and escape.
- Mesh/timestep convergence and uncertainty ensembles.

Validation data:
- Planetary gravity, shape, moment of inertia, libration, and seismic constraints where available.
- Heat flow and surface tectonic/geological records.
- Crustal age/composition and volcanic history.
- Paleomagnetism and remanent crustal magnetization.
- Meteorite/isotope constraints.
- Atmospheric composition, isotopes, and escape measurements.
- Ocean/ice/rock chemistry and spacecraft observations.
- Comparative planetary and exoplanet population constraints.

Uncertainty sources include mineral physics, deep rheology, early crust preservation, tectonic regime transitions, volatile inventory, core conductivity, magmatic intrusion/extrusion, atmospheric escape, and incomplete observations of early Earth/Venus/Mars. Model disagreement must be represented rather than hidden behind a deterministic outcome.

## 13. Implementation sequence

1. Define planetary thermal state and total/subsystem energy ledgers.
2. Add 1D radial conductive/convective thermal evolution benchmarks.
3. Add temperature/pressure-dependent material properties and rheology.
4. Add parameterized mantle convection with calibrated Nusselt–Rayleigh relations.
5. Add tectonic/lithosphere regime models with transition and uncertainty.
6. Add melt generation, extraction, and intrusion/extrusion reservoirs.
7. Add crustal growth, resurfacing, and recycling.
8. Add core cooling and parameterized dynamo viability/history.
9. Add atmosphere–interior volatile exchange and escape.
10. Add hydrology, ocean/ice, weathering, and reactive transport.
11. Add coupled climate and carbon-cycle feedbacks.
12. Add spatially connected hydrothermal and geochemical environments.
13. Validate against Solar System records and compare alternative planetary histories.

## 14. Scientific safeguards

- Do not prescribe Earth-like plate tectonics.
- Do not equate stagnant lid with geologic inactivity.
- Do not assign a magnetic field merely because a planet has a metallic core.
- Do not equate magnetic field presence with habitability or atmospheric retention.
- Do not use a universal mantle viscosity.
- Do not ignore crustal buoyancy, water weakening, or surface temperature.
- Do not treat all magmatism as surface eruption; intrusive/extrusive partition matters.
- Do not assume tectonic regimes are permanent or spatially uniform.
- Do not assign Earth-like continents, oceans, or a carbonate–silicate cycle to every planet.
- Do not model atmospheric evolution from stellar stripping alone.
- Do not treat water as evidence of life.
- Do not use a global habitability score to substitute for local chemical environments.
- Do not claim runtime implementation until solvers, tests, and validation exist.

## 15. Conclusions

Long-term planetary evolution is a coupled heat, material, and chemical transport problem. Mantle convection and rheology influence tectonic regime; magmatism transports heat and builds crust; core cooling may sustain a dynamo; geological processes exchange volatiles with the atmosphere; hydrology and weathering redistribute chemical elements; and climate feeds back on surface and interior boundary conditions.

The most important design principle for Seedrift is to let planetary systems evolve from their own history and physical state. A planet should not be born with Earth-like tectonics, a magnetic field, oceans, continents, or stable climate. Those features may emerge, change, or never occur.

This creates the next causal bridge toward origin-of-life research: a physically generated mosaic of evolving aqueous, mineral, atmospheric, and hydrothermal environments with tracked energy and chemical fluxes. Such environments make prebiotic chemistry possible to investigate, but do not guarantee abiogenesis.

## Selected references

1. Lourenço et al. (2026), “Rocky Planets as Heat Engines,” Space Science Reviews 222, 64. https://doi.org/10.1007/s11214-026-01317-3
2. Cawood et al. (2025), “Evolution of Terrestrial Planetary Bodies and Implications for Habitability,” Reviews of Geophysics 63(4), e2025RG000902. https://doi.org/10.1029/2025RG000902
3. Lyu et al. (2025), “Dissecting the puzzle of tectonic lid regimes in terrestrial planets,” Nature Communications 16, 10037. https://doi.org/10.1038/s41467-025-65943-1
4. Michaut, Davaille & Labrosse (2026), “Formation and Evolution of Planetary Stagnant Lids and Crusts,” Annual Review of Fluid Mechanics 58. https://doi.org/10.1146/annurev-fluid-112723-055048
5. Soderlund et al. (2025), “Puzzles in Planetary Dynamos: Implications for Planetary Interiors,” Annual Review of Earth and Planetary Sciences 53, 305–337. https://doi.org/10.1146/annurev-earth-111523-081635
6. Jakosky & Byrne (2025), “Using Venus, Earth, and Mars to Understand Exoplanet Volatile and Climate Evolution,” Journal of Geophysical Research: Planets. https://doi.org/10.1029/2024JE008882
7. “The Role of Magmatic Styles in Planetary Thermal Evolution Models” (2026), Journal of Geophysical Research: Planets. https://doi.org/10.1029/2025JE009635
8. “Earth’s silicate weathering continuum” (2025), Nature Geoscience. https://doi.org/10.1038/s41561-025-01743-y
9. “The chemistry of habitable oceans in the Solar system” (2026), Nature Communications. https://doi.org/10.1038/s41467-026-74955-4
10. “Coupled fates of Earth’s mantle and core: Early sluggish-lid tectonics and a long-lived geodynamo” (2024), Nature. https://pmc.ncbi.nlm.nih.gov/articles/PMC11296345/
11. “The punctuated evolution of the Venusian atmosphere from a transition in mantle convective style and volcanic outgassing” (2025), Nature Communications. https://pmc.ncbi.nlm.nih.gov/articles/PMC11721565/
12. “Assessing the evidence for active volcanism on Venus: current limitations and prospects for future investigations” (2025), Geochemistry. https://doi.org/10.1016/j.chemer.2025.126316
13. “Unlocking planetesimal magnetic field histories: A refined, versatile model for thermal evolution and dynamo generation” (2025), Icarus 425, 116323. https://doi.org/10.1016/j.icarus.2024.116323
14. “Long-lived magnetic field in earth-like terrestrial planets” (2025), Physics of the Earth and Planetary Interiors 360, 107315. https://doi.org/10.1016/j.pepi.2025.107315
