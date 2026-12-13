# Seedrift Planetary Tectonics, Mantle Convection, Geodynamics and Long-Term Planetary Evolution Research

**Date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Status:** Research and proposed architecture only. No runtime implementation or validation is claimed.

## 1. Executive synthesis

Planetary tectonics is the surface expression of coupled interior heat transport, mantle rheology, lithospheric strength, volatile content, crustal differentiation, gravity and planetary history. Plate tectonics is one regime within a broader spectrum. Terrestrial bodies can exhibit mobile lids, sluggish lids, episodic lids, stagnant lids, plume-dominated activity, volcanic heat-pipe behavior and spatially mixed regimes.

A useful simulation must therefore represent planetary evolution as a changing thermo-chemo-mechanical system rather than a permanent Earth-like plate map. The same nominal planetary mass and composition can evolve differently because initial thermal state, water inventory, impact history, radiogenic heat distribution, lithosphere weakening and mantle structure create path dependence and hysteresis.

A 2025 review of terrestrial planetary evolution documents the divergence of Mercury, Venus, Earth and Mars despite shared accretion and early differentiation. A 2025 Nature Communications study distinguishes six tectonic lid regimes and finds possible transitions and episodic combinations. A 2024 coupled core–mantle study argues that early Earth may have spent much of the Precambrian in a sluggish-lid mode rather than modern-style plate tectonics. [1][2][3]

For Seedrift, the recommended architecture separates:
- planetary thermal evolution and interior structure;
- mantle convection and rheology;
- lithosphere/crust state and tectonic regime;
- plate/boundary kinematics where applicable;
- magmatism, volcanism and intrusive emplacement;
- surface geology, erosion and sediment redistribution;
- atmosphere–ocean volatile exchange and long-term climate;
- magnetic dynamo and gravity responses.

These domains exchange conserved mass, energy and material fluxes. They must not become competing authorities for rock, water, carbon, heat or magnetic field.

## 2. Scope and scientific vocabulary

This study covers:
- planetary accretion aftermath, magma oceans and differentiation;
- thermal budgets, radiogenic heating and secular cooling;
- mantle convection, boundary layers and rheology;
- tectonic regime classification and transitions;
- mobile-lid plate tectonics, subduction, spreading and transform faults;
- stagnant, sluggish, episodic, squishy and heat-pipe regimes;
- crust formation, differentiation, recycling and resurfacing;
- continental growth and oceanic lithosphere;
- rifting, plume tectonics, hotspots and large igneous provinces;
- core–mantle boundary heat flow and dynamo coupling;
- lithospheric flexure, isostasy and gravitational loading;
- volcanic and hydrothermal systems;
- geological carbon cycle and climate regulation;
- geodynamic effects on ocean basins, atmosphere and biosphere;
- numerical methods, reduced-order modeling and deterministic architecture.

**Geodynamics** concerns the forces and motions shaping planetary interiors and lithospheres. **Tectonic regime** describes the large-scale mechanical behavior of the outer shell. **Plate tectonics sensu stricto** involves a connected mosaic of relatively rigid plates with narrow boundaries and sustained subduction-driven recycling. Other mobile or deforming lids should not automatically be labeled plate tectonics.

## 3. Planetary formation and initial conditions

Tectonic evolution begins before a stable lithosphere exists. Accretion, impacts, metal–silicate segregation, volatile delivery and magma-ocean crystallization establish the initial thermal and compositional state.

Important initial conditions include:
- mass and radius;
- bulk silicate composition and iron fraction;
- water and volatile inventory;
- impact energy and timing;
- degree and duration of magma-ocean melting;
- core size and light-element composition;
- distribution of heat-producing elements;
- mantle stratification and chemical reservoirs;
- initial spin and tidal history;
- surface temperature and atmospheric blanketing.

Magma-ocean crystallization can produce compositional layering, cumulate overturn, residual melt enrichment and early crust formation. These initial heterogeneities may persist and influence later convection, melting and tectonics.

A world generator should preserve a planetary formation history seed and initial state, not independently randomize modern tectonics, crust, volcanism and atmosphere.

## 4. Planetary thermal budget

The interior thermal budget includes:
- primordial heat retained from accretion and differentiation;
- radiogenic heat from long-lived isotopes;
- latent heat from crystallization;
- gravitational energy from differentiation and sinking;
- tidal dissipation;
- core cooling and inner-core growth;
- heat lost through the surface.

