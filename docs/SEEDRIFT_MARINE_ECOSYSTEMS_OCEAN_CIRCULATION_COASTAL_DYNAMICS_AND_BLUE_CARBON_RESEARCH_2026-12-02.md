# Seedrift Research: Marine Ecosystems, Ocean Circulation, Coastal Dynamics and Blue Carbon

**Date:** 2026-12-02  
**Repository:** `RamProjector/SRGG`  
**Branch:** `feature/biome-ground-cover-instancing`  
**Scope:** Scientific research synthesis and proposed architecture. This document does not claim the mechanisms described are implemented in Seedrift.

## Executive synthesis

The ocean should be represented as a connected, layered, moving ecosystem whose circulation, chemistry, geology and living communities interact across enormous ranges of space and time. It is not a uniformly blue surface with a few decorative fish. Ocean basins transport heat, freshwater, salt, nutrients, dissolved gases, particles and organisms. Coastal shelves receive river discharge and terrestrial material, experience strong tidal and wave forcing, and host productive habitats such as estuaries, mangroves, salt marshes, seagrass meadows and coral reefs. The open ocean is structured by light, nutrient supply, stratification, fronts, eddies and upwelling. Deep waters are dark, cold, high-pressure environments whose food supply often depends on sinking organic matter, chemosynthesis or episodic subsidies.

The most important architectural principle is **one authoritative ocean state with explicit exchanges across atmosphere, freshwater, land, sediment and biology**. The atmosphere owns atmospheric forcing; hydrology owns river and groundwater stores until they discharge to the coast; the marine system owns ocean water, circulation, salinity, temperature, sea level, marine chemistry and ocean habitats; biogeochemistry owns transformations of carbon, nitrogen, phosphorus, silica, sulfur and oxygen; geology owns substrate and tectonic context; organisms request resources and respond to environmental samples. Rendering is downstream of simulation truth.

A full three-dimensional global circulation model is neither necessary nor appropriate for every region in a real-time game. Seedrift should use a hierarchy:
1. Planetary ocean-basin topology, broad currents, depth provinces and climate regimes.
2. Regional ocean cells or graph nodes with temperature, salinity, mixed-layer depth, nutrient and oxygen state, currents, sea level and productivity.
3. Coastal/shelf regions with tides, river plumes, wave exposure, sediment exchange, habitat mosaics and local organisms.
4. Local high-detail areas where the player interacts with surf, reefs, kelp, seagrass, estuaries, hydrothermal vents or deep-sea habitats.

The model must preserve causality and conservation rather than chase numerical complexity. Surface heating and cooling change stratification; winds and density gradients drive circulation; currents and mixing redistribute heat and nutrients; upwelling supplies nutrients to the euphotic zone; phytoplankton fix carbon; food webs transfer energy; sinking particles export carbon to depth; microbes remineralize organic matter and consume oxygen; carbonate chemistry responds to dissolved inorganic carbon and alkalinity; reefs accrete or erode calcium carbonate; sea-level and sediment dynamics reshape coastal habitats; and organisms adapt, migrate, reproduce or decline as habitat conditions change.

## 1. Ocean as a planetary subsystem

### 1.1 Ocean domains and depth structure

The ocean contains distinct physical and ecological provinces:
- **Coastal zone:** land–sea transition, river plumes, estuaries, beaches, lagoons, tidal flats, mangroves, salt marshes and reefs.
- **Continental shelf:** shallow submerged margin with strong interactions among tides, waves, river inputs, benthic habitats and fisheries.
- **Continental slope and rise:** transition to deep basins, submarine canyons, sediment fans and mass-wasting features.
- **Open ocean/pelagic realm:** water column away from direct coastal influence, structured by currents, fronts, gyres, eddies and productivity regimes.
- **Benthic realm:** seafloor habitats from intertidal sediments to abyssal plains, trenches, seamounts and hydrothermal systems.
- **Polar seas:** seasonal sea ice, brine rejection, ice-edge productivity and strong seasonal light variation.
- **Marginal seas and semi-enclosed basins:** restricted exchange, strong local circulation, salinity and oxygen extremes.

Depth matters. A useful ecological division is the euphotic zone, where sufficient light supports photosynthesis; the mesopelagic twilight zone; the bathypelagic deep ocean; and the abyssal and hadal zones. These boundaries are not fixed depths: water clarity, season, latitude and productivity change light penetration.

### 1.2 Water masses and ocean memory

Water masses form through surface heating/cooling, evaporation/precipitation, sea-ice formation/melt and mixing. Their temperature and salinity jointly determine density. Deep-water formation and large-scale circulation can transport heat, oxygen, carbon and nutrients over long timescales. The ocean therefore has substantial memory: surface climate changes do not immediately equilibrate the deep ocean.

For Seedrift, use water-mass classes and regional state rather than attempting a global resolved thermohaline circulation. A water-mass record can store:
- Temperature and salinity.
- Density class or potential-density proxy.
- Oxygen and dissolved inorganic carbon.
- Nutrient concentrations.
- Age/residence-time class.
- Source region and dominant circulation pathway.
- Vertical mixing and renewal tendency.

This supports delayed responses: deep oxygen depletion, heat storage, nutrient return and carbon sequestration should not all respond instantly to surface forcing.

### 1.3 Ocean–atmosphere exchange

The ocean exchanges heat, momentum, water and gases with the atmosphere. Important fluxes include:
- Shortwave solar radiation absorbed by the surface and water column.
- Longwave radiative exchange.
- Sensible and latent heat fluxes.
- Wind stress and momentum transfer.
- Evaporation and precipitation.
- Air–sea CO2, oxygen, methane and other gas exchange.
- Aerosol and sea-spray exchange.

Evaporation removes freshwater and raises surface salinity; precipitation and river discharge freshen it. Wind stress drives surface currents and mixing. Heat flux changes stratification and sea-surface temperature. Gas exchange depends on concentration gradients, temperature, wind and solubility. The ocean is not always a CO2 sink: uptake or release varies spatially and temporally.

The existing Seedrift atmosphere is a regional layered approximation with wind, gases, cloud-water and precipitation behavior. It is not a coupled global atmosphere–ocean model. The marine architecture should accept forcing through an explicit interface and publish fluxes back to the atmosphere rather than duplicate atmospheric state.

## 2. Ocean circulation and hydrodynamics

### 2.1 Surface currents and wind forcing

Wind stress drives surface circulation. Large-scale gyres are shaped by wind patterns, planetary rotation, basin geometry and boundary currents. Western boundary currents are often narrow and fast; eastern boundary currents are generally broader and associated with upwelling in many regions. Equatorial currents, countercurrents and polar circulation add further structure.

A real-time simulation can represent basin-scale currents using a seeded vector field or graph network informed by latitude, wind belts, basin shape and broad density gradients. It should preserve coherent pathways, convergence/divergence zones and current direction across adjacent regions. It should not imply that a static vector field responds to all changes in wind and density.

### 2.2 Coriolis effects and geostrophic flow

Planetary rotation deflects moving water. At large scales, pressure-gradient forces and Coriolis acceleration often balance approximately in geostrophic flow. The Coriolis parameter varies with latitude and approaches zero at the equator. A global current model should not apply the same rotation response everywhere.

