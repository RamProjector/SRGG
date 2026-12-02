# Seedrift Integrated Planetary Geology, Tectonics, Geodynamics and Habitable Landscapes Research

**Date:** 2026-12-02  
**Scope:** Planetary interiors, lithosphere, tectonic regimes, crustal evolution, earthquakes, volcanism, hydrothermal systems, geomorphology, geological cycling and ecological consequences.  
**Status:** Research synthesis and architecture guidance only. No proposed capability is claimed to be implemented or validated.

## Executive synthesis

A habitable planet is not static terrain with weather layered on top. Its surface is the moving, chemically evolving boundary of a cooling interior. Mantle convection and lithospheric strength determine whether the outer shell is stagnant, mobile, sluggish or episodically reorganized. Those regimes govern crust production and recycling, topographic relief, volcanic and hydrothermal activity, fluid pathways, mineral availability, atmospheric outgassing and long-term carbon exchange. Erosion and sedimentation translate tectonic relief into soils, aquifers, deltas, coastal shelves and habitat mosaics. Biological communities exploit these gradients, modify weathering and sediment, and can feed back on atmosphere and ocean.

For Seedrift, the central design implication is **causal continuity across geological timescales**. The world generator should not independently roll a mountain range, volcanic field, soil type and species distribution. Those features should be coherent consequences of shared geological history, even if runtime uses compressed statistical representations. A practical model can retain high-resolution local collision and terrain while using coarse persistent geological provinces and event histories to determine ecological conditions.

A second implication is that Earth-style plate tectonics must not be the universal default. Comparative planetary research distinguishes several lid regimes, and planetary bodies can change regimes as they cool. A Seedrift planet needs tectonic-mode parameterization, not a hard-coded Earth plate map. Recent reviews and numerical work discuss stagnant, mobile, sluggish, plutonic-squishy and episodic behavior [1–3].

A third implication is that geological processes have radically different characteristic timescales. Seismic rupture takes seconds to minutes; volcanic unrest may evolve over hours to years; hydrothermal circulation varies over days to millennia; erosion and basin filling operate over years to millions of years; tectonic rearrangement and mantle cooling span millions to billions of years. One universal per-frame update is physically and computationally inappropriate. Use event-driven acute hazards and conservative background evolution, with explicit transfers between timescale layers.

## 1. Evidence classes and scientific discipline

Separate four classes:
1. **Established physical principles:** conservation of mass, momentum and energy; heat conduction; buoyancy; elastic wave propagation; fluid flow; chemical kinetics; experimentally constrained material behavior.
2. **Strongly supported Earth observations:** plate boundaries, seismicity, volcanic products, crustal ages, topography, geochemical tracers, hydrothermal fluids and geomorphic records.
3. **Active planetary interpretations:** tectonic histories of early Earth, Venus and Mars; onset and persistence of plate tectonics; mantle heterogeneity and geodynamo; habitability implications of different tectonic modes.
4. **Speculative worldbuilding:** fictional mineral chemistries, non-Earth tectonic modes, unusual mantle compositions and extrapolations to alien histories.

A geological simulation must distinguish observation, inferred process and generated hypothesis. An ancient volcanic province can be a high-confidence map feature while its precise plume origin remains uncertain. Store confidence and provenance with generated interpretations where practical.

## 2. Planetary thermal evolution

### 2.1 Initial heat and long-term cooling

A rocky planet inherits energy from accretion, impacts, gravitational differentiation and short-lived radionuclides. Additional internal heat comes from long-lived radioactive decay, secular cooling and latent or gravitational energy associated with core crystallization. The initial state can include a magma ocean or partially molten mantle, followed by crystallization, differentiation and development of a mechanically coherent outer lid.

A schematic planetary energy budget is:

\[
\frac{dE_{int}}{dt}=H_{rad}+H_{sec}+H_{lat}+H_{grav}-Q_{surf}
\]

The terms represent radiogenic heating, secular cooling, latent heat, gravitational energy release and net surface heat loss. Detailed models must avoid double-counting latent and gravitational terms already included in enthalpy formulations.

Conductive heat transfer follows Fourier's law:

\[
\mathbf q=-k\nabla T
\]

where k is thermal conductivity. In a static lithosphere, heat crosses the lid largely by conduction. In a convecting mantle, bulk transport is dominated by advection, while conduction remains important across thermal boundary layers.

The mantle's state is not one global temperature. Distinguish mean mantle potential temperature, lithospheric geotherm and thickness, core-mantle boundary heat flux, crustal radiogenic contribution, local plume anomalies, melt fraction and latent-heat buffering.

### 2.2 Convection and rheology

A canonical measure of convective vigor is the Rayleigh number:

\[
Ra=\frac{\rho g\alpha\Delta T d^3}{\kappa\eta}
\]

where density is rho, gravity g, thermal expansivity alpha, temperature contrast delta-T, mantle depth d, thermal diffusivity kappa and viscosity eta. Higher Ra generally favors vigorous convection, but the real mantle is non-Newtonian, compressible, compositionally heterogeneous and strongly temperature- and pressure-dependent.

A schematic Arrhenius viscosity law is:

\[
\eta(T,P)=\eta_0\exp\left(\frac{E_a+PV_a}{RT}-\frac{E_a+P_0V_a}{RT_0}\right)
\]

Real rocks also depend on grain size, water content, stress, mineral phases, melt fraction and deformation mechanism. A game-scale model should parameterize their combined effects on effective viscosity, yield strength and weakening rather than simulate microscale rheology.