A simplified global energy balance can be written as change in internal thermal energy = internal heating + basal/tidal contributions − surface heat loss − energy stored/released by phase and compositional changes. The exact bookkeeping depends on the chosen control volume.

Heat-producing elements (HPEs) such as uranium, thorium and potassium are not necessarily uniformly distributed. Differentiation can enrich crustal reservoirs and deplete mantle reservoirs. A recent interior-configuration study examines how stabilized layers and HPE distribution affect thermal evolution and geological activity. [4]

The model should track heat sources and sinks separately, with explicit units and ownership. Temperature is a state variable; heat is an energy transfer, not a synonym for temperature.

## 5. Secular cooling and planetary size

A planet loses heat through its surface while internal sources continue to operate. Larger bodies generally retain heat longer because their volume-to-surface-area ratio is larger, but tectonic regime, composition, water, radiogenic inventory and initial conditions can dominate simple size scaling.

Small bodies such as the Moon and Mercury cooled relatively rapidly and preserve ancient crustal records. Mars retained substantial early magmatism but has a less globally mobile present lithosphere. Venus and Earth, with larger silicate mantles, have maintained extensive geological activity, though their tectonic regimes differ.

Avoid a simplistic rule that larger planets always have plate tectonics. Size affects thermal evolution but does not alone determine lithospheric failure or sustained subduction.

## 6. Mantle convection fundamentals

Mantle convection is buoyancy-driven flow in a solid that deforms over geological timescales. Temperature and composition variations create density differences; gravity converts those differences into buoyancy forces. Heat moves through conduction and advection.

A common dimensionless measure is the Rayleigh number, comparing buoyant driving with viscous and thermal-diffusive resistance. High Rayleigh number generally favors vigorous convection, but planetary mantle behavior is strongly affected by temperature-dependent viscosity, phase transitions, composition, water, grain size and lithospheric yield strength.

The mantle is not a simple Newtonian liquid. It is a solid with viscoelastic, viscous and plastic deformation regimes depending on stress, temperature, pressure, composition, water and timescale.

## 7. Boundary layers and mantle heat transfer

Thermal boundary layers develop near the surface and core–mantle boundary. They can become unstable and form plumes, drips or downwellings. The surface lithosphere is a particularly strong thermal and mechanical boundary.

Convection efficiency depends on how easily cold lithosphere can sink or deform, how heat is supplied from below and how viscosity changes with temperature and pressure. A stagnant lid can insulate a hot mantle even while convection continues beneath it.

The distinction between mantle convection and plate tectonics is essential: a planet can convect internally without fragmenting its outer shell into globally mobile plates.

## 8. Mantle rheology

Rheology describes how material deforms under stress. Mantle viscosity depends on:
- temperature;
- pressure;
- water content;
- grain size;
- mineral phase;
- composition;
- stress and deformation mechanism.

Common creep mechanisms include diffusion creep and dislocation creep. Plastic yielding and brittle failure become important in the lithosphere. A single constant viscosity cannot capture planetary mantle evolution.

For Seedrift, use a reduced rheological law or regime parameters rather than pretending to resolve grain-scale deformation. Store the constitutive model and parameter version so a planet's behavior remains reproducible.

## 9. Water and volatile weakening

Water dissolved in mantle minerals can lower viscosity and influence melting. Hydration also affects lithospheric strength and subduction-zone processes. Surface water can alter friction, sedimentation, weathering and the formation of hydrated minerals.

Water is not a universal on/off switch for plate tectonics. Its effects depend on location, pressure, temperature, mineralogy and whether water is delivered to the relevant deforming layers.

A planetary water inventory must distinguish ocean, atmosphere, ice, crustal hydration, mantle water and volatile reservoirs. Transfers into subduction zones, arc magmatism and degassing must be conserved.

## 10. Tectonic regime spectrum

A useful classification includes:

- **Mobile lid / plate tectonics:** a global mosaic of moving plates, narrow boundaries and sustained subduction.
- **Sluggish lid:** broad, slow deformation with partial coupling between lithosphere and mantle.
- **Stagnant lid:** a strong global outer shell with mantle convection beneath it.
- **Episodic lid:** long stagnant intervals interrupted by rapid overturn or mobile episodes.
- **Plutonic-squishy lid:** deformation and magmatism weaken or mobilize parts of the lid without a fully connected plate mosaic.
- **Volcanic heat-pipe regime:** volcanic resurfacing and magma transport dominate heat loss, often on highly tidally heated bodies.
- **Mixed/regional regimes:** different areas exhibit distinct styles simultaneously.