For a simplified game model, latitude-dependent circulation templates may establish the broad pattern, while local wind, coastline, bathymetry and density gradients perturb it. This captures meaningful spatial organization without solving full primitive equations.

### 2.3 Thermohaline circulation

Temperature and salinity control seawater density. Dense water can sink and contribute to deep circulation, while upwelling and mixing return deep water toward the surface. The real ocean circulation is not a single conveyor belt; it includes multiple overturning cells, gyres, boundary currents, eddies, tides and mixing processes.

Seedrift should use circulation pathways and water-mass renewal rates at regional fidelity. A region's deep-water oxygen and nutrient state should reflect its source, ventilation and residence time. Avoid a single global circulation arrow or instantaneous surface-to-deep mixing.

### 2.4 Tides

Tides are driven primarily by gravitational forcing from the Moon and Sun, shaped by basin geometry, resonance, coastline, bathymetry and friction. Tidal range varies greatly between coasts. Tides influence:
- Intertidal exposure and inundation.
- Estuary mixing and salt intrusion.
- Sediment transport and turbidity.
- Mangrove and salt-marsh hydroperiod.
- Reef and seagrass water motion.
- Organism feeding, spawning and migration.
- Coastal current and water-level cycles.

A full astronomical tide solver is unnecessary globally. Use regionally parameterized tidal constituents or periodic tide functions whose amplitude and phase depend on coastal basin context. The tidal model must be coherent across neighboring coastal cells and respect local phase differences.

### 2.5 Waves, swell and storm surge

Waves transfer energy across the ocean and interact with bathymetry, currents and coastlines. Wind waves grow with wind speed, duration and fetch; swell propagates beyond the generating storm. Nearshore waves shoal, refract, diffract, break and dissipate. Wave direction and period are as important as height for coastal erosion and habitat stress.

Storm surge is an abnormal water-level rise driven by atmospheric pressure and wind setup, often compounded by tides and wave runup. It is not the same as a tsunami. Coastal flooding risk depends on bathymetry, coastline geometry, storm track, tide phase, sea level and barriers such as dunes, reefs and mangroves.

For Seedrift, a wave climate record can include significant wave height, dominant period, direction, swell fraction and storm exposure. Local surf simulation can derive breaking zones from bathymetry and shoreline geometry. Regional coastal erosion should respond to wave energy and sediment availability, not animated foam alone.

### 2.6 Eddies, fronts and mesoscale structure

Ocean eddies transport heat, nutrients, plankton and organisms. Fronts form where water masses meet, creating strong gradients and often enhanced biological activity. Mesoscale features can be ecologically important even when they are not visible as dramatic surface swirls.

At regional fidelity, represent eddies and fronts as persistent, moving anomalies in current, temperature, salinity and productivity. They can create dynamic fishing grounds, migration corridors and ecological hotspots. Do not generate random eddy visuals without corresponding transport or ecological consequences.

### 2.7 Upwelling and downwelling

Upwelling brings cooler, nutrient-rich water toward the surface. It can be driven by wind-induced Ekman transport, coastal divergence, equatorial divergence, topography and eddies. Downwelling moves surface water downward and can ventilate deeper layers or transport organic material.

Upwelling often supports high productivity but may also bring low-oxygen or high-CO2 water to shallow habitats. Its ecological effects depend on nutrient stoichiometry, light, temperature, turbulence and water chemistry. A simple upwelling state should increase nutrient supply and modify temperature, oxygen and pH proxies rather than act as a generic fertility boost.

## 3. Marine water-column structure

### 3.1 Mixed layer and thermocline

The surface mixed layer is stirred by wind and convection. Beneath it, temperature may decline rapidly through a thermocline. The depth and strength of stratification vary with season, latitude, storms, freshwater input and regional currents.

Stratification controls nutrient resupply from depth and oxygen transport downward. Stronger or longer-lived stratification can isolate subsurface waters from atmospheric oxygen, while storm mixing can deepen the mixed layer and inject nutrients upward. The model should use mixed-layer depth and vertical exchange as state variables.

### 3.2 Light and the euphotic zone

Light attenuates with depth and depends on surface irradiance, dissolved organic matter, phytoplankton, suspended sediment and water clarity. A Beer–Lambert approximation can be used:

[
I(z)=I_0 e^{-k_d z}
]

where (I_0) is surface irradiance and (k_d) is an attenuation coefficient. Different wavelengths penetrate differently, affecting visual appearance and photosynthetic efficiency.

The euphotic depth should vary by region and season. Coastal turbid water may have shallow photic depth; clear oligotrophic water can have deeper light penetration. Visual underwater color should be derived from optical properties, not only depth tint.

### 3.3 Temperature, pressure and density

Temperature influences metabolism, reaction rates, gas solubility and stratification. Pressure increases with depth and affects organism physiology, gas behavior and material properties. Density depends on temperature, salinity and pressure. For most broad gameplay, use depth-dependent pressure and water temperature profiles with regionally varying stratification.

Do not assign a single temperature to an entire ocean region if it spans a large depth range. At minimum distinguish surface, thermocline and deep-water state where biologically relevant.

## 4. Marine biogeochemistry

### 4.1 Carbonate system and ocean acidification

Dissolved inorganic carbon (DIC) exists as CO2(aq), bicarbonate and carbonate ions. Their relative proportions depend on pH, temperature, salinity, pressure and alkalinity. Adding CO2 shifts carbonate chemistry and reduces carbonate-ion availability, affecting calcifying organisms and carbonate saturation.

A complete carbonate chemistry solver may be too expensive for every region. A reduced-order model can track DIC, total alkalinity, temperature, salinity and a derived pH/carbonate saturation proxy. This is preferable to treating pH as an independent arbitrary slider.

Ocean acidification is not simply “the ocean becomes acidic”; seawater generally remains alkaline, but pH and carbonate ion availability decline. Organism impacts vary by species, life stage, local adaptation and other stressors. The architecture should represent exposure and sensitivity rather than universal mortality.