### 2.3 Thermal boundary layers and lid formation

The lithosphere is a cold, mechanically strong thermal boundary layer above a hotter, weaker mantle. It thickens as it cools, but strength is not temperature alone: composition, hydration, grain size, inherited faults, melt intrusion and strain history matter.

A stagnant lid insulates the interior and can become thick. A hot stagnant lid may still experience extensive volcanism and intrusive magmatism, transporting heat and material through the lid. A cold stagnant lid is comparatively inactive. Mobile-lid behavior recycles lithosphere and couples surface deformation to mantle flow. Sluggish-lid behavior permits distributed motion and deformation without coherent rigid plate recycling. Episodic-lid behavior alternates long intervals of relative stability with short-lived mobilization or overturn.

Recent planetary synthesis treats multiple lid modes and transitions rather than assuming all rocky worlds possess Earth-like plates [1,2]. A 2025 numerical study identifies six modeled regimes, including episodic-squishy lid, and emphasizes self-consistent magmatism [3]. These are model outcomes, not a universal planetary phase diagram.

### 2.4 Heat pipes, plumes and intrusive versus extrusive cooling

In a stagnant-lid world, mantle heat can reach the surface through localized volcanism, intrusions, dikes and sills. High volcanic output does not by itself demonstrate plate tectonics. Heat-pipe-like cooling can occur through repeated magma ascent and eruption while the lithosphere remains globally unfragmented.

Mantle plumes are buoyant upwellings associated with thermal and/or compositional anomalies. Surface expressions may include broad uplift, volcanism, rifting, flood-basalt provinces or volcanic chains. The mapping is not unique: lithospheric thickness, pre-existing structures, mantle composition and melt productivity alter outcomes.

**Seedrift implication:** volcanic provinces should be outputs of a thermal engine and stress field, not proof of a global plate network.

## 3. Tectonic regimes and planetary diversity

### 3.1 Mobile-lid plate tectonics

Earth's modern mobile lid is organized into relatively coherent plates separated by deformation zones:
- **Divergent boundaries:** extension, decompression melting, new oceanic crust, rift valleys and ridge hydrothermal circulation.
- **Convergent boundaries:** subduction, trenches, volcanic arcs, accretionary prisms, deep earthquakes and mountain building.
- **Transform boundaries:** lateral displacement, shear localization and earthquakes, usually with less direct volcanism.

Subduction is a major driver because cold, dense oceanic lithosphere can sink and pull the rest of a plate. USGS describes typical subduction rates of roughly 2–8 cm/year and links locked shallow megathrust interfaces to accumulated stress and large earthquakes [4]. Rates vary by boundary and interval; this terrestrial range is not a universal constant.

Plate tectonics recycles oceanic crust, transports water and carbon into the mantle, returns volatiles through volcanism, and builds topography through convergence and collision. It creates long-lived patterns: stable cratons, active margins, young volcanic arcs, ocean basins and sedimentary foreland basins.

### 3.2 Stagnant, sluggish and episodic lids

A stagnant lid has little global lateral mobility. Surface deformation can still occur through thermal contraction, impacts, magmatic loading, plume uplift, local rifting or faulting. Crust can preserve ancient surfaces because global recycling is limited.

A sluggish lid is intermediate: the lithosphere moves and deforms without behaving as fully rigid plates with sharply focused boundaries. Distributed strain, intrusive magmatism and mantle traction may be important. The details remain an active research topic.

An episodic lid can spend long intervals in a stable state and then undergo relatively rapid reorganization. A world generator should allow discrete tectonic transitions, not only continuous plate drift.

A useful world-history state sequence is hot stagnant, mobile/sluggish transition, mobile-lid, episodic mobilization and cold stagnant. Transitions may depend on mantle temperature, effective lithospheric yield strength, hydration, melt production, gravity, planet size and boundary-layer thickness. Do not assign deterministic thresholds without calibration; treat transition surfaces as uncertain.

### 3.3 Regime indicators

Potential indicators include global surface mobility, deformation localization or plateness, fraction of lithosphere recycled per unit time, mean lithospheric thickness, volcanic/intrusive heat transport, mantle potential temperature, surface heat flux, crustal age distribution and continuity of subduction-like boundaries.

No single indicator is sufficient. High volcanism may occur in stagnant-lid worlds; rifts do not necessarily mature into ocean basins; ancient crust does not prove a planet was always stagnant. Combine indicators and preserve uncertainty.

## 4. Crust formation, differentiation and mineral evolution

### 4.1 Planetary differentiation

Early heating and melting allow dense metal-rich material to segregate toward the center while silicate material forms mantle and crustal reservoirs. Subsequent partial melting, crystallization, assimilation and metamorphism create compositional diversity.

Partial melting is controlled by pressure, temperature, volatile content and source composition. Melt extraction leaves a chemically depleted residue and generates an enriched melt. Repeated melting and crystallization can separate incompatible elements into evolved crustal reservoirs while compatible elements remain preferentially in residual minerals.

A simplified equilibrium batch-melting relation is:

\[
C_l=\frac{C_0}{D+F(1-D)}
\]

where D is the bulk partition coefficient, F melt fraction, C0 source concentration and Cl melt concentration. Fractional melting, reactive transport and multiphase systems require different formulations.

### 4.2 Crustal families and mineral assemblages