The 2025 study by Lee and colleagues identifies six lid regimes in its model suite, including an episodic-squishy mode. The authors also emphasize the potential for transitions during cooling and dependence on initial conditions. [2][5]

These labels are scientific model categories, not a claim that every planet fits neatly into one immutable class.

## 11. Regime transitions and hysteresis

Tectonic regime depends on competition between driving stresses and lithospheric resistance. A planet may transition when thermal state, water, damage, grain size, crustal composition or mantle buoyancy changes.

Hysteresis means the regime can depend on history: the same present-day parameters may support different stable states depending on how the system arrived there. Impacts, early melting, crust formation and volatile loss can alter future tectonic possibilities.

Seedrift world evolution should use persistent regime state and transition criteria with memory. Do not recompute a regime label independently from current temperature each frame; preserve the path and triggering events.

## 12. Plate tectonics and plate kinematics

In a mobile-lid regime, plates behave approximately as rigid blocks separated by deforming boundaries. Their motion is driven by a combination of:
- slab pull from dense sinking lithosphere;
- ridge push from gravitational potential energy of elevated ridges;
- basal mantle tractions;
- trench suction and slab rollback;
- resistance from plate boundaries and viscous mantle.

Modern Earth plate motion is often dominated by slab-related driving forces, but relative contributions vary by plate and model.

A plate model needs stable IDs, geometry, angular velocity or finite-rotation history, age, thickness, thermal state, composition, oceanic/continental character and boundary relations.

## 13. Divergent boundaries and seafloor spreading

At divergent boundaries, plates separate and mantle upwelling undergoes decompression melting. New oceanic crust forms, while the lithosphere cools and thickens with age.

Mid-ocean ridges create new oceanic lithosphere, hydrothermal circulation and major chemical exchange between crust and ocean. Ridge geometry, spreading rate, magma supply, transform offsets and hydrothermal heat flux affect ocean chemistry and ecosystems.

Seedrift should represent ridge segments as tectonic features that create crust and exchange heat, rock, water and dissolved chemical species. Do not spawn crust as an untracked visual decal.

## 14. Convergent boundaries and subduction

At subduction zones, dense lithosphere descends into the mantle. Slab dehydration releases fluids, modifies mantle wedge melting and contributes to arc volcanism. Sediments and altered oceanic crust transport water, carbon and other elements into the interior.

Subduction zones host earthquakes, megathrust rupture, volcanic arcs, accretionary wedges, forearc basins and deep mantle recycling. Their geometry and dynamics depend on slab age, temperature, density, hydration, convergence rate and overriding plate properties.

Subduction is a critical long-term recycling pathway but should not be assumed in stagnant-lid planets. A tectonic model must explicitly represent whether sustained subduction exists.

## 15. Transform boundaries

Transform faults accommodate lateral relative plate motion. They transfer motion between ridge segments and other boundaries and can host major earthquakes.

Transform boundaries have limited net creation or destruction of lithosphere compared with divergent and convergent boundaries, but they strongly affect seismic hazard, fluid pathways and basin geometry.

## 16. Continental crust formation and growth

Continental crust differs from oceanic crust in composition, thickness, buoyancy, age distribution and recycling behavior. Its formation involves partial melting, differentiation, arc magmatism, intracrustal reworking, sediment recycling and mantle contributions.

Continental crust can grow episodically and may be reworked or destroyed. It is not a permanent immutable surface layer. A recent 2025 review summarizes crustal architecture estimates for terrestrial bodies and highlights substantial differences in crustal thickness and composition. [6]

Seedrift should track crustal composition, age, thickness, density, thermal state and provenance. A single terrain material ID is not sufficient to represent crustal evolution.

## 17. Oceanic lithosphere lifecycle

Oceanic lithosphere forms at ridges, cools and thickens as it moves away, accumulates sediments and may eventually subduct. Its density and strength evolve with age and hydration.

This lifecycle links tectonics to:
- ocean-basin depth and hypsometry;
- seafloor hydrothermal systems;
- ocean nutrient and trace-metal supply;
- sediment accumulation;
- carbon burial and carbonate formation;
- subduction-zone volatile cycling.

The ocean floor should be a geological material system with age and thermal history, not just a static bathymetric heightmap.

## 18. Rifting and continental breakup

Rifting stretches and thins lithosphere. It can proceed through distributed extension, localized faulting, magmatism and eventual breakup. Extension may be driven by far-field plate forces, mantle upwelling, gravitational collapse or plume-related weakening.

