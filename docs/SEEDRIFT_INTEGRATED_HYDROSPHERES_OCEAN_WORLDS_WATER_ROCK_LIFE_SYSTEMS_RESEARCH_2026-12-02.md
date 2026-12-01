# Seedrift Integrated Hydrospheres, Ocean Worlds, Water-Rock-Live Systems Research

**Date:** 2026-12-02  
**Scope:** Planetary water inventories, ocean and subsurface-ocean formation, circulation, tides, ice, salinity, geochemistry, hydrothermal exchange, groundwater, cryosphere, aquatic ecology and habitability.  
**Status:** Research synthesis and proposed architecture only. No runtime implementation or validation is claimed.

## Executive synthesis

Water is not merely a biome decoration or a transport surface. It is a planetary working fluid that moves energy, dissolved matter, sediment, organisms and chemical disequilibrium between the interior, crust, atmosphere, ice and biosphere. A coherent hydrosphere therefore connects planetary formation and volatile delivery to ocean storage, phase transitions, circulation, rock-water reactions, nutrient limitation, biological energy and long-term climate.

Earth-like oceans and icy-moon oceans are not interchangeable. Surface oceans are forced by winds, solar heating, tides, rotation, freshwater input and atmospheric exchange. Subsurface oceans beneath ice may lack wind forcing and direct sunlight, with circulation driven by basal heating, ice melting/freezing, salinity and tidal dissipation. In both cases, density structure and mixing control transport, but the boundary conditions and energy sources differ. A recent 2026 synthesis compares ocean chemistry across Earth, early Mars, Ceres, Europa, Enceladus and Titan, emphasizing that water-rock reactions and environmental conditions determine aqueous chemistry and habitability [1].

The most important design principle for Seedrift is **closed water, energy and solute pathways**. A river should be supplied by precipitation, snow/ice melt, groundwater or upstream flow; it should export water and sediment downstream. An ocean should exchange heat and solutes with atmosphere, rivers, sediments and crust. An ice shell should grow or melt according to energy and salt balance. A hydrothermal vent should draw from a heat source and rock-fluid reaction reservoir. An ecosystem should consume available chemical or photosynthetic energy and return matter through respiration, excretion and decomposition. A plausible hydrosphere emerges from linked budgets, not independent visual effects.

A second principle is **habitability is multidimensional**. Liquid water alone is insufficient. Water activity, temperature, pressure, pH, salinity, redox disequilibrium, nutrients, energy flux, solvent chemistry, persistence and transport connectivity all constrain life. The 2026 habitable-oceans review explicitly notes that concentrated solutes and organics can reduce water activity and inhibit cellular processes [1]. An ocean can be liquid yet chemically energy-starved, nutrient-limited, isolated from fresh oxidants/reductants or physiologically hostile.

A third principle is **transport controls what can be used and what can be detected**. Nutrients generated at a seafloor may not reach an ice shell; surface oxidants may not penetrate to an ocean; hydrothermal particles may settle before plume transport; an aquifer may retain dissolved species for centuries. Europa studies underscore uncertainty in ice-shell communication and transport pathways [2,3]. Enceladus plume chemistry provides direct access to some ocean-derived material, but plume processing and fractionation complicate inference of bulk ocean composition [4].

## 1. Evidence discipline and planetary diversity

Use four evidence classes:
1. Direct observations: ocean salinity proxies, plume composition, ice-shell radar/microwave response, ocean temperature/salinity profiles, river discharge and measured water chemistry.
2. Strong physical inference: density-driven circulation, tidal dissipation, hydrothermal exchange, phase equilibrium and water-rock reactions.
3. Model-dependent planetary interpretation: ocean depth, ice-shell thickness, basal heat flux, global ocean connectivity, hydrothermal vigor and long-term persistence.
4. Speculative biology: actual life, ecosystem complexity, metabolic rates and biosignature production on other worlds.

Do not turn a plausible habitat into a claim that it is inhabited. For extraterrestrial ocean worlds, distinguish detection of water, evidence of salts/organics, thermodynamic energy potential, geochemical habitability and confirmed life. These are separate evidence levels.

### 1.1 Hydrosphere families

A planetary system may contain:
- Surface liquid oceans, seas and lakes.
- Seasonal or episodic rivers and lakes.
- Groundwater, deep aquifers and pore fluids.
- Glaciers, ice sheets, sea ice and permafrost.
- Brines and cryovolcanic fluids.
- Subsurface oceans beneath ice shells.
- High-pressure ice layers and deep water reservoirs.
- Transient impact-generated hydrothermal systems.

A world may host more than one water reservoir with limited exchange. Water inventory alone does not determine surface oceans: pressure, temperature, volatile chemistry, gravity, atmospheric retention, topography and interior heat all matter.

### 1.2 Planetary examples as analogues, not templates

Earth supplies observations of surface ocean circulation, river networks, groundwater, ice-ocean exchange and hydrothermal ecosystems. Europa supplies a possible global saline ocean beneath an ice shell; Enceladus supplies plume-sampled ocean material and evidence consistent with hydrothermal processes; Titan may contain a subsurface water-rich ocean and has a methane-ethane surface hydrological cycle; Ceres may preserve brines shaped by water-rock reactions; Mars records ancient aqueous environments and episodic brines. The 2026 review compares these settings but stresses their different histories and chemistries [1].