A world may contain mafic volcanic and plutonic crust, evolved felsic/intermediate crust, ultramafic mantle exposures, metamorphic belts, impact-melt breccias, hydrothermal alteration zones, sedimentary basins and evaporite deposits.

These are not texture labels alone. They imply different densities, strengths, weathering products, nutrient availability, permeability and groundwater chemistry. Mineral assemblages control element mobility, biological accessibility and secondary mineral precipitation.

A plausible mineral system should be constrained by parent composition, pressure-temperature history, fluid composition and reaction path. Avoid arbitrary ore veins independent of geological process.

### 4.3 Metamorphism and fluids

Metamorphism changes mineral assemblages as rocks experience new pressure, temperature and fluid conditions. Burial, collision, subduction, contact heating and hydrothermal circulation drive reactions. Fluids transport heat and chemicals, weaken some rocks, precipitate minerals in fractures and modify permeability.

Metamorphic devolatilization can release water and carbon-bearing species. In subduction systems, dehydration of the descending slab transfers fluids into the overlying mantle wedge and contributes to arc melting [5].

## 5. Lithosphere mechanics, faults and deformation

### 5.1 Stress, strain and brittle-ductile behavior

Stress is force per area; strain describes deformation. Planetary stress reflects gravity, thermal contraction, plate forces, mantle traction, magmatic pressure and topographic loading. Rocks deform elastically, fracture brittly or flow ductilely depending on temperature, pressure, strain rate, composition and fluids.

The brittle-ductile transition is not a universal depth. It varies with geothermal gradient, lithology, pore pressure and strain rate. Faults may be inherited and reactivated under new stress orientations, creating structural memory.

A simplified Coulomb fault-strength relation is:

\[
\tau_f=c+\mu(\sigma_n-P_f)
\]

where cohesion is c, friction coefficient mu, normal stress sigma-n and pore-fluid pressure Pf. Raising pore pressure reduces effective normal stress and can facilitate slip. Real faults exhibit rate-and-state friction, heterogeneous stress, gouge evolution and complex geometry.

### 5.2 Fault networks and permeability

Faults can be barriers, conduits or mixed systems. Hydraulic behavior depends on fracture aperture, connectivity, mineral sealing, stress orientation and fluid chemistry. A fault may become more permeable after rupture and later seal through mineral precipitation. Repeated earthquakes and fluid flow create dynamic permeability.

For Seedrift, faults should influence groundwater and hydrothermal routing, springs and seeps, landslide susceptibility, seismic source geometry, terrain fracture patterns, mineralization and habitat connectivity. Do not assume every visible fault is an open water conduit. Permeability should evolve and may be anisotropic.

### 5.3 Earthquake nucleation and rupture

Tectonic loading accumulates elastic strain around locked fault segments. When frictional resistance is exceeded, rupture propagates, releasing stored elastic energy into seismic waves and permanent displacement. Rupture depends on stress, friction, fault geometry, fluids, material contrasts and prior slip history.

A rough elastic energy scale is:

\[
E\sim\frac{1}{2}\Delta\tau\Delta u A
\]

where stress drop is delta-tau, average slip delta-u and rupture area A. This is an order-of-magnitude relation, not a full magnitude or radiated-energy model. Only a fraction of released mechanical energy becomes seismic radiation; the rest is dissipated through frictional heating, fracture and other processes.

Earthquake cascades may include primary rupture and aftershocks; surface rupture and displacement; liquefaction in susceptible saturated sediment; slope failure and rockfall; submarine landslides and tsunamis; infrastructure and ecosystem damage; altered springs, groundwater levels and fluid chemistry.

USGS documents how subduction megathrusts can produce large earthquakes, tsunamis, uplift/subsidence, volcanic arcs and landslides through coupled processes [4]. One hazard does not guarantee all others; consequences depend on geometry, magnitude, depth, sediment, water and topography.

### 5.4 Seismic waves and ground response

P waves are compressional; S waves are shear; surface waves can produce strong near-surface motion. Wave speeds depend on density and elastic moduli:

\[
v_P=\sqrt{\frac{K+4G/3}{\rho}},\qquad
v_S=\sqrt{\frac{G}{\rho}}
\]

where bulk modulus is K, shear modulus G and density rho. S waves do not propagate through fluids as they do through a solid shear medium. Layering, fractures, sediment thickness and basin geometry modify amplitude and duration. Soft sediment can amplify selected frequency bands; topography and material interfaces scatter waves.

A game-scale system should not trace full 3D seismic wavefields continuously. It can use a source event, distance/depth attenuation, local geology amplification classes and probabilistic secondary-hazard triggers. Offline generation can calculate broad hazard provinces.

## 6. Magmatism, volcanic systems and eruption dynamics

### 6.1 Melt generation and ascent

Magma forms through decompression melting, flux melting, heat transfer or combinations. Decompression melting occurs as mantle rises and pressure falls; flux melting occurs when volatiles such as water lower the solidus; heat-transfer melting occurs when hot magma or intrusions heat surrounding rock.

Magma composition, temperature, dissolved volatiles, crystal fraction and conduit geometry influence viscosity and eruption style. Silica-rich, crystal-rich or cooler magma is often more viscous than hotter, less polymerized mafic magma, but volatile content and shear conditions complicate the relationship.

As magma ascends, pressure decreases and dissolved gases may exsolve. Bubble growth, coalescence, fragmentation and conduit processes can produce explosive behavior. Effusive versus explosive outcomes depend on the coupled magma-fluid-conduit system; a simple silica-equals-explosive rule is insufficient.