Rift evolution can produce fault-bounded basins, volcanic margins, new ocean basins and hydrothermal systems. Not every rift becomes an ocean; some fail and become aulacogens or aborted rifts.

Seedrift should represent rift progression as staged structural evolution with fault systems, crustal thinning, magmatic addition and basin subsidence.

## 19. Mantle plumes and hotspots

Mantle plumes are buoyant thermal or thermochemical upwellings that can produce intraplate volcanism, uplift, large igneous provinces and lithospheric weakening. Their origin, morphology and relation to deep mantle structures remain debated.

Plumes can occur in both mobile- and single-lid regimes. The 2023 tectonic manifesto argues that plume activity is a widespread indicator of active silicate-body interiors, with different plume abundance associated with vigorous, sluggish and inactive worlds. [7]

A plume is not a guaranteed fixed hotspot chain. Surface track geometry depends on plume stability, lithospheric motion, plate velocity, plume drift and evolving stress.

## 20. Large igneous provinces and resurfacing

Large igneous provinces involve enormous volumes of magma emplaced over geologically short intervals. They can alter topography, crustal structure, atmospheric composition and climate through volatile release and aerosol production.

Resurfacing may be localized, regional or global. Venus's extensive plains and possible large-scale resurfacing are important examples, though timing and mechanism remain debated. A 2025 review discusses Venus's likely stagnant-lid history and potential local sluggish/squishy behavior. [1]

Seedrift should distinguish volcanic volume, emplacement rate, eruption style, intrusive/extrusive fraction and volatile output. A single "volcanic activity" scalar hides critical differences.

## 21. Volcanic heat-pipe tectonics

On some small, strongly heated bodies, volcanic resurfacing may dominate heat loss. Io is the archetype: tidal heating powers intense volcanism, and repeated volcanic emplacement can renew the surface.

This is not conventional plate tectonics. The lithosphere can be resurfaced by lava and subsidence rather than globally recycled through a plate network.

For Seedrift, volcanic heat-pipe behavior should be a distinct tectonic/thermal regime tied to tidal dissipation, magma production and crustal resurfacing.

## 22. Stagnant-lid planets and crustal evolution

A stagnant lid does not imply a geologically dead planet. Mantle convection, plume activity, magmatism, crustal thickening, delamination, faulting and localized resurfacing can continue beneath or within a strong lid.

Mercury, the Moon and Mars preserve extensive ancient crust, while Venus displays widespread volcanic and tectonic features despite lacking Earth's global plate network. The 2025 terrestrial-body review highlights these diverse stagnant-lid histories. [1]

A stagnant-lid world can have high early activity followed by long quiescence, or retain regional volcanism and tectonic deformation. Regime and activity level are related but not identical.

## 23. Lithospheric delamination and dripping

Dense lower crust or lithospheric mantle can detach and sink into the mantle. Delamination and Rayleigh–Taylor drips redistribute mass, alter topography, induce mantle upwelling and trigger melting.

These processes can produce rapid regional uplift/subsidence and magmatism without global plate tectonics. They also affect gravity anomalies and crustal thickness.

Seedrift's geodynamic model should include a coarse instability/drip mechanism if regional crustal evolution is important; otherwise represent it as a parameterized mass-transfer event.

## 24. Lithospheric flexure and isostasy

Lithosphere bends under loads from mountains, volcanoes, sediment, ice, water and crustal thickening. Flexural response depends on elastic thickness, rheology, loading duration and support from mantle.

Isostasy describes gravitational compensation of topographic and density loads. Airy and Pratt models are simplified end-members; flexural models account for lithospheric strength over distance.

These processes link gravity, geodesy, geomorphology, cryosphere and tectonics. Seedrift should represent loading and unloading as mass/force changes and update terrain/elevation through a geophysical response, not by directly moving meshes alone.

## 25. Core–mantle boundary coupling

The core–mantle boundary controls heat transfer from core to mantle and is affected by mantle structure, temperature, composition and flow. Heat flux across this boundary influences core convection and dynamo viability.

A 2024 coupled mantle/core study proposes that sluggish-lid behavior over much of early Earth's history may have helped maintain core heat flow and a long-lived geodynamo before inner-core nucleation. [3]

This creates a key Seedrift feedback: tectonic regime changes mantle heat transport; mantle heat transport changes core cooling; core convection changes magnetic-field generation; magnetic environment affects atmospheric and radiation interactions.

Do not model dynamo strength independently from the interior's thermal and compositional evolution.

## 26. Geochemical differentiation and mantle reservoirs