Seedrift should generate a hydrosphere family from planetary parameters and history, rather than copying Earth's continents and oceans onto every world.

## 2. Planetary water inventory and origin

### 2.1 Sources and reservoirs

Planetary water can be inherited from accretionary materials, delivered by volatile-rich bodies, released from hydrated minerals during heating and differentiation, produced or redistributed through chemical reactions, and retained or lost through atmospheric escape and geological cycling. The relative contributions remain uncertain for individual planets and moons.

Represent water as reservoirs:
- mantle-bound hydroxyl and hydrated minerals;
- crustal pore water and hydrated phases;
- surface liquid;
- groundwater and sediment pore fluids;
- atmospheric vapor and clouds;
- snow, glaciers and ice sheets;
- ocean-world ice shells and subsurface oceans;
- escaping water-derived hydrogen and oxygen species.

A reservoir balance is:

\[
\frac{dM_i}{dt}=\sum_j F_{j\rightarrow i}-\sum_k F_{i\rightarrow k}+S_i-L_i
\]

where Mi is water mass in reservoir i, F are transfers, S is an internal source term and L is a sink or escape flux. Internal transfers cancel when summed over a closed planetary system. Net loss must be represented explicitly.

### 2.2 Water phase boundaries

Water phase depends on temperature, pressure and composition. Pure-water freezing and boiling points shift with pressure; dissolved salts depress freezing point and change density, viscosity, water activity and mineral equilibria. At high pressure, water can form multiple ice phases denser than ordinary ice. Ammonia and other solutes can widen liquid stability ranges while also changing chemical suitability for life.

A phase model should use pressure-temperature-salinity state, not one global freezing threshold. A simplified phase classification may be enough for gameplay, but should preserve the distinction between liquid, ice Ih, high-pressure ice, vapor, supercritical fluid and concentrated brine where relevant.

### 2.3 Water activity

Water activity (aw) measures the effective availability of water for chemical and biological processes; it is not identical to water percentage. High solute concentration and dissolved organics can reduce aw. This matters for hypersaline lakes, evaporite brines, subsurface fluids and cryogenic ammonia-water systems. The 2026 review treats water activity as a central constraint on ocean habitability [1].

A Seedrift habitat suitability model should not infer habitability from liquid water alone. Use aw bands as a constraint, with species-specific tolerance functions and uncertainty.

## 3. Surface ocean physics

### 3.1 Hydrostatic pressure and stratification

For a nearly hydrostatic water column:

\[
\frac{dP}{dz}=-\rho g
\]

Pressure increases with depth and affects phase behavior, gas solubility, organisms and fluid properties. Density depends on temperature, salinity and pressure:

\[
\rho=\rho(T,S,P)
\]

Warm, fresh water is generally less dense than cold, salty water at comparable pressure, but seawater's equation of state is nonlinear. Density differences create stratification and buoyancy-driven circulation.

A simplified buoyancy frequency for a stably stratified fluid is:

\[
N^2=-\frac{g}{\rho_0}\frac{d\rho}{dz}
\]

with sign and vertical-coordinate convention chosen consistently. Strong stratification suppresses vertical exchange; weak stratification permits easier mixing. A 2025 review reports an observed increase of 0.8 ± 0.1% per decade in global upper-2000-m stratification since the 1960s, primarily temperature-driven, with projected increases under warming scenarios [5]. This is a modern Earth observation, not a universal alien-ocean rate.

### 3.2 Wind-driven circulation

Atmospheric winds transfer momentum to the ocean surface. Coriolis deflection, pressure gradients, basin geometry, coastlines and friction organize gyres, boundary currents, upwelling and downwelling. Rotation rate and ocean-basin geometry matter; a planet with different rotation or land distribution may have very different circulation patterns.

Ekman transport is a useful reduced-order concept: wind stress drives a net surface-layer transport approximately perpendicular to wind direction in a rotating system. Boundary currents can be narrow and fast; interior gyres are broad and slower. Upwelling brings nutrient-rich subsurface water to the photic zone, supporting productivity where light is available.

A coarse Seedrift ocean can represent basin gyres, major boundary currents, equatorial circulation and upwelling provinces without a full primitive-equation solver. It should conserve water and heat and provide regional current vectors, vertical mixing classes and nutrient transport.

### 3.3 Thermohaline and overturning circulation

Temperature and salinity differences create density contrasts that drive deep-water formation and overturning. High-latitude cooling, sea-ice formation and brine rejection can create dense water that sinks, while mixing and upwelling return deep waters toward the surface. The real ocean is not a simple conveyor belt: it contains multiple basins, pathways, eddies, boundary currents and mixing regimes.

Small-scale diapycnal mixing and mesoscale isopycnal stirring redistribute heat, freshwater and solutes. A 2026 observational framework estimates global thermohaline water-mass transformation from temperature and salinity variance dissipation, emphasizing the role and uncertainty of interior mixing [6]. Seedrift should distinguish along-density-surface stirring from cross-density-layer mixing.

### 3.4 Tides, waves and coastal exchange