### 6.2 Storage and unrest

Magma can accumulate in distributed crystal mushes, sills, dikes and transient reservoirs rather than one permanent spherical chamber. Unrest indicators include deformation, seismicity, gas flux, thermal anomalies and fluid-chemistry changes. None is individually a reliable deterministic eruption timer.

An event model should track magma supply and recharge, volatile content and exsolution, reservoir pressure and host-rock stress, conduit permeability and sealing, eruptive output and deposit type, post-eruptive degassing and hydrothermal response.

### 6.3 Products and landscape change

Volcanism creates lava fields, tephra, ash fall, pyroclastic density currents, domes, calderas, dikes, sills and edifices. These products differ in grain size, porosity, permeability, strength, weathering rate and soil development.

Fresh volcanic deposits can initially be nutrient-poor or chemically harsh, but weathering can release minerals and create fertile soils. Ash changes albedo, infiltration, roughness and atmospheric aerosol loading. Lava can bury habitats and reroute drainage; volcanic edifices can create orographic rainfall and elevational zones.

### 6.4 Gas and climate links

Volcanoes emit water vapor, carbon dioxide, sulfur species and other gases in proportions that vary with magma and tectonic setting. Sulfur dioxide can form sulfate aerosols that cool the surface over short periods; carbon dioxide can contribute to longer-term greenhouse forcing. Volcanic emissions must be considered alongside weathering, ocean uptake, biological carbon cycling and atmospheric chemistry.

A Seedrift volcanic emitter should not simply increase gas concentration without a mass budget. It should draw from a geological source reservoir, transfer material into atmosphere or hydrosphere, and permit removal through oxidation, dissolution, deposition, weathering or biological uptake where relevant.

## 7. Hydrothermal circulation and water-rock reactions

### 7.1 Physical circulation

Hydrothermal systems arise when water circulates through heated crust and exchanges heat and chemicals with rocks. At oceanic ridges, seawater enters permeable young crust, reacts at depth, becomes buoyant and exits through vents. The system includes recharge zones, reaction zones, upflow pathways and discharge zones.

Darcy's law gives a first approximation to porous-media flow:

\[
\mathbf q=-\frac{k}{\mu}(\nabla P-\rho\mathbf g)
\]

where permeability is k, viscosity mu, pressure P, density rho and gravity vector g. Real hydrothermal flow may involve fractures, multiphase fluids, boiling, phase separation, variable permeability and strong temperature dependence.

### 7.2 Chemical gradients and mineral precipitation

Water-rock reactions alter pH, redox state, dissolved metals, silica, sulfur, hydrogen, methane and carbonate chemistry. As fluids mix and cool, minerals precipitate and can build chimneys, veins, alteration halos and impermeable seals. Precipitation changes permeability, which redirects later flow: chemistry and fluid mechanics form a feedback.

Recent reviews emphasize that hydrothermal fluid composition depends on host lithology, heat source, temperature-pressure conditions, phase separation and fluid-rock reaction pathways [6,7]. Hydrothermal systems exchange heat and elements with the ocean and contribute to seafloor ecosystem chemistry [6].

### 7.3 Serpentinization and chemical energy

Serpentinization occurs when water reacts with ultramafic rocks. It can generate hydrogen and strongly reducing, often alkaline fluids; depending on conditions and available carbon, methane and organic compounds may form. These settings provide chemical disequilibria that can support microbial metabolisms, but hyperalkalinity, low inorganic carbon and nutrient scarcity can make life difficult.

A 2025 synthesis of serpentinite-hosted ecosystems highlights microbial diversity and unresolved questions about carbon sources, ecological limits and evolutionary histories [8]. A 2025 Mariana forearc study reports biomarker evidence consistent with a subsurface chemosynthetic biosphere experiencing temporal shifts in methane-related metabolism [9]. These observations do not mean all serpentinization systems are inhabited.

### 7.4 Subsurface biosphere and energy limitation

Deep subsurface microbial communities can be supported by chemolithoautotrophic primary production, including metabolisms using hydrogen as an electron donor. Energy supply can be extremely low, and activity may be slow or episodic. The deep terrestrial subsurface is less characterized than surface environments; community interactions, viral effects and cryptic cycles remain active research topics [10].

For Seedrift, subsurface life should depend on electron donors and acceptors, carbon and nutrient supply, water activity and permeability, temperature/pressure/salinity/pH, fluid residence time, mineral surfaces and energy flux per unit biomass. Chemical energy potential is not actual biomass: thermodynamic feasibility, kinetics, nutrients and competition constrain productivity.

## 8. Weathering, erosion, sediment and landscape evolution

### 8.1 Weathering pathways

Physical weathering breaks rock through thermal stress, freeze-thaw, salt crystallization, abrasion, unloading and biological action. Chemical weathering dissolves or transforms minerals through hydrolysis, oxidation, carbonation and hydration. Biological weathering includes root growth, organic acids, microbial redox reactions and bioturbation.

Rates depend on mineralogy, temperature, water, runoff, reactive surface area, soil residence time, vegetation and erosion. Relief can increase erosion and expose fresh minerals, but high erosion can reduce soil residence time and limit chemical alteration.

### 8.2 Silicate weathering and carbon regulation