Mantle melting extracts melts and incompatible elements, leaving depleted residues. Crust formation, subduction, delamination and plume recycling redistribute chemical reservoirs.

A planetary mantle may retain enriched and depleted domains over long timescales. Mixing is incomplete and spatially heterogeneous. Isotopic signatures can preserve histories of differentiation and recycling.

Seedrift's geochemistry should track conserved elemental inventories and reservoir transfers. Bulk chemistry should not be recalculated from terrain color or biome labels.

## 27. Volcanism and atmospheric evolution

Volcanic degassing releases water vapor, carbon dioxide, sulfur species, halogens and other volatiles. The composition and rate depend on magma chemistry, pressure, oxidation state, dissolved volatile content and eruption style.

Atmospheric evolution depends on volcanic supply, impact delivery, photochemistry, atmospheric escape, weathering, ocean uptake and biological processes. Volcanism is a source term, not a direct atmospheric composition setter.

Seedrift's atmosphere should consume explicit degassing fluxes from magma systems. The geology system owns the source reservoir; the atmosphere owns atmospheric mass and chemistry after transfer.

## 28. Hydrothermal systems and mineralization

Water circulating through hot crust exchanges heat and dissolves/precipitates minerals. Hydrothermal circulation occurs at mid-ocean ridges, volcanic arcs, rifts, impact structures and other heat sources.

Hydrothermal systems influence:
- ocean chemistry and trace-metal supply;
- mineral deposits;
- microbial habitats and chemosynthesis;
- crustal alteration and permeability;
- carbon and sulfur cycling;
- heat transfer from crust to ocean/atmosphere.

Hydrothermal activity requires coupled heat, permeability, fluid flow, reaction kinetics and mineral precipitation. A simple "vent present" flag cannot capture its ecological and geochemical consequences.

## 29. Long-term carbon cycle and tectonic climate regulation

The long-term carbon cycle connects volcanic/metamorphic degassing, silicate weathering, carbonate precipitation/burial, organic carbon burial, subduction and metamorphic decarbonation.

Silicate weathering consumes atmospheric CO₂ through chemical reactions; weathering rates depend on temperature, runoff, lithology, exposed area, erosion and biological activity. Carbonate formation and burial transfer carbon into sediments and crust. Subduction and metamorphism can return some carbon to the atmosphere through arc and volcanic degassing.

A 2020 Earth-science review describes silicate weathering as a climate feedback while emphasizing uncertainty in the global weathering response curve. [8]

This feedback is not instantaneous or universally stabilizing. Weathering can be limited by fresh rock supply, nutrient availability, runoff, temperature, mineralogy and sediment transport. Tectonic uplift and erosion expose reactive minerals and can increase weathering; volcanic degassing can add CO₂.

## 30. Planetary tectonics and habitability

Tectonics can influence habitability through:
- volatile cycling and atmospheric replenishment;
- long-term carbon regulation;
- nutrient and trace-metal supply;
- hydrothermal habitats;
- ocean-basin formation and renewal;
- crustal diversity and habitat complexity;
- magnetic dynamo coupling through core heat flow.

However, plate tectonics is not established as a universal prerequisite for habitability. Stagnant-lid planets may support long-lived surface or subsurface environments depending on water, heat, atmosphere, chemistry and timescale.

Habitability evaluation should be multidimensional and should not award a simple binary bonus for plate tectonics.

## 31. Planetary comparisons

**Earth:** long-lived mobile-lid plate tectonics, oceanic crust recycling, continental growth, vigorous hydrological and carbon cycles, active core dynamo.

**Venus:** extensive volcanic and tectonic resurfacing, likely predominantly stagnant-lid behavior with debated regional deformation and possible squishy-lid features.

**Mars:** ancient active crust and volcanism, long-lived localized magmatism, large-scale stagnant-lid evolution, crustal dichotomy and ancient dynamo evidence.

**Mercury:** ancient crust, contractional tectonics, large metallic core and weak present global field; no evidence for Earth-like global plate network.

**Moon:** ancient magma-ocean differentiation, early crust formation, long-lived preserved terrain and declining thermal activity.

**Io:** intense tidal heating and volcanic heat-pipe resurfacing.

**Europa/Enceladus:** ice-shell/ocean systems with tidal heating and potentially important water–rock interaction, but not terrestrial silicate plate tectonics in the Earth sense.

These comparisons demonstrate that planetary size, heat budget, composition, water, tidal forcing and initial conditions jointly shape tectonic histories. [1][7][9]

## 32. Numerical methods and model families