Tides arise primarily from gravitational forcing by moons and stars, modified by basin resonance, bathymetry, coastlines and friction. Tidal currents mix shelf waters, drive intertidal exposure and move sediment. Wave action transports momentum and reshapes shorelines; storm waves and long-period waves can produce coastal erosion and inundation.

Tidal amplitude is not determined by moon mass alone. Orbital distance, orbital eccentricity, resonance, basin geometry and dissipation matter. On ocean worlds, tidal deformation can dissipate energy internally, warming ice shells and rocky interiors.

## 4. Ocean heat, salinity and mixing

### 4.1 Heat budget

A simplified ocean heat budget is:

\[
\frac{dH_o}{dt}=Q_{surface}+Q_{geothermal}+Q_{adv,in}-Q_{adv,out}
\]

where surface exchange includes shortwave and longwave radiation, latent and sensible heat fluxes. Geothermal input is important locally near hydrothermal systems and may be significant in ocean worlds. Advection transports heat between regions and depths.

Ocean heat capacity gives thermal inertia: large water masses change temperature more slowly than land or air. Heat storage affects climate, seasonal lag, storms, ice formation and marine heatwaves.

### 4.2 Salt and freshwater budgets

Salinity changes through evaporation, precipitation, river discharge, ice formation/melt, groundwater discharge, brine rejection, hydrothermal input and mineral reactions. A salt budget should track dissolved mass, not only a scalar salinity label:

\[
\frac{dM_{salt}}{dt}=F_{river}+F_{hydrothermal}+F_{dissolution}-F_{burial}-F_{precipitation}-F_{export}
\]

Salt is not destroyed when water evaporates; it becomes concentrated unless minerals precipitate or fluids are exported.

### 4.3 Mixing and eddies

Vertical mixing transfers heat, oxygen, carbon and nutrients across density layers. It is generated by turbulence, internal waves, tides, convection, shear instability and boundary interactions. Mesoscale eddies stir water along density surfaces and can trap or transport biogeochemical properties.

The 2026 mixing study underscores that small-scale and mesoscale processes are difficult to observe globally but important to water-mass transformation [6]. For Seedrift, parameterize mixing as spatially varying diffusivity and eddy transport rather than treating all ocean cells as instantly mixed.

### 4.4 Oxygen and nutrient ventilation

Oxygen enters surface waters through air-sea exchange and photosynthesis, then is consumed by respiration and oxidation. Deep oxygen depends on ventilation and organic-matter decomposition. Nutrients are supplied by rivers, dust, upwelling, sediment regeneration and hydrothermal sources, and removed by biological uptake, burial and export.

Oxygen minimum zones form where oxygen supply is weak relative to consumption. A 2026 review describes typical OMZ dissolved oxygen thresholds of roughly 20–100 μmol/L and emphasizes physical, chemical and biological controls [7]. Thresholds vary by definition and basin. Low-oxygen zones reorganize microbial metabolisms and nutrient cycles; they are not simply empty or dead regions.

A 2025 review describes microbial responses to deoxygenation and the coupling of carbon, nitrogen, sulfur and phosphorus cycles under hypoxia/anoxia [8]. Seedrift should model redox transitions, not only a binary oxygen on/off switch.

## 5. Marine carbon, alkalinity and nutrient chemistry

### 5.1 Carbonate system

Dissolved inorganic carbon is distributed among dissolved CO2, bicarbonate and carbonate ions, with speciation controlled by pH, temperature, pressure, salinity and alkalinity. Ocean uptake of atmospheric CO2 changes carbonate chemistry and can affect calcifying organisms.

A simplified carbon balance should distinguish dissolved inorganic carbon, dissolved organic carbon, particulate organic carbon, biomass and carbonate minerals. Air-sea gas exchange is not equivalent to permanent sequestration; carbon may return to the atmosphere through respiration, warming or circulation changes.

### 5.2 Alkalinity and buffering

Total alkalinity reflects the charge balance of bases and acids in seawater, strongly influenced by bicarbonate, carbonate, borate and other species. Weathering and river input, carbonate dissolution/precipitation, sediment reactions and hydrothermal exchange change alkalinity. Alkalinity and dissolved inorganic carbon jointly constrain pH and carbonate saturation.

For a game-scale model, use carbonate-system lookup tables or reduced equilibria calibrated over relevant temperature/salinity ranges. Avoid independently varying pH, alkalinity and carbonate concentration without chemical consistency.

### 5.3 Nitrogen, phosphorus, sulfur and iron

Nitrogen cycling includes fixation, assimilation, remineralization, nitrification, denitrification and anammox. Phosphorus is supplied by weathering, rivers, dust, sediment recycling and hydrothermal fluxes; it is removed through biological uptake and burial. Sulfur cycles across sulfate, sulfide and intermediate oxidation states, coupling microbial metabolisms to oxygen availability. Iron is often limiting in surface oceans and is controlled by dust, hydrothermal supply, redox chemistry, organic ligands and scavenging.

Nutrient ratios and chemical speciation matter. Total elemental abundance does not equal bioavailable nutrient. A world can have abundant phosphorus locked in minerals or abundant iron precipitated into insoluble phases.

### 5.4 Hydrothermal input and ocean chemistry