Silicate weathering consumes atmospheric CO2 over geological timescales through reactions that transfer alkalinity and dissolved carbon to the ocean, where carbon can be stored or precipitated. The long-term carbon cycle couples volcanic/metamorphic degassing, weathering, river transport, ocean chemistry, carbonate burial and subduction.

A simplified atmospheric carbon budget is:

\[
\frac{dC_{atm}}{dt}=F_{degassing}+F_{fire}+F_{respiration}-F_{photosynthesis}-F_{weathering\rightarrow ocean}-F_{other\ sinks}
\]

This is a conceptual reservoir balance. Each flux must be defined to avoid double-counting transfers between atmosphere, biosphere, soil, ocean and sediment.

A 2025 perspective argues terrestrial and marine silicate weathering should be understood as a connected continuum from mountains to deep sedimentary environments, with local flux direction shaped by source material and environmental history [11]. Weathering products can undergo downstream reactions; local dissolution alone does not specify net planetary CO2 drawdown.

### 8.3 Erosion and sediment transport

Water, wind, ice and gravity move sediment. Hillslope processes include creep, landslides, debris flows and rockfall. Rivers transport dissolved load, suspended sediment and bedload; deposition occurs where transport capacity falls. Glaciers erode and transport sediment through abrasion and quarrying. Wind creates dunes, loess and deflation surfaces.

A sediment budget must conserve mass:

\[
\frac{dM_s}{dt}=I_s-O_s+P_s-R_s
\]

where sediment mass is Ms, inputs Is, outputs Os, local production Ps and remobilization Rs for the chosen control volume. Erosion is transfer, not disappearance.

### 8.4 Basins, groundwater and landscape memory

Tectonic subsidence and sediment loading create basins that accumulate sediment and organic matter. Faults, folds and stratigraphic layers create aquifers and confining units. Groundwater can persist long after rainfall or surface conditions change, producing delayed springs, wetlands and chemical discharge.

Landscape state should retain parent material and bedrock, sediment thickness and grain size, soil horizons, drainage networks, groundwater storage and hydraulic connectivity, fault permeability, erosion/deposition history and disturbance/burial history. A newly exposed surface may inherit mineral substrate but not mature soil, seed bank, microbial community or drainage network.

## 9. Core evolution, mantle coupling and magnetic-field history

A metallic core can convect when buoyancy is generated by thermal and compositional processes. Inner-core crystallization releases latent heat and light elements; secular cooling and differentiation contribute buoyancy. Convection in an electrically conducting fluid can sustain a dynamo under suitable rotational and flow conditions.

The mantle controls heat extraction across the core-mantle boundary. Lithosphere and tectonic regime can therefore influence core cooling and magnetic-field evolution indirectly. A 2024 coupled mantle-core study argues a sluggish-lid regime during much of the Precambrian can reconcile aspects of mantle thermal history with a long-lived geodynamo [12]. Newer work emphasizes spatial heterogeneity in core-mantle heat flux and possible influence on ancient field behavior [13]. These remain active interpretations, with uncertainties in paleomagnetic records and deep mantle structure.

The magnetic field is not a binary shield toggle. It varies in strength, geometry and polarity. Atmospheric escape and radiation exposure also depend on stellar wind, atmospheric composition, ionospheric processes, gravity and upper-atmosphere chemistry. Seedrift has separate magnetosphere/space-weather research; this document connects long-term boundary conditions to interior evolution rather than duplicating the full space-weather model.

## 10. Geological controls on biodiversity and evolutionary opportunity

### 10.1 Topography creates environmental gradients

Mountain building, rifting, volcanism and basin formation alter elevation, slope, aspect, rain shadows, drainage, soil parent material and temperature. Relief creates habitat heterogeneity but also barriers. A mountain chain can isolate populations, create elevational gradients, produce wet windward and dry leeward climates, and provide refugia during climatic shifts.

A 2026 synthesis highlights correspondence between biodiversity and physical geography, including topographic complexity generating climatic gradients, barriers and habitat patchiness [14]. This is not a universal claim that more relief always means more species.

### 10.2 Tectonic vicariance and dispersal

Continental fragmentation, island-arc formation, seaway opening, mountain uplift and river capture can split or reconnect populations. Isolation can promote divergence; renewed corridors can enable dispersal, competition and hybridization. Outcomes depend on dispersal capacity, generation time, habitat continuity, population size and environmental change.

Biogeography should distinguish hard barriers, semi-permeable barriers, corridors and transient connections such as land bridges, seasonal wetlands and volcanic island chains.

### 10.3 Disturbance, succession and extinction risk

Earthquakes, eruptions, landslides, floods, glacial advances and basin drainage changes can reset habitats. Disturbance may destroy populations but create new substrate, successional stages and habitat mosaics. Landscape persistence depends on refugia, recolonization routes, dormant propagules and metapopulation structure.

Do not make every disturbance beneficial. Severe, repeated or spatially synchronous disturbance can exceed recovery capacity and cause regional extinction. Outcomes depend on intensity, footprint, recurrence interval, species traits and connectivity.

### 10.4 Geochemical niches and primary production

Hydrothermal vents, mineral springs, volcanic soils, iron-rich seepages, sulfur-rich wetlands and serpentinized terrains create unusual chemical niches. Microbial metabolisms may exploit redox couples rare at the surface. These communities can support larger food webs or modify mineral and nutrient fluxes, but energy and nutrient budgets must close.

## 11. Coherent causal model for Seedrift

Represent geology as a hierarchy rather than a monolithic global simulation.

### 11.1 Planetary state