Compound extremes matter. A 2026 observation-based analysis of 1982–2024 found surface ocean acidification extremes and marine heatwaves co-occur roughly four times more often than chance in low- to mid-latitude regions, with strong seasonal and ENSO-related variability. This supports explicit compound-event logic rather than independent hazard rolls. [Source: Recent History of Surface Ocean Acidification Extremes (2026)](https://doi.org/10.1029/2025AV002112).

### 4.2 Carbon pumps

The ocean carbon system includes several coupled pumps:
- **Solubility pump:** CO2 dissolves more readily in colder water; circulation transports dissolved carbon.
- **Biological pump:** photosynthesis fixes carbon; sinking particles and migrating organisms transport carbon to depth.
- **Carbonate counter-pump:** calcification and dissolution alter carbonate chemistry and particle export.
- **Microbial loop:** microbes consume dissolved organic matter and recycle carbon and nutrients.
- **Coastal blue-carbon burial:** mangroves, salt marshes and seagrasses trap and bury organic carbon in sediments, with lateral export and remineralization.

The biological pump is not equivalent to permanent sequestration. Much sinking carbon is remineralized in the water column; only a fraction reaches long-term sediment storage or deep reservoirs. Track production, export, remineralization and burial separately.

### 4.3 Nitrogen cycle

Marine nitrogen transformations include nitrogen fixation, assimilation, remineralization, nitrification, denitrification and anammox. Oxygen conditions, organic matter supply, temperature and nutrient availability determine pathway rates. Nitrogen fixation introduces biologically available nitrogen into ecosystems; denitrification and anammox remove fixed nitrogen as gas.

A coarse model can track dissolved inorganic nitrogen, organic nitrogen, microbial biomass and a nitrogen-fixation capacity proxy. Avoid assuming all phytoplankton can fix nitrogen or that fixation occurs equally under all nutrient conditions.

### 4.4 Phosphorus and silica

Phosphorus is essential for ATP, nucleic acids and membranes. It enters marine systems through rivers, sediment exchange, dust and upwelling. Silica is important for diatom frustules and can influence plankton community composition. Both nutrients have distinct supply and recycling pathways.

Diatoms can become silica-limited even when nitrogen and phosphorus remain available. A multi-nutrient model should distinguish at least nitrogen, phosphorus and silica at regional fidelity if plankton functional groups are represented.

### 4.5 Oxygen and deoxygenation

Oxygen enters through air–sea exchange, photosynthesis and ventilation. It is consumed by respiration, decomposition, nitrification and chemical oxidation. Oxygen minimum zones occur where oxygen supply is weak relative to demand and ventilation. Their extent and intensity depend on circulation, stratification, productivity and water-mass age.

The model should use oxygen mass and water volume, not concentration alone. Upwelling may bring low-oxygen water toward coasts; eutrophication can increase oxygen demand; warming reduces oxygen solubility and can accelerate metabolic demand. Hypoxia can compress habitat and alter nitrogen and sulfur cycles.

### 4.6 Sulfur, methane and trace chemistry

Marine sediments and anoxic water can support sulfate reduction and sulfide production. Methane can be produced in sediments and consumed by anaerobic or aerobic oxidation pathways. Hydrothermal systems add reduced compounds and metals. These processes support specialized microbial ecosystems and can influence toxicity and oxygen demand.

A reduced model should only activate methane/sulfide hazards where substrate, redox and geology justify them. Avoid turning every deep or muddy region into a toxic vent.

### 4.7 Particulate organic matter and marine snow

Phytoplankton, fecal pellets, mucus, carcasses and aggregates form sinking particles known as marine snow. Particle size, density, stickiness, microbial colonization and sinking speed affect carbon export. Zooplankton and fish also transport carbon vertically through diel migration, feeding and excretion.

A simplified particle-flux model can use surface production, export fraction, sinking velocity class, remineralization and deep burial. This gives the deep ocean an ecological connection to surface production without tracking every particle.

## 5. Marine primary producers and microbial ecosystems

### 5.1 Phytoplankton functional groups

Phytoplankton include diatoms, dinoflagellates, coccolithophores, cyanobacteria and many other groups. They differ in size, nutrient requirements, silica use, buoyancy, calcification, nitrogen fixation and grazing vulnerability.

Use functional groups rather than species-level simulation at regional scale. Growth should depend on:
- Light and mixed-layer depth.
- Temperature.
- Nitrogen, phosphorus and silica.
- Iron and other trace nutrients where relevant.
- Turbulence and nutrient delivery.
- Grazing and viral lysis.
- Sinking and aggregation.

### 5.2 Harmful algal blooms

Harmful blooms can involve toxin-producing taxa, oxygen depletion, fish gill damage or ecosystem disruption. Bloom formation depends on nutrient ratios, temperature, stratification, circulation, grazing, species traits and life-cycle stages. Not all blooms are toxic, and not all high chlorophyll events are harmful.

A game model should represent bloom potential and consequences through functional groups and explicit toxin-producing profiles. Avoid a universal “red tide” switch tied to warm weather.

### 5.3 Marine microbial communities

Bacteria, archaea, viruses and microbial eukaryotes mediate primary production, decomposition, nutrient recycling, host symbiosis and disease. Marine microbes shape ocean biogeochemistry and ecosystem health. A 2026 synthesis highlights that warming, marine heatwaves, acidification, deoxygenation, eutrophication and pollution reshape microbial communities and their functions across marine habitats. [Source: Global change reshapes marine microbial communities (2026)](https://doi.org/10.1038/s41579-026-01390-z).

Seedrift should use microbial functional guilds (decomposers, nitrifiers, denitrifiers, sulfur cyclers, methanotrophs, symbionts and pathogens) with substrate and environmental dependencies. This is more meaningful and cheaper than simulating arbitrary microbial species counts.

### 5.4 Macroalgae and kelp forests

Kelp and other macroalgae create three-dimensional habitat, damp waves, cycle nutrients, support food webs and contribute organic carbon to coastal and deep-sea systems. Their distribution depends on substrate, light, temperature, nutrients, grazing, wave exposure and disturbance. Marine heatwaves and herbivore outbreaks can cause kelp loss, while recovery depends on propagules, substrate and grazer pressure.

A kelp forest should be modeled as a habitat-forming producer with canopy structure, holdfast substrate needs, seasonal growth and detrital export—not simply as tall decorative plants.

### 5.5 Seagrasses

Seagrasses are flowering plants adapted to marine environments. They require suitable light, substrate, salinity and hydrodynamic conditions. Meadows stabilize sediments, reduce resuspension, provide nursery habitat, support grazers and store blue carbon. Turbidity, eutrophication, dredging, anchoring, heat stress and disease can reduce meadow extent.

Seagrass carbon storage depends on sediment burial and hydrodynamic setting, not only plant biomass. The 2026 coastal blue-carbon research emphasizes that hydrodynamics contributes materially to carbon accumulation and that its effect differs among mangroves, marshes and seagrasses. [Source: Modulating mechanisms of marine hydrodynamics on global coastal carbon burial (2026)](https://doi.org/10.1038/s41467-026-75374-1).

## 6. Coral reefs and carbonate ecosystems

### 6.1 Reef construction

Reef-building corals host photosynthetic symbionts and build calcium carbonate skeletons. Reef frameworks also involve coralline algae and other calcifiers. Reef accretion is balanced against bioerosion, dissolution, physical breakage and sediment export.

A reef's structure depends on:
- Coral cover and growth form.
- Calcification and carbonate production.
- Coralline algae and other calcifiers.
- Grazing and bioerosion.
- Storm breakage and wave exposure.
- Water quality, light and sedimentation.
- Temperature, pH and carbonate saturation.
- Recruitment and larval connectivity.

A 2026 review concludes that warming and acidification reduce net reef carbonate production, with heat-driven coral cover loss a major determinant of future reef structural persistence. [Source: Persistence of coral reef structures into the twenty-first century (2026)](https://doi.org/10.1038/s43017-026-00764-4).

### 6.2 Coral holobionts and symbiosis

A coral is a host associated with Symbiodiniaceae algae and diverse bacteria, archaea, viruses and other microorganisms. These partnerships influence nutrition, stress response, disease and resilience. Coral bleaching involves loss or dysfunction of symbionts and/or their pigments, often associated with heat stress and light.

Thermal tolerance varies among coral species, populations, symbionts and local environmental histories. Do not treat all coral species as having identical thresholds. A simplified model can store thermal tolerance, symbiont functional state, bleaching stress and recovery capacity.

### 6.3 Reef food webs and ecological function

Herbivorous fish and invertebrates control macroalgae; predators regulate food webs; corals and structural complexity provide shelter; sponges, microbes and detritivores process organic matter. Loss of grazers can allow algae to overgrow corals, while structural erosion reduces habitat complexity and fish diversity.

A reef regime shift from coral-dominated to macroalgae-dominated habitat should arise from interacting disturbances and feedbacks: heat stress, recruitment failure, herbivore depletion, pollution, disease and structural erosion. It should not be a random biome conversion.

### 6.4 Disturbance and recovery

Reefs experience cyclones, waves, thermal bleaching, disease, predation outbreaks, sedimentation and pollution. Recovery depends on surviving broodstock, larval supply, connectivity, herbivory, water quality, substrate stability and the time between disturbances.

The 2026 IUCN global assessment classifies 96% of assessed shallow-water coral reef ecosystems as Critically Endangered in its ecosystem-risk framework. This is a risk classification, not a statement that 96% of reefs have already collapsed. It underscores the need to represent cumulative stress and recovery windows rather than a single coral health variable. [Source: IUCN Red List of Coral Reef Ecosystems (2026)](https://iucn.org/press-release/202610/virtually-all-coral-reef-ecosystems-face-high-risk-collapse-50-years-iucn-red).

## 7. Coastal ecosystems and blue carbon

### 7.1 Mangroves

Mangroves are salt-tolerant woody plants occupying tropical and subtropical intertidal zones. Their distribution depends on temperature, tidal range, salinity, sediment supply, freshwater input, wave exposure, geomorphology and propagule dispersal. They trap sediment, stabilize shorelines, create habitat, attenuate waves and store carbon in biomass and waterlogged soils.

Mangrove migration under sea-level rise depends on sediment accretion and whether landward migration is possible. Coastal hardening can create a squeeze between rising sea level and fixed infrastructure. Mangrove carbon storage is not a universal fixed value; geomorphology, hydrology, sediment and vegetation composition matter.

### 7.2 Salt marshes and tidal flats

Salt marsh plants occupy intertidal elevations determined by inundation, salinity, sediment and drainage. Marshes trap fine sediment and organic matter, support nursery habitat and can accrete vertically as sea level rises. Tidal flats support benthic invertebrates, shorebirds and sediment exchange.

Marsh carbon burial depends on plant productivity, sediment deposition, erosion, tidal export and decomposition. A 2026 global coastal-carbon study indicates that hydrodynamic controls differ across vegetated coastal habitats, so marsh, mangrove and seagrass carbon models should not share one identical parameterization.

### 7.3 Seagrass meadows and blue carbon

Seagrass meadows trap particles, slow near-bed flow, stabilize sediment and support diverse organisms. Their carbon stores include plant biomass and sediment organic matter. Disturbance can release stored sediment carbon through erosion and resuspension. Recovery is limited by light, water quality, seed/propagule availability and sediment stability.

### 7.4 Coastal carbon accounting

Blue carbon should be accounted as:
- Plant production and biomass accumulation.
- Organic matter inputs from local and external sources.
- Sediment trapping and burial.
- Lateral export in dissolved and particulate form.
- Decomposition and greenhouse gas emissions.
- Erosion and remobilization of legacy carbon.

Hydrodynamics determines whether carbon is buried, exported or remineralized. A 2026 study found hydrodynamic variables explain a meaningful fraction of coastal carbon accumulation variability across mangroves, marshes and seagrasses, with differing wave and tidal effects among habitat types. [Source: Nature Communications coastal carbon study (2026)](https://www.nature.com/articles/s41467-026-75374-1).

### 7.5 Coastal habitat mosaics

Coasts often contain connected mosaics: mangrove fringe, tidal creek, seagrass meadow, reef crest, lagoon, sandy beach, rocky shore and offshore shelf. These habitats exchange larvae, nutrients, sediment, organic matter and mobile animals. A species may use mangroves as juvenile refuge, seagrass as feeding ground and reef as adult habitat.

Seedrift should represent these mosaics as connected habitat patches, not mutually exclusive single-biome cells. Patch adjacency, depth, tidal exposure and current pathways determine connectivity.

## 8. Marine benthic habitats and deep sea

### 8.1 Seafloor substrate

Marine benthic habitat depends on substrate: mud, sand, gravel, cobble, bedrock, coral rubble, carbonate framework, volcanic rock and hydrothermal deposits. Substrate affects burrowing, attachment, feeding, settlement and habitat complexity. Sediment accumulation and resuspension can bury or expose organisms.

### 8.2 Continental margins and submarine canyons

Submarine canyons funnel sediment, organic matter and water downslope. They can create localized productivity and habitat diversity. Turbidity currents and mass wasting move large sediment volumes and reshape margins. These systems link coastal production to deep-sea food webs.

### 8.3 Abyssal plains and deep-sea food supply

Abyssal ecosystems often rely on sinking organic matter from surface waters, though food supply varies with productivity and particle transport. Organisms may be adapted to low food availability, slow growth and high pressure. Carrion falls and episodic pulses can create localized resource hotspots.

### 8.4 Hydrothermal vents and cold seeps

Hydrothermal vents occur where seawater circulates through hot crust and emerges enriched in reduced chemicals and metals. Cold seeps release methane, sulfide and other reduced compounds from sediments. Chemosynthetic microbes use chemical energy to fix carbon and support specialized food webs.

These habitats are geologically constrained and rare. They should be tied to tectonic ridges, volcanic activity, faults, fluid pathways and sedimentary basins, not placed randomly across the abyss.

### 8.5 Deep-sea corals and sponges

Deep-sea corals and sponges create habitat structure in dark environments without depending on photosynthetic symbionts in the same way as many shallow tropical corals. They can be vulnerable to trawling, sedimentation, warming and deoxygenation. Their growth and recovery may be slow.

## 9. Marine food webs, movement and life histories

### 9.1 Zooplankton and vertical migration

Zooplankton graze phytoplankton and microbes and transfer energy to fish and larger predators. Many taxa perform diel vertical migration, feeding near the surface at night and descending during the day. This moves carbon and nutrients vertically and affects predator interactions.

### 9.2 Fish and pelagic food webs

Fish occupy habitats based on temperature, oxygen, prey, depth, current, structure and life stage. Pelagic fish may school and migrate over large distances; reef fish often depend on habitat complexity and settlement sites; demersal fish associate with seafloor substrate. Movement should follow dynamic environmental constraints rather than fixed biome polygons.

### 9.3 Marine mammals, turtles and seabirds

Marine mammals, turtles and seabirds connect ocean habitats over large distances. They migrate, dive, forage and reproduce in different habitats. Their life histories depend on prey distribution, temperature, sea ice, currents, nesting beaches and disturbance. They can also transfer nutrients between ocean and land through guano, carcasses and nesting activity.

### 9.4 Larval dispersal and connectivity

Many marine organisms have planktonic larvae. Currents, eddies, temperature and larval duration determine dispersal and recruitment. Connectivity can be directional and asymmetric: a reef may export larvae to another reef but receive few in return. A graph of habitat patches with current-weighted dispersal probabilities can represent this.

### 9.5 Trophic cascades and regime shifts

Predator removal, herbivore loss, disease or habitat degradation can alter trophic structure. Kelp-to-urchin barrens and coral-to-macroalgae transitions are examples of alternative states. Model food-web effects through functional groups and interaction strengths, with thresholds and recovery lags.

## 10. Marine disease, symbiosis and ecological health

Marine organisms host complex microbial communities. Disease risk depends on host condition, pathogen exposure, temperature, water quality, stress and transmission pathways. Coral disease, shellfish pathogens, fish parasites and harmful algal toxins should not be reduced to one universal infection variable.

The recent synthesis on global change and marine microbial communities emphasizes that microbiomes are active drivers of ecosystem function and host health, not merely passive passengers. For Seedrift, microbial state should influence decomposition, nutrient transformations, host symbiosis and disease susceptibility, with explicit confidence tiers for causal mechanisms.

## 11. Coastal geomorphology and sediment dynamics

### 11.1 Shoreline types

Coasts include sandy beaches, rocky shores, cliffs, barrier islands, deltas, estuaries, fjords, coral atolls, mangrove coasts, salt marshes and volcanic shorelines. Their form depends on tectonics, sea-level history, sediment supply, wave climate, tides, currents, vegetation and geology.

### 11.2 Beach and dune dynamics

Waves move sand alongshore and cross-shore. Longshore drift transports sediment along the coast; storms can erode beaches and dunes, while calmer periods allow recovery. Dunes act as sediment reservoirs and natural barriers. Vegetation traps sand and stabilizes dunes, but disturbance can increase erosion.

### 11.3 Cliff erosion and mass wasting

Wave attack erodes cliff toes; weathering, fractures, groundwater and gravity influence failure. Landslides and rockfalls can supply sediment to beaches and submarine slopes. Coastal erosion should be a threshold-driven geomorphic process, not a constant uniform shoreline retreat.

### 11.4 Delta dynamics

Deltas form where river sediment delivery exceeds the capacity of waves, tides and currents to redistribute it. Delta lobes prograde, subside, avulse and erode. Sea-level rise, dams, sediment trapping, subsidence and storms influence delta stability. Freshwater, brackish and marine habitats shift with distributary channels and salinity intrusion.

### 11.5 Sea-level change

Relative sea level reflects global mean sea level, local vertical land motion, glacial isostatic adjustment, tectonics, subsidence and ocean dynamics. Coastal impact depends on relative sea-level change, sediment accretion, geomorphology and habitat migration space. Do not apply one uniform sea-level rise to every coast if tectonic and local vertical motion are represented.

## 12. Marine climate hazards and compound extremes

### 12.1 Marine heatwaves

Marine heatwaves are prolonged periods of unusually warm ocean temperature relative to a local baseline. They can cause coral bleaching, kelp loss, altered plankton composition, fish migration, disease and changes in air–sea carbon exchange. Event impact depends on intensity, duration, frequency, depth, season and organism thermal history.

A 2026 analysis projects that marine heatwave conditions may emerge as a persistent feature across large tropical ocean areas in coming decades, with regional differences and uncertainty. [Source: Imminent Emergence of Permanent Surface Marine Heatwave States (2026)](https://doi.org/10.1029/2026EF008642).

### 12.2 Compound heat, acidification and low oxygen

Stressors can co-occur and amplify impacts. Surface heat and acidification extremes may coincide; subsurface waters can experience heat, low oxygen and high acidity together. Organism response depends on exposure across the water column and life stage.

A 2025 study mapping compound heatwave, low-oxygen and acidification extremes found these events occur across surface and subsurface layers, with different regional patterns. This supports depth-resolved exposure where needed, not just sea-surface temperature hazards. [Source: Surface and Subsurface Compound Marine Heatwave and Biogeochemical Extremes (2025)](https://doi.org/10.1029/2025GB008514).

### 12.3 ENSO and climate variability

El Niño–Southern Oscillation changes tropical Pacific winds, sea-surface temperatures, rainfall, upwelling and marine productivity. Other climate modes influence regional circulation and coastal conditions. Seedrift should represent climate teleconnections as coherent regional forcing anomalies rather than independent random weather events.

### 12.4 Cyclones, storm surge and coastal flooding

Tropical cyclones generate extreme winds, waves, surge, rainfall and river discharge. Their coastal impact is shaped by track, speed, size, tide phase, bathymetry, coastal shape and ecosystem barriers. Coral breakage, mangrove damage, dune erosion and sediment redistribution can occur simultaneously.

### 12.5 Tsunamis

Tsunamis are long-wavelength waves generated by rapid displacement of water, commonly from undersea earthquakes, landslides or volcanic events. Their behavior differs from storm surge and ordinary wind waves. A tsunami module should only be introduced if gameplay requires it, and must be tied to a credible geophysical source and coastal bathymetry.

## 13. Quantitative model families and appropriate fidelity

| Process | Model family | Seedrift use | Limitation |
|---|---|---|---|
| Ocean circulation | Primitive equations, shallow-water, geostrophic approximations | Basin-scale flow templates and regional current networks | Full 3D circulation is expensive |
| Tides | Harmonic constituents, barotropic tide models | Regional tide phase/amplitude and intertidal timing | Local resonance and friction are complex |
| Waves | Spectral wave models, fetch-limited growth, nearshore transformation | Wave climate and coastal exposure | Detailed breaking and diffraction are local |
| Stratification | Mixed-layer and one-dimensional column models | Surface/deep temperature and oxygen exchange | Submesoscale mixing omitted |
| Upwelling | Ekman transport and regional divergence models | Nutrient supply and cool-water events | Depends on wind, coastline and bathymetry |
| Carbonate chemistry | Equilibrium carbonate-system solvers | DIC/alkalinity-derived pH and saturation proxy | Full speciation may be too costly |
| Nutrient cycling | NPZD and multi-element ecosystem models | Functional-group production and nutrient limitation | Species traits and food webs are simplified |
| Carbon export | Particle flux and remineralization models | Biological pump and deep carbon transfer | Particle aggregation is complex |
| Oxygen | Advection–reaction–ventilation budgets | Hypoxia and oxygen minimum zones | Fine-scale redox heterogeneity |
| Reef dynamics | Carbonate budgets, demographic models | Accretion, erosion, bleaching and recovery | Taxonomic diversity and microhabitats |
| Blue carbon | Ecosystem pool and sediment burial models | Mangrove, marsh and seagrass carbon | Lateral export and hydrodynamics matter |
| Coastal change | Sediment budget, shoreline evolution and wave runup | Erosion, deposition and habitat migration | Human structures and local geology complicate |

### 13.1 Reduced-order ocean circulation

A regional current graph can encode connectivity and travel direction. Current magnitude can respond to wind stress, basin geometry, density gradients, tides and regional anomalies. Water and tracers move between nodes with bounded exchange rates. This is not a substitute for a scientific ocean circulation model, but it preserves transport and ecological connectivity.

### 13.2 NPZD and functional-group ecosystem models

A simple NPZD model tracks nutrients (N), phytoplankton (P), zooplankton (Z) and detritus (D). More useful Seedrift variants can include multiple nutrients, phytoplankton groups, microbial pools and sinking particles. Growth, grazing, mortality, remineralization and sinking must conserve elemental mass.

### 13.3 Carbonate chemistry

If carbonate-system realism is required, use a vetted carbonate chemistry library or precomputed response surfaces based on temperature, salinity, DIC and alkalinity. Do not derive pH from CO2 alone. A lower-fidelity model can store an acidity-stress proxy but should clearly label it as an approximation.

### 13.4 Reef carbonate budgets

A reef state can track carbonate production by corals and calcifying algae, bioerosion by fish and invertebrates, dissolution, physical breakage and sediment export. Net reef accretion occurs only when production exceeds erosion and loss. This directly connects reef ecology to terrain and habitat structure.

### 13.5 Coastal sediment budgets

Track sediment inputs from rivers, cliff erosion and offshore sources; transport by waves, tides and currents; deposition in beaches, deltas, marshes and reefs; and export to deep water. A shoreline should change only when the accumulated budget and threshold conditions justify a geomorphic update.

## 14. Proposed Seedrift architecture: marine subsystem

This section proposes future architecture and does not describe verified existing code.

### 14.1 Ownership boundaries

- **AtmosphereController:** wind, air temperature, precipitation and atmospheric forcing. It does not own ocean temperature or currents.
- **Freshwater/hydrology authority:** rivers, groundwater and inland water until discharge crosses the estuary/coastal boundary.
- **Marine hydrodynamics authority:** ocean water stores, currents, tides, sea level, temperature, salinity, stratification and water exchange.
- **Marine biogeochemistry:** DIC, alkalinity, nutrients, oxygen, organic matter, methane/sulfur pathways and sediment chemistry.
- **Geology:** bathymetry priors, seafloor substrate, tectonic context, hydrothermal source locations and coastal rock properties.
- **Coastal geomorphology:** shoreline sediment budgets, beach/dune/delta changes and reef framework accretion/erosion.
- **Vegetation and marine primary producers:** seagrass, mangrove, salt-marsh, kelp and macroalgal biomass; request resources from marine stores.
- **Fauna:** marine organisms, movement, trophic interactions, migration and life history.
- **Rendering:** water surfaces, waves, foam, underwater optics, reef geometry and coastal visuals; never owns mass or ecological state.

Avoid creating a second independent water ledger for the marine system that overlaps hydrology. The estuary interface should transfer river discharge, dissolved and particulate loads and sediment into marine stores exactly once.

### 14.2 Proposed records

**Ocean basin**
- Basin ID, geometry and connected basins.
- Mean depth and bathymetric provinces.
- Dominant currents and gyre circulation.
- Water-mass classes and deep ventilation.
- Sea-level baseline and climate regime.

**Marine region**
- Region ID, depth band and coastal/open-ocean classification.
- Temperature, salinity, density and mixed-layer depth.
- Current vector/graph edges and exchange rates.
- Tidal amplitude/phase and wave climate.
- Oxygen, DIC, alkalinity, pH proxy and nutrients.
- Primary producer, zooplankton and detritus pools.
- Sediment and benthic habitat classes.
- Marine heatwave and compound-event memory.

**Coastal habitat patch**
- Habitat type and patch geometry.
- Elevation/depth and tidal exposure.
- Salinity, temperature, turbidity and wave exposure.
- Substrate, sediment budget and connectivity.
- Vegetation/coral/kelp/seagrass state.
- Nursery, feeding, refuge and spawning functions.
- Carbon storage and disturbance history.

**Reef patch**
- Coral functional groups and cover.
- Symbiont/bleaching state and thermal tolerance.
- Calcification and carbonate production.
- Herbivores, macroalgae and bioeroders.
- Structural complexity and carbonate budget.
- Recruitment, larval connectivity and disease pressure.

**Blue-carbon patch**
- Mangrove/marsh/seagrass functional biomass.
- Soil/sediment carbon pools.
- Inundation and salinity regime.
- Sediment deposition/erosion.
- Lateral carbon export and greenhouse gas flux.
- Migration space and sea-level exposure.

### 14.3 Proposed interfaces

Illustrative contracts (not existing APIs):
- `sample_marine_region(position, depth)`
- `get_current_vector(position, depth, time)`
- `get_tide_state(coastal_region, time)`
- `get_wave_climate(coastal_region)`
- `transfer_river_discharge(estuary_id, water_volume, tracer_loads)`
- `exchange_air_sea_flux(region_id, gas, flux)`
- `request_marine_nutrient_uptake(organism_id, nutrient, demand)`
- `submit_marine_particle_flux(source, destination, carbon, nutrients)`
- `register_marine_habitat_patch(patch_id, habitat_type)`
- `query_larval_connectivity(source_patch, destination_patch, season)`
- `submit_coastal_sediment_flux(source, destination, mass)`
- `sample_reef_state(patch_id)`

The marine authority validates transfers, bounds them by source availability and commits them deterministically. Organisms receive actual transferred quantities rather than assumed fulfillment.

### 14.4 Coupling sequence

A proposed regional step:
1. Read atmospheric wind, heat and freshwater forcing.
2. Read river/estuary inflows and sediment/nutrient loads.
3. Update sea-surface heat and freshwater balance.
4. Update stratification, mixing, currents and water-mass exchange.
5. Apply tides and wave-driven coastal exchange at appropriate fidelity.
6. Transport dissolved gases, nutrients, organic matter and sediment.
7. Apply primary production, grazing, mortality and remineralization.
8. Update oxygen and carbonate chemistry.
9. Apply benthic, reef and blue-carbon transformations.
10. Update habitat suitability, organism movement and life histories.
11. Apply coastal erosion/deposition and reef carbonate-budget changes.
12. Persist snapshots and publish samples to rendering/gameplay.

Different processes need different substeps. Fast waves/tides, daily plankton dynamics, seasonal migration and decadal geomorphology should not all run at the same cadence. Use operator splitting or bounded multi-rate updates while preserving mass and deterministic order.

## 15. Conservation ledgers

### 15.1 Water and salt

For each marine control volume:

[
\Delta V = Q_{river}+Q_{in}+P-E-Q_{out}
]

where river inflow, ocean exchange, precipitation, evaporation and outflow are explicit. Salt is transported with water, but precipitation and evaporation change salinity differently: evaporation removes water but leaves salt; precipitation adds freshwater. Salinity must be derived from water and salt mass, not directly incremented as an unconstrained scalar.

### 15.2 Heat

[
\Delta H = H_{air-sea}+H_{advective}+H_{mixing}+H_{solar}
]

Heat transport must respond to currents and mixing. Vertical mixing redistributes heat; it does not create it. Surface radiation and air–sea fluxes are external boundary terms.

### 15.3 Carbon and nutrients

Track carbon through dissolved inorganic, dissolved organic, particulate organic, living biomass, sediment and gas pools. Nitrogen, phosphorus and silica require separate element ledgers. Photosynthesis transfers inorganic carbon to organic biomass; grazing transfers biomass; respiration and remineralization return carbon; sinking exports it vertically; burial removes it from active pools; gas exchange transfers carbon across the air–sea boundary.

### 15.4 Oxygen

Oxygen supply includes gas exchange, photosynthesis and advective inflow. Demand includes respiration, decomposition, nitrification and chemical oxidation. Concentration changes when water volume changes; mass must remain conserved across mixing and transport. Anoxia should activate alternative microbial pathways rather than allowing negative oxygen.

### 15.5 Sediment and carbonate

Sediment includes mineral particles, organic particles and biogenic carbonate. Reef carbonate production and bioerosion must be separately accounted. A coral skeleton cannot be simultaneously counted as living reef framework, mobile rubble and exported sediment.

## 16. Fidelity tiers and region streaming

**Tier 0 — planetary prior**
- Ocean basins, major currents, depth provinces, broad productivity and coastal habitat potential.
- Seasonal temperature and sea-level regimes.
- No resolved local wave/tide physics.

**Tier 1 — regional marine ecology**
- Regional current graph, temperature/salinity, mixed-layer and nutrient/oxygen pools.
- Functional-group plankton and productivity.
- Coastal habitat patches and sediment/blue-carbon summaries.
- Seasonal migration and disturbance memory.

**Tier 2 — local interactive coast/ocean**
- Local current, depth, temperature, turbidity, oxygen and salinity samples.
- Tides, wave exposure and shoreline inundation.
- Reef, kelp, seagrass, mangrove and benthic habitat interactions.
- Local fauna and player interactions.

**Tier 3 — event/high-detail**
- Surf zones, storms, reef bleaching, spawning aggregations, hydrothermal vents or deep-sea encounters.
- Higher-frequency waves/currents and local sediment movement.
- High-detail organisms only in the relevant active region.

Dormant regions should persist aggregate water, heat, salt, nutrient, oxygen, carbon, sediment and habitat states. On reactivation, advance using bounded coarse steps and event summaries, not a full replay of every missed fluid timestep.

## 17. Integration with existing Seedrift systems

Known foundations include seeded planetary climate/moisture/elevation/biome sampling, a deterministic regional simulation, regional ecological/hydrological state, simplified atmospheric gas and cloud-water behavior, and persistent snapshots. These do not establish that ocean circulation, tides, marine chemistry, reefs or marine food webs are implemented.

### 17.1 Freshwater and estuaries

The freshwater document proposes watershed, groundwater, river, lake and wetland stores. The marine boundary should accept river discharge and its dissolved/particulate loads. Estuaries require mixing, tidal exchange, salinity gradients, sediment trapping and habitat transitions. Water and material must not be double-counted between the freshwater and marine authorities.

### 17.2 Atmosphere and climate

The current atmosphere is a regional approximation. Marine heat, evaporation, wind stress and gas exchange should be future explicit couplings. Do not claim global climate feedbacks from regional wind or cloud simulation alone.

### 17.3 Geology and terrain

Bathymetry, seafloor lithology, ridges, trenches, seamounts, continental shelves and coastal geology determine marine habitats and circulation. Tectonic activity can create hydrothermal systems and alter basins. Marine sediment budgets can feed coastal terrain updates through controlled geomorphology interfaces.

### 17.4 Soil and terrestrial ecosystems

Rivers deliver dissolved and particulate organic matter, nutrients and sediment to coastal waters. Mangroves, marshes and seagrasses connect terrestrial runoff and marine production. Terrestrial vegetation alters runoff, erosion and nutrient delivery, which can influence coastal eutrophication and turbidity.

### 17.5 Fauna, migration and acoustics

Marine organisms require depth-resolved habitat samples, salinity, temperature, oxygen, current and substrate. Migration can be graph-based with current-weighted connectivity. Underwater acoustics is a separate physical medium from the current airborne acoustic system; it needs frequency-dependent absorption, scattering, boundary effects and depth-dependent propagation if introduced.

### 17.6 Rendering and streaming

Ocean surface, waves, underwater color, caustics, foam and reef visuals should read from authoritative state. Visual LOD must not create or destroy water, sediment or habitat. Collision and terrain residency should remain independent of water visual detail.

## 18. Gameplay and environmental storytelling

Marine systems can produce gameplay through causal environmental changes:
- Upwelling creates seasonal productivity hotspots and shifting animal aggregations.
- Marine heatwaves trigger bleaching, kelp stress and migration.
- Tides expose intertidal resources and alter passage through coastal terrain.
- Storm surge reshapes beaches and floods low-lying habitats.
- Reef complexity creates shelter and navigational structure.
- Turbidity changes visibility and predator/prey behavior.
- Low oxygen compresses habitat and displaces organisms.
- Salinity intrusion changes estuary and groundwater-dependent coastal habitat.
- River plumes carry nutrients and sediment, creating dynamic coastal gradients.
- Deep-sea vents create rare chemosynthetic ecosystems tied to geology.
- Larval dispersal links distant habitat patches and creates recovery pathways.
- Coastal carbon stores preserve ecological history and can be released by erosion.

Player actions such as harvesting, anchoring, pollution, habitat disturbance or construction should create explicit sources, sinks or habitat damage with persistent consequences. Do not let a player interaction directly mutate arbitrary simulation state without a traceable transfer or event.

## 19. Calibration and observation data families

No calibration is claimed in this research document. Future implementation could draw on:
- NOAA and other national oceanographic temperature, salinity, current, tide and wave observations.
- Argo profiling floats for temperature, salinity and oxygen structure.
- Satellite sea-surface temperature, ocean color, sea level and ocean productivity.
- OceanSODA and other carbonate chemistry products.
- Global ocean biogeochemistry and dissolved oxygen datasets.
- World Ocean Atlas climatologies.
- Global ocean bathymetry and seafloor geology.
- Reef monitoring, coral cover, bleaching and carbonate budget datasets.
- Mangrove, salt-marsh and seagrass extent, biomass and sediment-carbon datasets.
- Coastal wave, tide, shoreline change and sediment observations.
- Fish occurrence, trait, migration and larval connectivity datasets.
- Plankton, microbial and harmful algal bloom monitoring.

Use regional distributions and seasonal climatologies, not one universal ocean parameter set. Calibration should distinguish measurement uncertainty, model structural uncertainty and natural variability.

## 20. Common modeling failures

1. Treating the ocean as a uniform water plane.
2. Using one current vector for all depths and seasons.
3. Ignoring salinity and freshwater fluxes in density and stratification.
4. Treating tides, waves and storm surge as the same phenomenon.
5. Equating upwelling with unconditional ecological benefit.
6. Treating surface temperature as the entire water-column temperature.
7. Modeling pH independently of DIC and alkalinity.
8. Treating all primary producers as one biomass pool.
9. Assuming all algal blooms are toxic.
10. Treating all reefs as identical coral species and fixed temperature thresholds.
11. Modeling coral health without carbonate production and erosion.
12. Treating blue carbon as biomass alone while ignoring sediment and lateral export.
13. Making deep ocean ecosystems depend directly on sunlight.
14. Ignoring marine snow and vertical carbon transfer.
15. Treating all ocean waters as oxygenated.
16. Ignoring current-driven larval connectivity and migration.
17. Treating coastal habitats as mutually exclusive biomes rather than mosaics.
18. Using a single carbon sink coefficient for mangrove, marsh and seagrass.
19. Allowing freshwater and marine systems to duplicate estuary water and nutrient loads.
20. Updating every process at the same timestep.
21. Simulating global fluid dynamics when a reduced-order model meets the gameplay requirement.
22. Changing shoreline geometry from visual wave animation rather than sediment budgets.
23. Treating marine heatwaves, acidification and hypoxia as independent random hazards.
24. Claiming ecological simulation from decorative underwater visuals.

## 21. Research-led implementation staging

**Stage A — ocean domain and boundary ownership**
- Map the freshwater–estuary–marine interface.
- Define water, salt and heat ledgers.
- Establish marine region and depth-band records.

**Stage B — basin circulation and regional state**
- Add ocean-basin topology and current pathways.
- Add temperature, salinity, mixed-layer depth and water-mass classes.
- Add regional transport of water and tracers.

**Stage C — coastal forcing**
- Add tide and wave climate.
- Add estuary mixing, river plume and coastal inundation.
- Add basic sediment transport and shoreline budgets.

**Stage D — marine biogeochemistry**
- Add nutrient, oxygen, DIC and alkalinity pools.
- Add phytoplankton functional groups and detritus.
- Add carbon export and remineralization.

**Stage E — coastal and benthic habitats**
- Add mangrove, marsh, seagrass, kelp and reef patches.
- Add habitat-specific hydrology, sediment and carbon.
- Add reef carbonate budget and disturbance recovery.

**Stage F — marine food webs and connectivity**
- Add zooplankton, fish, benthic invertebrates and mobile predators.
- Add larval dispersal and seasonal migration.
- Add trophic cascades and habitat-dependent life histories.

**Stage G — deep ocean and advanced coupling**
- Add deep ventilation, oxygen minimum zones, marine snow and chemosynthesis.
- Add hydrothermal vents and cold seeps where geology supports them.
- Add underwater acoustics and detailed carbonate chemistry only if gameplay justifies them.

This sequence is dependency-aware. It does not imply that every stage must be implemented immediately.

## 22. Research conclusions

The ocean is a planetary transport system and a living network. Circulation moves heat and nutrients; stratification controls vertical exchange; upwelling supports production but can also deliver low-oxygen water; plankton connect sunlight to food webs and deep carbon export; reefs build habitat through carbonate budgets; coastal wetlands store and exchange carbon through sediment and hydrodynamics; and currents connect distant populations through migration and larval dispersal.

The strongest Seedrift architecture is a deterministic multiscale marine model with explicit ownership of water, salt, heat, carbon, nutrients, oxygen and sediment. It should represent the ocean as connected regions and habitat patches, with high-detail physical simulation reserved for the player’s immediate environment or major events.

The critical integration points are:
- Atmosphere ↔ ocean: wind, heat, evaporation, precipitation and gas exchange.
- Freshwater ↔ ocean: river discharge, estuary mixing, sediment and nutrient loads.
- Geology ↔ ocean: bathymetry, substrate, tectonics, hydrothermal systems and coastal erosion.
- Ocean ↔ biogeochemistry: carbon pumps, nutrient cycling, oxygen, acidity and sediment chemistry.
- Ocean ↔ vegetation: mangrove, marsh, seagrass, kelp and macroalgal habitat.
- Ocean ↔ fauna: food webs, migration, larval connectivity and life histories.
- Ocean ↔ terrain: reef framework, shoreline sediment budgets, deltas and sea-level change.
- Ocean ↔ streaming: persistent water-mass, habitat and biogeochemical memory.

**Current implementation boundary:** Existing Seedrift foundations include regional deterministic simulation, seeded planetary sampling, simplified atmosphere and cloud-water behavior, and regional ecological/hydrological state. The ocean circulation network, tides, waves, stratification, carbonate chemistry, marine food webs, coral reef budgets, coastal blue-carbon dynamics and marine habitat connectivity described here are proposed or unverified. No runtime implementation, tests, audits, parser checks or validation are claimed.

## Selected scientific sources

1. Peixoto, R. S. et al. Global change reshapes marine microbial communities, functions and One Health outcomes. *Nature Reviews Microbiology* (2026). https://doi.org/10.1038/s41579-026-01390-z
2. Persistence of coral reef structures into the twenty-first century. *Nature Reviews Earth & Environment* (2026). https://doi.org/10.1038/s43017-026-00764-4
3. Modulating mechanisms of marine hydrodynamics on global coastal carbon burial. *Nature Communications* (2026). https://doi.org/10.1038/s41467-026-75374-1
4. Recent History of Surface Ocean Acidification Extremes That Compound Marine Heatwaves. *AGU Advances* (2026). https://doi.org/10.1029/2025AV002112
5. Surface and Subsurface Compound Marine Heatwave and Biogeochemical Extremes Under Climate Change. *Global Biogeochemical Cycles* (2025). https://doi.org/10.1029/2025GB008514
6. Imminent Emergence of Permanent Surface Marine Heatwave States Across Global Oceans. *Earth's Future* (2026). https://doi.org/10.1029/2026EF008642
7. Marine heatwaves shift ocean net primary productivity from the tropics toward the poles. *Nature Communications* (2026). https://www.nature.com/articles/s41467-026-71238-w
8. IUCN Red List of Coral Reef Ecosystems: global assessment and press release (22 October 2026). https://iucn.org/press-release/202610/virtually-all-coral-reef-ecosystems-face-high-risk-collapse-50-years-iucn-red
9. Strychar, K. B. & Studivan, M. S. Advancing coral reef ecology and restoration by understanding the ecological mechanisms that generate resilience. *Scientific Reports* (2026). https://doi.org/10.1038/s41598-026-80004-3
10. Bhuyan, M. S. et al. Climate change impacts on coral reefs and emerging resilience pathways: A systematic review. *Ocean & Coastal Management* (2026). https://doi.org/10.1016/j.ocecoaman.2026.108134
11. Zheng, Y. et al. Biodiversity-Centered Blue Carbon Management in Vegetated Coastal Wetlands. *Diversity* (2026). https://doi.org/10.3390/d18070388
12. Mangrove carbon dynamics: Sequestration potential and climate change resilience. *Earth-Science Reviews* (2026). https://doi.org/10.1016/j.earscirev.2026.105558
13. Source-sink dynamics of coastal blue carbon: a review of mechanisms and drivers. *Frontiers in Marine Science* (2026). https://doi.org/10.3389/fmars.2026.1810020
14. Layering solutions to conserve tropical coral reefs in crisis. *Nature Reviews Biodiversity* (2025). https://doi.org/10.1038/s44358-025-00106-0
15. Coastal consequences: Navigating sea level rise and engineering solutions. *Ocean & Coastal Management* (2026). https://doi.org/10.1016/j.ocecoaman.2025.108006
16. Coastal and Island System Dynamics in the Philippines: A Review of Mangrove, Coral Reef and Seagrass Ecosystem Processes, Coastal Erosion and Habitat Restoration Approaches. *Tropical Oceanographic Research Frontiers* (2026). https://doi.org/10.53623/torf.v1i2.1461

---
*Research synthesis only. Proposed mechanisms and contracts require repository-level design review and implementation before they can be treated as existing Seedrift functionality.*