Hydrothermal systems can supply reduced compounds, metals and heat while removing or transforming seawater constituents. Fluid composition depends on host rock, temperature, pressure, phase separation and water-rock reaction history. Hydrothermal circulation can therefore create chemical gradients and mineral habitats, but the net effect on ocean chemistry depends on the balance of sources and sinks.

## 6. Ocean ecology and energy flow

### 6.1 Photosynthetic surface ecosystems

Where light penetrates, photosynthesis can provide primary production. The depth of the photic zone depends on sunlight, water clarity, dissolved substances, suspended sediment, ice cover and solar spectrum. Nutrient supply and mixing determine whether light is converted into sustained biomass.

Primary production is constrained by light, temperature, nutrient availability, carbon chemistry, grazing and mixing. A simple limiting-resource function can be:

\[
P=P_{max} f_T f_L \min(f_N,f_P,f_{Fe},f_C)
\]

This is an abstraction; real phytoplankton have diverse nutrient requirements and resource co-limitation.

### 6.2 Food webs and export

Primary producers support grazers, predators, decomposers and microbial loops. Sinking organic particles export carbon and nutrients from surface waters. Remineralization returns nutrients at depth; burial stores a fraction in sediment. Food-web efficiency and particle sinking depend on organism size, aggregation, temperature, oxygen and turbulence.

A biologically productive surface does not guarantee a productive deep ocean. Exported organic matter may be remineralized before reaching the seafloor, or may reach sediments and support benthic ecosystems.

### 6.3 Chemosynthetic ecosystems

In darkness, organisms can use chemical energy from redox reactions, including oxidation of hydrogen, methane, sulfide, ammonia, iron or other donors with suitable electron acceptors. Hydrothermal vents, cold seeps, serpentinization systems and subsurface aquifers create localized chemical disequilibria.

The energy available is constrained by Gibbs free energy:

\[
\Delta G=\Delta G^\circ+RT\ln Q
\]

A negative ΔG indicates thermodynamic favorability under the stated conditions, but does not guarantee a fast reaction or biological accessibility. Kinetics, catalysts, temperature, pressure, nutrient supply and transport all matter.

### 6.4 Ecosystem limits

Aquatic life depends on water activity, temperature, pressure, pH, salinity, redox state, nutrients, radiation, toxic compounds, energy flux and temporal stability. High pressure affects membranes and protein function; cold slows reaction rates; hypersalinity creates osmotic stress; high ammonia or extreme pH can constrain physiology.

A habitat model should use trait-specific tolerance ranges, not one universal habitable-ocean score. Include microbial communities with low energy demand and slow turnover separately from larger animals that need greater energy flux.

## 7. Ice, glaciers and cryosphere hydrology

### 7.1 Sea ice and ice sheets

Sea ice forms by freezing seawater and rejects much of its salt into surrounding water, creating brine and dense water. Ice growth and melt alter freshwater, stratification, albedo and habitat availability. Ice sheets flow under gravity, deform internally, slide over beds and interact with ocean water at grounding zones and ice shelves.

### 7.2 Subglacial hydrology

Meltwater can travel through surface channels, moulins, subglacial conduits and distributed basal drainage. Water pressure can alter basal friction and glacier speed. Flow paths control rock-water contact time and chemical weathering.

A 2025 review describes glaciers as biogeochemical reactors: meltwater exports microbial organic carbon, atmospheric nutrients and rock flour; subglacial flow paths alter reaction times and downstream nutrient supply [9]. This demonstrates that ice is a dynamic hydrological and ecological subsystem, not inert frozen terrain.

### 7.3 Ice-ocean exchange and the ice pump

At ice-ocean interfaces, pressure-dependent freezing temperature and ice draft variations can drive melting at depth and refreezing at shallower levels. This ice-pump process redistributes water and salt and changes ice texture and composition. A 2024 study scales this mechanism to ocean worlds and finds it may operate over a wide range of plausible pressures and salinities on Europa and Enceladus [10].

### 7.4 Ice-shell mechanics

Ice shells deform through brittle fracture, ductile creep, convection and tidal flexing. Thickness and thermal structure depend on heat flux, ice composition, grain size, impurities, convection and surface temperature. Fractures may open, close, refreeze or become salt-filled. The presence of surface fractures does not prove an open conduit to the global ocean.

Juno microwave radiometer observations published in 2026 are consistent, for an idealized pure-water-ice case, with a conductive Europa shell thickness of 29 ± 10 km and shallow small scatterers; the study argues these observed scatterers alone are unlikely to transport nutrients from the ocean [3]. This is an important caution against assuming easy surface-ocean exchange.

## 8. Ocean worlds and subsurface ocean architecture

### 8.1 Energy sources

Subsurface oceans may persist through radiogenic heating, tidal dissipation, latent heat, insulation by ice and interactions with rocky interiors. Orbital eccentricity, resonance, libration and internal structure influence tidal heating. Heating may be spatially localized, producing strong gradients and potentially hydrothermal activity.

### 8.2 Ice-ocean-rock layering

An ocean world may contain an outer ice shell, liquid ocean, high-pressure ice layers, hydrated silicate mantle, rocky core and metallic core. Not all bodies have the same layering. In some small icy bodies, the ocean may contact rock directly; in larger bodies, high-pressure ice may separate ocean and rock, limiting direct water-rock nutrient exchange.