Persistent planet-level variables include radius, mass, gravity and rotation; mantle potential temperature and heat budget; core state and estimated dynamo regime; tectonic regime and transition history; crustal production/recycling rates; global volatile and carbon reservoirs; broad lithosphere thickness and surface heat-flow patterns.

### 11.2 Geological province state

Each province can store province type and age, crustal composition and thickness class, stress regime and deformation rate, fault-network descriptors, magmatic supply and volcanic recurrence, geothermal gradient and heat-flow class, mineral/alteration assemblages, topographic uplift/subsidence trend, erosion/sediment supply and uncertainty/provenance.

### 11.3 Regional process state

A region can store active seismic or volcanic event identifiers, local ground deformation and hazard exposure, hydrothermal sources/sinks and fluid chemistry, groundwater level/permeability/recharge, weathering and soil parent-material flux, sediment input/output/deposition, ecological disturbance and recolonization state.

### 11.4 Local interaction state

Near the player or active ecology, resolve terrain collision and slope, rock/soil material response, local fractures and fluid outlets, heat/gas/water/toxic exposure, ash/dust/debris/unstable ground, event acoustics, creature response and habitat suitability.

This hierarchy lets geological causality influence local play without simulating mantle convection at frame rate.

## 12. Quantitative model families

These are research recommendations, not existing Seedrift implementations.

### 12.1 Interior thermal model

Use low-dimensional mantle and core reservoirs:

\[
C_m\frac{dT_m}{dt}=H_m-Q_{lm}-Q_{mc}
\]
\[
C_c\frac{dT_c}{dt}=H_c+Q_{mc}-Q_{cmb}
\]

Heat capacities, production and interface fluxes are parameterized. A calibrated reduced-order model can represent regime-dependent heat loss.

### 12.2 Tectonic regime model

Use a discrete regime plus continuous descriptors:

\[
S_{tect}=(mode, mobility, plateness, recycling, magmatism, lid\_strength)
\]

Transitions should use probabilistic thresholds informed by mantle temperature, lithosphere strength, water content and melt-assisted weakening. Retain transition history so crustal ages and structures remain coherent.

### 12.3 Stress and seismic hazard model

Store long-term tectonic loading and fault-segment state. For each segment approximate orientation, length, depth and connectivity; friction and cohesion class; pore pressure and stress proxy; accumulated slip deficit; rupture-threshold distribution; recurrence uncertainty.

An event releases a bounded fraction of stored elastic energy and triggers spatially attenuated ground motion. Secondary hazards depend on local slope, sediment, saturation and bathymetry. Do not present deterministic earthquake prediction.

### 12.4 Volcanic and magmatic model

Track magma supply, volatile reservoir, storage-pressure proxy, conduit permeability and eruption history. Event classes may include effusive flow, ash-producing explosive event, dome growth, fissure eruption and degassing episode. Probabilities depend on composition, temperature, crystal fraction, volatile content and stress. Deposit volume must be mass-conserving at the selected abstraction.

### 12.5 Hydrothermal model

Use a network of recharge, reaction and discharge nodes connected by permeability-weighted flow. Each node tracks water, enthalpy and selected dissolved species. A reaction network converts mineral/water inputs to altered rock and fluid outputs. Use bounded species sets rather than full geochemical equilibrium for every voxel.

### 12.6 Erosion and sediment model

Use catchment-based sediment production, routing and deposition. Slope thresholds can trigger landslide/debris-flow events; river transport capacity can govern deposition; groundwater and weathering influence soil development. Material is transferred, not duplicated or deleted.

### 12.7 Geological-ecological coupling

Expose geology-derived habitat fields: substrate chemistry, soil maturity/depth, moisture retention, thermal anomalies, groundwater access, mineral toxicity/nutrient availability, disturbance recurrence, topographic isolation and corridor connectivity. Species response functions should be trait-specific and include tolerances, dispersal, generation time, dormancy and energy requirements.

## 13. Conservation and timescale architecture

### 13.1 Conservation rules

Each subsystem declares its control volume and conserved quantities:
- energy: interior, crust, hydrothermal fluid and surface heat;
- water: precipitation, infiltration, groundwater, runoff, hydrothermal circulation and ocean;
- carbon: atmosphere, biomass, soil, dissolved ocean, carbonate and mantle;
- sulfur and other volatiles: rock, fluid, atmosphere, sediment and biomass;
- sediment: source, transport, storage and export;
- mineral mass: parent rock, dissolved species, secondary minerals and deposits.

A transfer has one source and one destination. A flux leaving a region enters another reservoir or a documented external sink.

### 13.2 Multirate integration

Suggested timescale classes:
- seconds–minutes: seismic rupture, local shaking and debris motion;
- minutes–days: eruption pulses, ash fall, hydrothermal transients and slope failure;
- days–years: groundwater response, vegetation recovery, soil moisture and weathering;
- years–millennia: sedimentary change, soil formation, volcanic recurrence and ecological succession;
- millennia–millions of years: tectonic rearrangement, crust formation, mountain building and long-term carbon cycling;
- millions–billions of years: mantle cooling, core evolution and tectonic-regime transitions.

Use event scheduling for acute processes and coarse aggregated steps for slow processes. When the player returns to a dormant region, integrate accumulated changes with bounded catch-up and deterministic event ordering. The existing regional simulation's bounded fixed-step approach is a useful engineering precedent, but geology needs its own timescale and conservation design.

### 13.3 Determinism and persistence