Possible approaches:
- **0D thermal evolution:** global energy reservoirs and cooling.
- **1D radial interior evolution:** radial temperature, density and phase structure.
- **2D/3D mantle convection:** buoyancy-driven flow and thermal/compositional transport.
- **Thermo-chemical convection:** composition and temperature evolve together.
- **Viscoplastic lithosphere models:** brittle/plastic yielding and regime transitions.
- **Plate kinematic models:** rigid plate motions and boundary interactions.
- **Geochemical box models:** reservoir exchange and elemental conservation.
- **Reduced-order regime models:** statistical transition and activity parameterization.
- **Event-driven geodynamics:** discrete impacts, overturns, plume events, rifting and resurfacing.

Full 3D thermo-chemo-mechanical simulation is computationally expensive and unnecessary for every Seedrift planet. A hybrid model can use global thermal evolution and regime classification, regional tectonic events and localized high-detail geology.

## 33. Deterministic multiscale Seedrift architecture

Recommended hierarchy:

1. **PlanetaryThermalEvolutionService:** energy reservoirs, radiogenic heating, cooling, phase changes and interior temperature profiles.
2. **MantleConvectionModel:** reduced convection intensity, heat flux, plume/drip statistics and compositional transport.
3. **TectonicRegimeController:** persistent regime state, transition criteria, hysteresis and event history.
4. **LithosphereCrustModel:** thickness, strength, age, composition, damage, hydration and thermal state.
5. **TectonicStructureRegistry:** plates where present, boundaries, rifts, faults, plumes and structural provinces.
6. **MagmatismVolcanismService:** melt production, transport, emplacement, degassing and hydrothermal heat.
7. **GeochemicalReservoirLedger:** conserved elements and volatile transfers among mantle, crust, ocean, atmosphere and biosphere.
8. **GeodynamicSurfaceResponse:** uplift, subsidence, flexure, isostasy and regional deformation.

The global model advances slowly in geological time; regional event systems process consequential changes; local gameplay samples terrain, hazards and environmental state. A world can retain geological memory while only nearby regions are resident.

## 34. Proposed data contracts

**PlanetaryThermalState:** body ID, mantle temperature profile, core temperature, heat production, surface heat loss, CMB heat flux, phase state, uncertainty and model version.

**MantleReservoir:** stable reservoir ID, mass, composition, temperature, water content, HPE inventory, density and spatial domain.

**TectonicRegimeState:** regime class, start time, transition history, confidence, driving parameters, yield-strength proxies and regional heterogeneity.

**LithosphereRegion:** stable region ID, thickness, age, temperature, composition, strength, damage, hydration, density and stress summary.

**PlateDefinition:** plate ID, geometry, angular velocity/rotation history, age distribution, oceanic/continental fraction, boundaries and motion uncertainty.

**TectonicBoundary:** boundary ID, type, connected plates/regions, convergence/divergence/shear rates, geometry, coupling strength and active state.

**MagmaticSystem:** source region, melt fraction, magma composition, storage state, flux, volatile inventory, thermal state and eruption/intrusion history.

**GeochemicalTransfer:** source reservoir, destination reservoir, element/species, mass, phase, time, process, uncertainty and event lineage.

**GeodynamicEvent:** event ID, event type, trigger, affected region, onset/duration, mass/energy transfers, terrain response, hazard links and parent event.

## 35. Fidelity tiers

- **Tier 0 — Static geology:** fixed crust and volcanic regions; no evolving tectonics.
- **Tier 1 — Global thermal evolution:** interior cooling, radiogenic heating and activity envelope.
- **Tier 2 — Tectonic regime evolution:** stagnant/mobile/episodic/plume-dominated classification with persistent history.
- **Tier 3 — Regional geodynamic events:** uplift, rifting, plume activity, resurfacing and subsidence.
- **Tier 4 — Plate kinematics:** explicit plates, boundaries, spreading and subduction for mobile-lid worlds.
- **Tier 5 — Thermochemical/geochemical coupling:** mantle reservoirs, volatile cycling, carbon and hydrothermal fluxes.
- **Tier 6 — Advanced thermo-chemo-mechanical models:** regional/3D convection, lithosphere failure, flexure and coupled core evolution.

Tier 1–3 provides a strong planetary-history foundation. Tier 4 should only be enabled for worlds whose tectonic regime supports a global plate network.

## 36. Cross-domain integration

**Gravity:** supplies body force and potential; receives mass redistribution and density structure summaries.

**Magnetism:** dynamo model consumes core heat flux, composition and rotation; geodynamic state controls long-term field evolution.