The 2026 ocean chemistry synthesis compares these structural alternatives and their consequences for chemical exchange [1]. For Seedrift, high-pressure ice is a possible transport barrier and chemical boundary, not just another ice texture.

### 8.3 Europa

Europa's ocean is inferred from geophysical and magnetic observations, but composition and ocean-floor activity remain uncertain. Surface radiation can create oxidants; their delivery through the ice shell to the ocean is a key habitability question. The 2026 review notes that recent geophysical studies challenge assumptions of current seafloor volcanism or vigorous ongoing water-rock interaction, which could limit reductant supply [1]. The 2026 Juno microwave study constrains ice-shell structure but does not establish efficient ocean exchange [3].

### 8.4 Enceladus

Cassini sampled plume gases and ice grains, providing evidence of a subsurface ocean and a chemically rich environment. Observed species include hydrogen, methane, carbon dioxide, ammonia, salts, organics and phosphorus-bearing compounds. Silica nanoparticles have been interpreted as evidence consistent with high-temperature water-rock interaction. Yet plume materials can be fractionated during transport, freezing, bubble formation and ejection; plume composition is not a simple direct sample of bulk ocean water.

A 2026 review emphasizes uncertainties from plume transport and ice-ocean interface processing, alongside the importance of ocean dynamics for moving compounds from the interior to space [4]. A 2026 chemistry review notes possible long-lived ocean and hydrothermal processes but also uncertainties in particulate transport and stratification [1].

### 8.5 Titan, Ceres and other reservoirs

Titan combines a dense nitrogen-methane atmosphere, surface hydrocarbon lakes and a likely internal water-rich ocean. Its surface hydrological cycle is based on methane and ethane rather than liquid water; water-rich internal environments are chemically and thermally distinct. Ceres may contain relict brines and evidence of water-rock reactions, but the scale and persistence of present-day liquid reservoirs are uncertain. Other icy bodies may host layered brines, transient melt pockets or ancient oceans.

The key lesson is to model the actual solvent and phase regime. A methane lake is not an Earth-like freshwater lake, and a cryogenic water-ammonia ocean is not chemically equivalent to seawater.

## 9. Groundwater, aquifers and the deep hydrosphere

### 9.1 Porous and fractured flow

Groundwater moves through connected pore spaces and fractures under hydraulic gradients. Darcy's law for saturated porous media is:

\[
\mathbf q=-K\nabla h
\]

where q is specific discharge, K hydraulic conductivity and h hydraulic head. Hydraulic conductivity depends on permeability and fluid viscosity/density. Fractured aquifers are anisotropic and may be dominated by a small number of connected structures.

### 9.2 Recharge, storage and residence time

Recharge comes from rainfall, snowmelt, river leakage, lakes, irrigation analogues or hydrothermal condensation. Groundwater discharge feeds springs, wetlands, rivers, lakes and coastal waters. Residence times range widely from days to millennia depending on geology, flow paths and connectivity.

Groundwater provides delayed memory: a dry surface period does not immediately eliminate springs if aquifer storage remains high. Conversely, contamination can persist long after surface sources disappear.

### 9.3 Geochemical evolution

Groundwater chemistry evolves through mineral dissolution/precipitation, ion exchange, redox reactions, gas exchange, microbial metabolism and mixing. Deep fluids may become saline, reducing, hot or metal-rich. Residence time and reactive surface area control how far water chemistry departs from recharge composition.

For Seedrift, groundwater is valuable as a regional persistent reservoir that couples precipitation, geology, ecosystems and hazards. Use coarse aquifer units and spring discharge rather than simulating every pore.

## 10. River networks, lakes and wetlands

### 10.1 Catchment hydrology

A catchment receives precipitation and snowmelt, partitions water into interception, infiltration, evapotranspiration, soil storage, groundwater recharge and runoff. River networks route runoff downstream. A basic water balance is:

\[
\Delta S=P-ET-Q\pm G
\]

where S is storage, P precipitation, ET evapotranspiration, Q runoff/export and G net groundwater exchange. Define signs consistently and include snow/ice storage when relevant.

### 10.2 River flow and sediment

Discharge depends on catchment area, precipitation, storage, slope, soil, vegetation and channel geometry. Floods transport sediment and nutrients; low flows expose bars and reduce habitat connectivity. Channel migration creates floodplains and oxbow lakes. Sediment transport depends on grain size, flow velocity, bed slope and cohesion.

### 10.3 Lakes and wetlands

Lakes stratify thermally and chemically; turnover events can redistribute oxygen and nutrients. Shallow lakes may be mixed by wind, while deep lakes can develop persistent stratification. Wetlands retain water and sediment, transform nitrogen and carbon, provide nursery habitat and buffer floods. Their chemistry depends on hydroperiod, redox state, organic matter and hydrologic connectivity.

## 11. Coupled hydrology, climate and geology

### 11.1 Atmosphere-ocean exchange

Evaporation transfers water vapor and latent heat to the atmosphere. Precipitation returns freshwater and can change surface salinity and stratification. Sensible heat, longwave and shortwave radiation, wind stress and gas exchange couple the systems. Storms can mix surface layers and redistribute heat.