Derive stable province and event seeds from world seed, province identity and geological epoch. Persist compact state deltas rather than full per-frame histories. Event records should include event and parent IDs, geological region, event class and epoch, source reservoir and transferred quantities, affected footprint, uncertainty/confidence, ecological/atmospheric consequences and deterministic seed.

Do not store unbounded seismic micro-events or every weathering increment. Aggregate background processes and retain consequential events plus summaries.

## 14. Proposed Seedrift data contracts

Conceptual contracts, not existing GDScript classes or database columns:

**PlanetInteriorState**
- mantle_temperature_proxy
- core_heat_flux_proxy
- radiogenic_heat_budget
- tectonic_mode
- lid_strength_proxy
- global_melt_production
- geological_epoch
- uncertainty_profile

**GeologicalProvince**
- province_id and province_type
- crust_composition and crust_age_range
- lithosphere_thickness_class
- stress_regime and fault_network_id
- heat_flow_class and magmatic_activity_class
- hydrothermal_potential
- uplift_subsidence_rate
- sediment_supply_class

**FaultSegmentState**
- segment_id and geometry_ref
- friction_class and cohesion_class
- pore_pressure_proxy
- stress_accumulation
- permeability_state
- last_major_slip_epoch
- rupture_probability_band

**VolcanicSystemState**
- system_id and magma_composition_class
- magma_supply_rate and volatile_inventory
- storage_pressure_proxy
- conduit_state and unrest_indicators
- eruption_history_summary

**HydrothermalNetworkState**
- network_id
- recharge_nodes, reaction_nodes and discharge_nodes
- permeability_graph
- temperature_proxy and fluid_chemistry
- mineral_precipitation_state
- microbial_energy_potential

**LandscapeGeologyState**
- parent_material and weathering_class
- sediment_thickness and soil_maturity
- groundwater_storage and drainage_connectivity
- slope_failure_susceptibility
- ecological_refugia_score

## 15. Fidelity tiers and implementation sequence

**Tier 0 — coherent generated history.** Generate geological provinces, broad tectonic regime, crust age/composition, major faults, volcanic provinces, mountain belts, basins and drainage. Ensure topography, soil parent material and biome placement are mutually consistent. This can be mostly offline and deterministic.

**Tier 1 — regional geological consequences.** Add slow state for erosion, sediment, groundwater, weathering, volcanic recurrence and hydrothermal potential. Regions consume generated province boundary conditions; they need not simulate deep mantle processes at runtime.

**Tier 2 — local acute events.** Add bounded seismic, volcanic, landslide and hydrothermal events near active areas. Use event-driven consequences, material response and local ecological disruption. Limit active events and physics queries.

**Tier 3 — coupled geology and ecology.** Add geochemical niches, substrate succession, subsurface microbial communities, species dispersal barriers, refugia and ecological memory. Use species-specific response traits and nutrient/energy constraints.

**Tier 4 — alternate planetary histories.** Support non-Earth tectonic regimes, different gravity and thermal histories, episodic tectonics, unusual crust compositions and ocean-world analogues. This requires robust parameter ranges and explicit uncertainty.

Recommended order: coherent history, geological province contracts, hydrology/erosion coupling, acute hazards, hydrothermal ecology, then deep planetary evolution. This avoids building complex event simulation on inconsistent world geology.

## 16. Existing Seedrift systems versus proposed capabilities

Known project context includes a seeded planetary sampler for climate, moisture, elevation and biome; regional simulation and persistence; regional atmosphere with gas species, wind, simplified chemistry and volcanic/fungal emitters; weather and hydrology approximations; terrain streaming and collision generation; ecological and dormant-fauna systems; and separate research on mantle/volcanic physics, impacts, magnetosphere, carbon and climate coupling.

The atmosphere includes tectonic offsets in regional gas composition and volcanic outgassing emitters. These are simplified atmospheric source terms. They do **not** establish that a mantle convection solver, plate network, fault mechanics engine, eruption simulator, hydrothermal network or geological carbon-cycle engine exists.

No current implementation claim is made about moving tectonic plates, evolving lithosphere strength, coupled mantle-core energy balance, dynamic fault stress and rupture, physical magma storage or eruption dynamics, crustal differentiation or mineral reaction paths, hydrothermal circulation, groundwater/sediment mass budgets, or geological controls on evolutionary biogeography.

This deliverable is research documentation only.

## 17. Risks and safeguards

1. **Earth-centric assumptions:** do not assume all rocky planets have Earth-style plates, oceans or carbon cycles.
2. **False precision:** avoid exact eruption or earthquake prediction from weak proxies.
3. **Timescale collapse:** do not update mantle cooling at actor-physics cadence.
4. **Unclosed budgets:** do not create gas, water, sediment or minerals without source reservoirs and sinks.
5. **Double-counted fluxes:** distinguish transfers from net planetary gain/loss.
6. **Overcoupling:** a fault may influence groundwater and seismicity, but need not force every local variable to change in lockstep.
7. **Unrealistic deterministic thresholds:** use distributions and uncertainty for regime transitions and event triggers.
8. **Ecological overclaim:** chemical disequilibrium creates potential energy, not guaranteed life.
9. **Visual-physics coupling:** geological visual detail should not force collision detail or continuous physics.
10. **Unbounded persistence:** retain summarized geological history and consequential events, not every microscopic process.
11. **Catastrophe spam:** acute events require spatial, temporal and ecological context.
12. **Confusing simulation with evidence:** generated alien geology is a design hypothesis, not an empirical discovery.