**Geodesy:** terrain and crustal models expose reference surfaces, elevation, deformation and gravity anomalies.

**Atmosphere:** receives volcanic degassing and weathering-related gas fluxes; owns atmospheric chemistry and escape.

**Ocean/hydrology:** exchanges water, carbon, nutrients and heat with crustal/hydrothermal systems.

**Cryosphere:** loads lithosphere, changes sea level and modifies surface mass distribution.

**Geomorphology:** receives uplift, subsidence, volcanism and structural controls; owns erosion and sediment transfer.

**Biology:** responds to habitat, nutrient, hydrothermal, disturbance and climate changes; does not own tectonic state.

**Timekeeping:** provides deep-time progression, orbital/tidal forcing and event chronology.

## 37. Conservation requirements

- Rock moved from mantle to crust through magmatism must leave the mantle reservoir.
- Subducted crust and sediment must enter a mantle reservoir or an explicitly modeled intermediate reservoir.
- Volcanic gases must transfer from magma to atmosphere/ocean rather than appear from nowhere.
- Carbonate burial must move carbon from ocean/biological pools into sedimentary reservoirs.
- Metamorphic decarbonation and degassing must transfer carbon back to fluids/atmosphere.
- Hydrothermal exchange must conserve water, dissolved species and energy within model tolerance.
- Heat sources and sinks must be counted once across interior, crust, ocean and atmosphere.
- Tectonic deformation may redistribute mass and energy but must not create either.

Conservation should be enforced at the chosen model resolution. A reduced model can aggregate material, but it must preserve declared totals and provenance.

## 38. Failure modes and anti-patterns

1. Assuming every planet has Earth-like plate tectonics.
2. Equating mantle convection with plate tectonics.
3. Treating tectonic regime as a permanent planet-generation label.
4. Ignoring initial thermal state and path dependence.
5. Treating water as a universal plate-tectonics switch.
6. Assuming planet size alone determines tectonic style.
7. Using constant mantle viscosity.
8. Ignoring compositional layering and HPE distribution.
9. Treating volcanic activity as a single scalar.
10. Spawning crust without mass provenance.
11. Setting atmospheric CO₂ directly from tectonic regime.
12. Assuming weathering instantly balances volcanic degassing.
13. Treating all mantle plumes as fixed hotspots.
14. Ignoring crustal age, thickness and composition.
15. Conflating regional squishy-lid deformation with global plate tectonics.
16. Ignoring core–mantle heat-flow coupling and dynamo history.
17. Rebuilding tectonic geometry from rendered terrain.
18. Updating deep-time events on render-frame cadence.
19. Allowing unloaded regions to lose geological history.
20. Claiming full 3D geodynamics from a statistical regime approximation.

## 39. Existing Seedrift foundations versus proposed mechanisms

Known project context includes planetary interior and mantle/volcanic physics research, geomorphology, hydrology, cryosphere, gravity, magnetic dynamo, atmosphere, ocean and long-term climate research. Seedrift also has seeded planetary terrain sampling and deterministic regional simulation foundations.

This does not establish that runtime currently contains a mantle convection solver, tectonic regime controller, plate kinematics, subduction, crustal age/composition ledger, dynamic plume system, planetary thermal evolution service or coupled carbon-cycle geodynamics.

Existing runtime weather and atmosphere are simplified regional approximations, not global coupled climate/geodynamic solvers. Proposed mechanisms in this document remain research architecture, not implemented features.

## 40. Implementation sequencing recommendation

1. Inventory current planet-generation, terrain, geology, atmosphere and save-state contracts.
2. Define planetary interior thermal/compositional state and conservation units.
3. Add a global 0D/1D thermal evolution model.
4. Add tectonic regime classification with persistent history and hysteresis.
5. Add regional uplift, subsidence, plume and resurfacing events.
6. Add lithosphere/crust age, strength, composition and hydration metadata.
7. Add plate kinematics only for mobile-lid worlds.
8. Add magmatism, degassing and hydrothermal mass/energy transfers.
9. Couple tectonic and weathering processes to long-term carbon reservoirs.
10. Connect core–mantle heat flux to magnetic dynamo evolution.
11. Add detailed thermo-chemo-mechanical solvers only where required.
12. Preserve geological state independently of terrain streaming and visual LOD.

## 41. Further research topics exposed