### 11.2 Ocean-land coupling

Ocean currents influence coastal temperatures, rainfall and storm development. Rivers deliver sediment, nutrients and alkalinity; coastal upwelling supplies nutrients; wetlands and estuaries transform terrestrial and marine material. Sea-level changes alter coastlines, estuaries, shelves and groundwater salinity.

### 11.3 Geological coupling

Tectonic uplift controls drainage gradients and sediment supply. Faults and fractures influence aquifers and hydrothermal circulation. Volcanic ash alters water chemistry and turbidity. Seafloor spreading and subduction influence ocean basin geometry and hydrothermal fluxes. Glacial erosion modifies topography and sediment supply.

### 11.4 Biological feedback

Organisms alter water chemistry and flow: photosynthesis and respiration change oxygen and carbon; calcifiers build carbonate structures; microbial mats bind sediment; roots and wetlands change infiltration; bioturbation modifies sediment oxygenation and nutrient flux. Ecosystems are not passive recipients of hydrological conditions.

## 12. Catastrophic and compound hydrosphere events

Potential events include floods, flash floods, storm surge, tsunamis, glacial lake outburst floods, ice-shelf collapse, rapid salinity change, lake overturn, hypoxia, harmful blooms, river avulsion, submarine landslides, seiche and abrupt groundwater discharge.

A tsunami requires displacement of a substantial water volume, often through earthquake rupture, submarine landslide, volcanic collapse or impact. Not every earthquake produces a tsunami. Coastal consequences depend on bathymetry, shoreline geometry, tide, wave period and run-up pathways.

Compound events matter: storm surge coinciding with high tide and river flood; heatwave plus stratification and oxygen depletion; glacial melt plus saturated slopes; volcanic ash plus rainfall and river blockage; drought plus groundwater depletion and salinity intrusion.

Event models should use physically meaningful triggers and bounded footprints, not random catastrophe rolls. Ecosystem outcomes depend on refugia, recolonization, exposure duration and species traits.

## 13. Quantitative architecture and Seedrift model contracts

This section proposes reduced-order architecture, not existing code.

### 13.1 Planetary hydrosphere state

Track:
- total water inventory by reservoir;
- ocean/ice/atmosphere/groundwater fractions;
- mean ocean depth and basin geometry class;
- ocean salinity and temperature profiles;
- ice fraction and shell thickness class;
- geothermal and tidal heat input;
- rotation/orbital/tidal forcing descriptors;
- global alkalinity and dissolved carbon/nutrient inventories;
- water-loss and volatile-exchange history;
- uncertainty and geological epoch.

### 13.2 Ocean basin state

Track:
- basin identity, bathymetry class and connectivity;
- temperature/salinity/density layers;
- surface and deep current vectors;
- vertical mixing and stratification;
- dissolved oxygen and nutrient inventories;
- dissolved inorganic carbon and alkalinity;
- productivity and export flux;
- hydrothermal input and sediment exchange;
- sea-ice cover and seasonal variability.

### 13.3 Aquifer/catchment state

Track:
- catchment area and drainage network;
- precipitation, snowmelt and evapotranspiration;
- soil and groundwater storage;
- hydraulic conductivity and permeability class;
- spring and river discharge;
- sediment and dissolved-solute flux;
- water table and salinity intrusion;
- wetland/lake storage and residence-time class.

### 13.4 Ocean-world interior state

Track:
- ice shell thickness and thermal gradient;
- liquid layer depth and salinity;
- high-pressure ice layer presence;
- basal heat flux and tidal dissipation proxy;
- ocean density stratification and circulation regime;
- rock contact and hydrothermal potential;
- oxidant/reductant supply pathways;
- plume or cryovolcanic transport connectivity;
- nutrient inventory and water activity.

### 13.5 Hydrothermal network state

Track:
- heat source and recharge/discharge nodes;
- fluid flow and residence time;
- temperature, pressure, pH, salinity and redox;
- dissolved donor/acceptor concentrations;
- mineral reaction and precipitation;
- permeability evolution;
- chemical energy flux;
- microbial productivity potential.

### 13.6 Ecological state

Track:
- light availability and photic depth;
- nutrient limitation and chemical speciation;
- oxygen/redox habitat bands;
- water activity and temperature/pressure tolerance;
- primary-production and chemosynthetic energy;
- trophic structure and particle export;
- habitat connectivity and disturbance history;
- species-specific physiological traits.

## 14. Conservation, numerical stability and timescale design

### 14.1 Conservation requirements

Water, salt, carbon, nitrogen, phosphorus, sulfur, oxygen, sediment and heat must be budgeted across reservoirs. A transfer must have a source and destination. Evaporation transfers water but leaves most salts behind; freezing partitions salt into brine; photosynthesis transfers inorganic carbon to biomass; respiration returns it; sedimentation moves matter into sediment storage.

### 14.2 Numerical methods

Use finite-volume or network-flow abstractions for water and solute transport where conservation is critical. Use semi-implicit or stable reduced-order methods for slow diffusion and thermal exchange. Use event-driven routing for floods, eruptions and ice failures. Use operator splitting carefully: sequentially applying advection, diffusion, reactions and phase change can introduce order errors if time steps are too large.