## 18. Future validation concepts

No tests or validation were run for this research document. If implementation is later authorized, validation targets should include thermal-reservoir energy closure; mass balance for magma, gases, water and sediment; tectonic regime outputs consistent with selected parameterization; plate-boundary topology and motion continuity in mobile-lid mode; no impossible plate overlap or unbounded gaps; fault rupture energy bounded by stored stress; seismic attenuation consistent with the chosen approximation; eruption deposits consistent with source magma; hydrothermal node flux conservation; weathering and sediment transfers consistent across catchments; geology-derived habitat fields stable under deterministic seeds; and dormant-region catch-up matching continuous integration within stated tolerances.

Validation should use published observations and appropriate analogues, while planetary extrapolation remains explicitly uncertain.

## 19. Open scientific questions

- Under what conditions does a stagnant lid transition to mobile or episodic behavior?
- How do water, melt, grain size and inherited damage alter lithospheric strength?
- How did early Earth couple mantle cooling to core heat loss and dynamo generation?
- How common are long-lived hydrothermal systems on stagnant-lid planets?
- How do mantle composition and crustal recycling alter long-term atmospheric inventories?
- How do biological communities modify hydrothermal mineral precipitation and elemental fluxes?
- What are the relative contributions of mountain weathering, low-temperature seafloor alteration and reverse weathering to long-term carbon and alkalinity budgets?
- How much topographic complexity promotes diversification before fragmentation and extinction risks dominate?
- How can reduced-order models preserve causality without false precision?

## 20. Conclusions

The geology layer should be a persistent planetary boundary-condition generator and slow evolving system. Its highest-value contribution is not spectacular earthquakes or eruptions in isolation; it is the causal chain linking interior heat, tectonic regime, crustal composition, topography, water-rock chemistry, soil development, climate feedback and ecological opportunity.

For Seedrift, the robust path is a multiscale model: generate coherent geological history; derive provinces, faults, volcanic systems and basins; expose stable regional properties to hydrology, atmosphere and ecology; then simulate consequential local events at high resolution. This preserves scientific causality while respecting bounded simulation and persistence constraints.

Evidence supports geological diversity and strong coupling among interior evolution, surface processes and habitability. It does not support one universal tectonic pathway or deterministic mapping from geology to biodiversity. Seedrift should represent alternatives, uncertainty and history dependence as first-class properties.

## References

1. Michaut, C., Davaille, A. & Labrosse, S. (2026). “Formation and Evolution of Planetary Stagnant Lids and Crusts.” *Annual Review of Fluid Mechanics*, 58. https://doi.org/10.1146/annurev-fluid-112723-055048
2. “Evolution of Terrestrial Planetary Bodies and Implications for Habitability” (2025). *Reviews of Geophysics*. https://doi.org/10.1029/2025RG000902
3. Lyu, T. et al. (2025). “Dissecting the puzzle of tectonic lid regimes in terrestrial planets.” *Nature Communications*. https://doi.org/10.1038/s41467-025-65943-1
4. U.S. Geological Survey. “Introduction to Subduction Zones: Amazing Events in Subduction Zones.” https://www.usgs.gov/special-topics/subduction-zone-science/science/introduction-subduction-zones-amazing-events
5. NOAA Ocean Exploration. “What features form at plate tectonic boundaries?” https://oceanexplorer.noaa.gov/ocean-fact/tectonic-features/
6. Teece, B. L. et al. (2025). “Hydrothermal vents through space and time: experimentally simulating dynamic flow-through systems on Earth and other worlds.” *Earth-Science Reviews*. https://doi.org/10.1016/j.earscirev.2025.105311
7. Azami, K. (2025). “Magma Differentiation, Phase Separation, and Volatiles: Factors Controlling Chemistry of Submarine Hydrothermal Fluids.” *Geochemistry, Geophysics, Geosystems*. https://doi.org/10.1029/2025GC012636
8. “Microbial ecology of serpentinite-hosted ecosystems” (2025). *The ISME Journal*. https://pmc.ncbi.nlm.nih.gov/articles/PMC11931622/
9. “Biomarker evidence of a serpentinite chemosynthetic biosphere at the Mariana forearc” (2025). *Communications Earth & Environment*. https://doi.org/10.1038/s43247-025-02667-6
10. “Microbial ecology of the deep terrestrial subsurface” (2024). *The ISME Journal*. https://doi.org/10.1093/ismejo/wrae091
11. “Earth’s silicate weathering continuum” (2025). *Nature Geoscience*. https://doi.org/10.1038/s41561-025-01743-y
12. Al Asad, M. & Lau, H. C. P. (2024). “Coupled fates of Earth's mantle and core: Early sluggish-lid tectonics and a long-lived geodynamo.” *Science Advances*. https://doi.org/10.1126/sciadv.adp1991
13. “Mantle heterogeneity influenced Earth’s ancient magnetic field” (2026). *Nature Geoscience*. https://doi.org/10.1038/s41561-025-01910-1
14. Pellissier, L. & Willett, S. D. (2026). “Tectonics, geomorphology and biodiversity.” *Current Biology*. https://doi.org/10.1016/j.cub.2026.09.008

---
**Completion boundary:** Research synthesis and proposed architecture only. No gameplay code, runtime systems, tests, parser checks, audits, PRs, merges or main-branch changes are included or implied.