- Planetary magma-ocean crystallization and cumulate overturn.
- Core formation, light-element partitioning and inner-core evolution.
- Mantle phase transitions and super-Earth mineral physics.
- Tectonic regime hysteresis and statistical classification.
- Water-dependent lithosphere rheology and volatile cycling.
- Crustal differentiation, continental emergence and growth.
- Subduction initiation, slab breakoff and slab rollback.
- Mantle plumes, large igneous provinces and flood basalts.
- Planetary impacts as tectonic triggers and resurfacing events.
- Lithospheric flexure, delamination and gravitational instabilities.
- Hydrothermal circulation, mineralization and chemosynthetic ecosystems.
- Long-term carbon, sulfur, phosphorus and nitrogen cycles.
- Tectonic controls on ocean basin evolution and biodiversity.
- Tidal heating and tectonics on ocean worlds and satellites.
- Coupled core–mantle evolution and magnetic-field longevity.
- Exoplanet geodynamics and observable tectonic signatures.

## 42. Conclusion

Planetary tectonics is an evolving spectrum of thermo-chemo-mechanical regimes controlled by internal heat, mantle rheology, lithospheric strength, composition, water, gravity and planetary history. Earth-like plate tectonics is one outcome, not a universal template.

Seedrift should model the causal chain from planetary formation and thermal evolution through mantle convection, tectonic regime, crustal change, magmatism, volatile exchange and long-term habitability. A deterministic multiscale architecture can preserve deep geological memory without simulating every mantle cell or plate boundary at full resolution.

## References

1. Evolution of Terrestrial Planetary Bodies and Implications for Habitability (2025), Reviews of Geophysics: https://doi.org/10.1029/2025RG000902
2. Lee et al. (2025), Dissecting the puzzle of tectonic lid regimes in terrestrial planets, Nature Communications: https://www.nature.com/articles/s41467-025-65943-1
3. Al Asad & Lau (2024), Coupled fates of Earth's mantle and core: Early sluggish-lid tectonics and a long-lived geodynamo, Science Advances: https://doi.org/10.1126/sciadv.adp1991
4. Planetary Interior Configuration Control on Thermal Evolution and Geological History (2024), Journal of Geophysical Research: Planets: https://doi.org/10.1029/2024JE008361
5. Lenardic (2023), Modes of Mantle Convection, Their Stability, and What Controls Their Existence, Journal of Geophysical Research: Solid Earth: https://doi.org/10.1029/2023JB027274
6. On the Crustal Architecture of the Terrestrial Planets (2025), Journal of Geophysical Research: Planets: https://doi.org/10.1029/2025JE009139
7. A Tectonic Manifesto (2023), Geochemistry, Geophysics, Geosystems: https://doi.org/10.1029/2023CN000214
8. Penman et al. (2020), Silicate weathering as a feedback and forcing in Earth's climate and carbon cycle, Earth-Science Reviews: https://doi.org/10.1016/j.earscirev.2020.103298
9. Kerr & Stegman (2024), Mantle avalanches in a Venus-like stagnant lid planet, Earth and Planetary Physics: https://doi.org/10.26464/epp2024062
10. A window for plate tectonics in terrestrial planet evolution? (2016), Physics of the Earth and Planetary Interiors: https://doi.org/10.1016/j.pepi.2016.04.003
11. NASA Solar System Exploration, Venus: https://science.nasa.gov/venus/
12. NASA Solar System Exploration, Mars: https://science.nasa.gov/mars/
13. NASA Solar System Exploration, Mercury: https://science.nasa.gov/mercury/
14. NASA Solar System Exploration, Io: https://science.nasa.gov/jupiter/moons/io/
15. NASA, Earth's Interior: https://science.nasa.gov/earth/earth-interior/
16. USGS, Understanding Plate Motions: https://pubs.usgs.gov/gip/dynamic/understanding.html
17. USGS, This Dynamic Earth: The Story of Plate Tectonics: https://pubs.usgs.gov/gip/dynamic/
18. National Academies, Origins, Worlds, and Life: A Decadal Strategy for Planetary Science and Astrobiology 2023–2032: https://nap.nationalacademies.org/catalog/26522/origins-worlds-and-life-a-decadal-strategy-for-planetary-science-and
19. Michaut, Davaille & Labrosse (2026), Formation and Evolution of Planetary Stagnant Lids and Crusts, Annual Review of Fluid Mechanics: https://doi.org/10.1146/annurev-fluid-112723-055048
20. Solomatov (1995), Scaling of temperature- and stress-dependent viscosity convection: https://doi.org/10.1029/94JB02956

**Research-only status:** no runtime code changes, tests, parser checks, audits, gameplay validation or implementation claims are included.