Advection-diffusion-reaction form:

\[
\frac{\partial C}{\partial t}+\nabla\cdot(\mathbf u C)=\nabla\cdot(D\nabla C)+R(C,T,P)
\]

where C is concentration, u velocity, D diffusivity/tensor and R reaction/source terms. For gameplay, use conservative graph transport across connected regions rather than solving this PDE over all world voxels.

### 14.3 Timescale hierarchy

- Seconds–minutes: waves, local turbulence approximations, rapid plume/vent pulses and flood fronts.
- Hours–days: tides, storm mixing, river floods, ice melt pulses and coastal exchange.
- Days–years: seasonal circulation, lake turnover, groundwater recharge, bloom dynamics and glacier melt.
- Years–millennia: aquifer residence, sedimentation, nutrient burial, ocean ventilation and ecosystem succession.
- Millennia–millions of years: basin evolution, seafloor alteration, ocean chemistry evolution, ice-shell cycling and long-term carbon exchange.
- Millions–billions of years: planetary water retention, ocean loss, interior cooling and long-term ocean-world persistence.

Use the existing regional fixed-step simulation as an engineering reference for bounded catch-up, not as a claim that all hydrospheric processes should share its step size.

## 15. Proposed fidelity tiers

**Tier 0 — generated water geography.** Generate coherent oceans, lakes, rivers, glaciers, groundwater provinces, bathymetry, catchments and coastlines from terrain, climate and geology. Ensure drainage and water volumes are plausible.

**Tier 1 — regional water budgets.** Track regional precipitation, evaporation, runoff, groundwater storage, snow/ice, river flow and ocean exchange. Preserve mass across region boundaries.

**Tier 2 — ocean and lake structure.** Add coarse stratification, salinity, temperature, oxygen, nutrient and current fields; include mixing and upwelling provinces.

**Tier 3 — chemistry and ecological energy.** Add carbon/alkalinity/nutrient cycling, oxygen minimum zones, photosynthetic and chemosynthetic production, hydrothermal communities and sediment exchange.

**Tier 4 — dynamic hazards and ocean worlds.** Add floods, storm surge, tsunami exposure, glacial lake outburst, ice-shell fracture and cryovolcanic transport. For non-Earth worlds, add tidal heating, high-pressure ice and ocean-rock separation.

**Tier 5 — planetary evolution.** Evolve volatile inventories, ocean loss/retention, ice-shell history, long-term chemistry and alternative solvent systems.

## 16. Integration with existing Seedrift systems

Known project context includes seeded climate/moisture/elevation/biome sampling, regional ecological and hydrological state, regional atmosphere with gas species and wind, simplified cloud/precipitation behavior, weather state, terrain streaming/collision, dormant ecology and persistence. Prior research also covers mantle/volcanic physics, geological processes, planetary climate and ocean-related habitability.

These existing systems provide useful interfaces, but they do not establish a complete ocean model. Regional precipitation and hydrology are not equivalent to a global catchment network or conserved ocean. Atmospheric humidity and cloud fields do not constitute air-sea flux coupling. A volcanic emitter is not a hydrothermal fluid network. Biome sampling is not an aquatic food web. No claim is made that Seedrift currently implements a global ocean circulation solver, dynamic tides, carbonate chemistry, aquifer network, cryosphere flow, ice-ocean exchange, ocean-world interior or marine biogeochemical cycles.

A practical integration path is:
1. make generated drainage and ocean basins coherent with terrain and climate;
2. define water and solute reservoirs and cross-region flux contracts;
3. couple regional hydrology to atmosphere, groundwater and ocean boundaries;
4. add coarse ocean temperature/salinity/oxygen/nutrient structure;
5. connect geology-derived hydrothermal sources and sediment chemistry;
6. add aquatic ecological energy and nutrient limitations;
7. only then introduce dynamic extreme events and alternate ocean-world regimes.

## 17. Risks and safeguards

1. **Water abundance fallacy:** liquid water is not synonymous with habitability.
2. **Earth-ocean assumption:** wind-driven circulation is not applicable to all subsurface oceans.
3. **Unphysical mixing:** instantaneous global mixing erases stratification and transport barriers.
4. **Unclosed salt budget:** evaporation and freezing concentrate solutes; salts do not disappear.
5. **False chemical precision:** pH, alkalinity and carbonate speciation must be internally consistent.
6. **Energy overclaim:** a redox reaction may be favorable but too slow or inaccessible to sustain biomass.
7. **Plume inference error:** plume composition may be fractionated relative to the bulk ocean.
8. **Ice conduit assumption:** surface fractures do not guarantee ocean connectivity.
9. **Unrealistic biosphere:** no confirmed extraterrestrial life is established by current evidence.
10. **Timescale mismatch:** ocean overturning and ice-shell evolution must not run at actor physics frequency.
11. **Numerical instability:** advection and reaction steps need bounded Courant and reaction timescales.
12. **Double counting:** avoid counting the same water or carbon flux at both source and destination.
13. **Unbounded simulation:** aggregate inactive basins and regions; simulate detailed flow only near active areas.
14. **Visual-only water:** rendered water surfaces must correspond to navigability, depth, temperature and hazards where gameplay depends on them.

## 18. Future validation concepts

No tests, simulations or validation were run for this research document. If implementation is later authorized, validation targets should include:
- global and regional water mass closure;
- salt conservation under evaporation, freezing and melting;
- energy closure across ocean, atmosphere, ice and geothermal inputs;
- river-network drainage without unexplained uphill flow;
- stable ocean stratification and mixing under bounded time steps;
- advection-diffusion-reaction positivity and mass conservation;
- groundwater storage/discharge consistency;
- carbonate chemistry consistency across pH, alkalinity and dissolved carbon;
- oxygen and nutrient budgets under photosynthesis, respiration and mixing;
- hydrothermal energy and solute flux closure;
- plausible ice-shell growth/melt response to heat and salinity;
- deterministic dormant-region catch-up;
- ecological production bounded by energy and nutrient supply.

## 19. Open questions

- How do planetary accretion and differentiation set long-term water inventories?
- Which ocean worlds maintain direct rock-ocean contact versus high-pressure ice barriers?
- How do tidal heating and orbital evolution determine ocean persistence?
- What controls the rate of oxidant delivery through icy shells?
- How do plume formation and phase separation bias inferred ocean composition?
- What are the energy limits of subsurface biospheres under low nutrient flux?
- How do deep ocean mixing and hydrothermal sources shape global chemistry?
- How do glacial and subglacial microbial processes influence downstream ecosystems?
- How do salinity, water activity and alternative solvents reshape physiological limits?
- What reduced-order models preserve water, heat and solute budgets without excessive runtime cost?

## 20. Conclusions

Seedrift's hydrosphere should be designed as a coupled transport and reaction system linking interior, rock, groundwater, rivers, lakes, oceans, ice, atmosphere and life. The same water molecule can move through precipitation, soil, aquifer, river, ocean, ice and atmosphere; its dissolved chemical cargo changes along the route. The same ocean can store heat, transport nutrients, ventilate oxygen, receive volcanic and hydrothermal inputs, and shape climate over long timescales.

The most robust implementation strategy is not a global high-resolution ocean solver. It is a hierarchy of conserved reservoirs, connected flow networks, regional water-mass properties and localized high-fidelity interactions. Generate coherent planetary water geography first; then add conservative regional hydrology, ocean structure, geochemistry, ecology and acute hazards. For ocean worlds, explicitly represent ice-shell barriers, tidal heating, high-pressure ice, water-rock contact and transport uncertainty.

Scientific evidence supports diverse liquid-water reservoirs and strong coupling between geology, chemistry and habitability. It does not establish life beyond Earth, universal ocean chemistry or guaranteed surface-ocean communication. Seedrift should make those uncertainties part of its world-generation logic.

## References

1. Stüeken, E. E. et al. (2026). “The chemistry of habitable oceans in the Solar system.” *Nature Communications*, 17, 5638. https://doi.org/10.1038/s41467-026-74955-4
2. “Habitability and exchange processes on the Jovian moons: implications for planetary protection measures” (2026). *Philosophical Transactions of the Royal Society A*. https://doi.org/10.1098/rsta.2024.0437
3. “Europa’s ice thickness and subsurface structure characterized by the Juno microwave radiometer” (2026). *Nature Astronomy*, 10, 84–91. https://doi.org/10.1038/s41550-025-02718-0
4. “Enceladus: Exploring a Habitable Ocean Beyond Earth” (2026). *Geosciences*, 16(10), 405. https://doi.org/10.3390/geosciences16100405
5. “Ocean stratification in a warming climate” (2025). *Nature Reviews Earth & Environment*, 6, 637–655. https://doi.org/10.1038/s43017-025-00715-5
6. “Global Observational Estimates of Thermohaline Transformations by Interior Ocean Mixing” (2026). *Journal of Physical Oceanography*. https://doi.org/10.1175/JPO-D-25-0265.1
7. “Characteristics and driving factors of oceanic oxygen minimum zone (OMZ) in the context of global change” (2026). *Science China Earth Sciences*. https://doi.org/10.1007/s11430-025-1783-9
8. “Microbial responses to ocean deoxygenation: Revisiting the impacts on organic carbon cycling” (2025). *iScience*, 28(7), 112826. https://doi.org/10.1016/j.isci.2025.112826
9. “Glacier biogeochemical cycling and downstream impacts” (2026). *Nature Reviews Earth & Environment*, 7, 124–143. https://doi.org/10.1038/s43017-025-00751-1
10. “Ice-Ocean Interactions on Ocean Worlds Influence Ice Shell Topography” (2024). *Journal of Geophysical Research: Planets*, 129(2). https://doi.org/10.1029/2023JE008036
11. NOAA Ocean Service. “What is ocean circulation?” https://oceanservice.noaa.gov/facts/currents.html
12. NASA. “Ocean Worlds.” https://science.nasa.gov/solar-system/ocean-worlds/
13. NASA Europa Clipper. Mission and science overview. https://europa.nasa.gov/
14. NASA Dragonfly. Mission overview and Titan science. https://science.nasa.gov/mission/dragonfly/

---
**Completion boundary:** Research and proposed architecture only. No gameplay code, runtime systems, tests, parser checks, audits, PRs, merges or main-branch changes are included or implied.
