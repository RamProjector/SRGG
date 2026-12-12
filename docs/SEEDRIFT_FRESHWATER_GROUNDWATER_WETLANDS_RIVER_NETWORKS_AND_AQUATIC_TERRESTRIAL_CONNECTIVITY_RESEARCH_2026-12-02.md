# Seedrift Research: Freshwater, Groundwater, Wetlands, River Networks and Aquatic–Terrestrial Connectivity

**Date:** 2026-12-02  
**Repository:** `RamProjector/SRGG`  
**Branch:** `feature/biome-ground-cover-instancing`  
**Scope:** Research synthesis and proposed architecture. This document does not claim that the described mechanisms are implemented in Seedrift.

## Executive synthesis

Freshwater should be modeled as a connected, spatially heterogeneous ecosystem and a moving component of the planetary water, energy, sediment and nutrient cycles. A river is not merely a water surface drawn along a valley. It is a network of channels, banks, floodplains, groundwater exchanges, sediments, organisms and chemical transformations. A lake is not a static basin fill; its thermal structure, mixing regime, light climate, oxygen budget and nutrient supply change through time. A wetland is not simply shallow water over grass; hydroperiod, soil saturation, vegetation, microbial redox pathways and organic matter accumulation determine its function. Groundwater is not just a hidden water reserve: aquifers store water, transmit it slowly, connect distant recharge and discharge areas, sustain springs and baseflow, and support ecosystems that may remain green during surface drought.

The key architectural conclusion is to represent the freshwater domain through **connected water stores and exchange pathways**, while keeping one authoritative water ledger. Surface water, soil water, groundwater, snow/ice where relevant, atmospheric water and biological water fluxes must exchange through explicit transfers. Nutrients, dissolved and particulate carbon, sediment, oxygen demand, heat and organisms move with or respond to those transfers, but must not be duplicated as if they were water itself.

A practical Seedrift architecture should be hierarchical:
1. Planetary and watershed-scale drainage topology establishes catchments, flow direction, major basins, aquifer units and long-term water availability.
2. Regional simulation represents reach/lake/wetland state, water balance, seasonal flow, flood connectivity, groundwater head, sediment and water-quality pools.
3. Local simulation resolves visible water surfaces, channel geometry, shoreline interactions, local habitat patches, aquatic organisms and immediate flow hazards.
4. High-detail hydrodynamics is reserved for selected nearby locations or events; distant systems use reduced-order models that preserve mass, direction, seasonality and ecological consequences.

The objective is not to solve full Navier–Stokes equations for every stream cell. It is to preserve the causal structure that makes freshwater ecosystems believable: rainfall and snowmelt generate runoff; infiltration and recharge feed groundwater; groundwater sustains baseflow and springs; channel discharge and sediment reshape river beds and banks; floods connect floodplains and wetlands; residence time and light influence primary production; organic matter and nutrients drive microbial oxygen demand; temperature and mixing govern oxygen availability; organisms respond to flow, oxygen, turbidity, barriers and habitat; vegetation changes bank stability, shade, evapotranspiration and recharge; and all these processes leave persistent spatial and temporal legacies.

## 1. Freshwater as a connected planetary system

Freshwater is a small but disproportionately important part of planetary water. The simulation should distinguish water by **location, phase, mobility and accessibility**, not simply by a global freshwater quantity. Water in a deep confined aquifer, a shallow perched water table, a fast river, a wetland pore space and a lake epilimnion have very different exchange times and ecological roles.

### 1.1 Stores and transfers

A useful conceptual water ledger includes:
- Atmospheric vapor, cloud water and precipitation.
- Snow and ice storage where the planet's climate supports it.
- Canopy interception and surface depression storage.
- Soil water separated by meaningful soil horizons or hydrologic layers.
- Unsaturated-zone water moving toward recharge.
- Shallow unconfined groundwater.
- Deeper or confined aquifer storage.
- Springs, seeps and groundwater discharge zones.
- Channel water in streams and rivers.
- Lake and pond storage, optionally separated into mixed surface and deep layers.
- Wetland surface water and saturated substrate water.
- Estuarine and coastal freshwater–saline transition stores where relevant.
- Biological interception and temporary water storage in vegetation and organisms.

Every transfer should identify source store, destination store, volume, time interval and physical driver. Examples include infiltration, percolation, recharge, capillary rise, root uptake, evapotranspiration, overland runoff, channel routing, bank storage, hyporheic exchange, groundwater discharge, lake evaporation, floodplain inundation and drainage.

A water ledger prevents common simulation errors: precipitation being counted once in the atmosphere and again in surface water; plant uptake being subtracted from soil without appearing in transpiration; river infiltration being created without reducing channel volume; groundwater discharge appearing without a corresponding aquifer loss; and floodplain water being counted both in the channel and on the floodplain.

### 1.2 Watersheds and drainage networks

A watershed is a topographic and hydrologic unit whose boundaries determine where surface runoff converges. A drainage network is hierarchical: hillslope flow enters rills and headwater channels, which join tributaries and larger rivers before reaching lakes, inland basins, deltas or the sea. Flow direction is constrained by terrain but may be altered by karst conduits, permeable deposits, lava tubes, artificial diversions, glaciers, tectonic structures and subsurface capture.

The planet sampler and terrain system can provide broad elevation and climate context, but a drainage network should not be inferred from a single low-resolution height sample without conditioning. Depression handling matters: some depressions are numerical artifacts; others are real closed basins, playas, crater lakes, wetlands or endorheic drainage systems. A hydrologically conditioned elevation model should preserve real sinks while removing only unintended pits and flats.

Recommended topology records:
- Catchment identifier and parent basin.
- Outlet and downstream reach identifier.
- Contributing area and elevation distribution.
- Mean slope, relief and channel density.
- Climate forcing summaries: precipitation, temperature, snow fraction and potential evapotranspiration.
- Dominant geology and soil permeability.
- Surface-water network connectivity.
- Groundwater basin and likely recharge/discharge relationships.
- Lake, wetland, spring and floodplain associations.

A river network should be represented as a directed graph of reaches, not merely as independent water bodies. Graph topology supports efficient downstream routing, pollutant transport, organism migration, sediment transfer and network-wide drought effects.

### 1.3 Connectivity is multidimensional

Aquatic connectivity has longitudinal, lateral, vertical and temporal dimensions:
- **Longitudinal:** upstream–downstream connections along a river network.
- **Lateral:** channel–bank–floodplain–wetland exchange.
- **Vertical:** surface water–hyporheic zone–groundwater exchange.
- **Temporal:** seasonal, event-driven and intermittent connection/disconnection.

A floodplain can be laterally connected only during high flows; a perched wetland may be isolated from the regional aquifer; a spring-fed stream may be vertically connected to groundwater while remaining disconnected from neighboring surface channels. A single binary connected flag is inadequate. Connectivity should be represented by pathway state, direction, conductance or transfer capacity, and activation conditions.

A 2025 review synthesizing 1,920 studies emphasizes that floodplain connectivity controls the movement of nutrients, sediment, chemicals and biota, and that dams, levees, water management and vegetation changes can disrupt those patterns. This supports a network-and-pathway representation rather than a static habitat label. [Source: Hydrologic Connectivity in Floodplain Systems (2025)](https://doi.org/10.1002/hyp.70260).

## 2. Groundwater, aquifers and the hidden hydrologic landscape

Groundwater is stored and transmitted through pore spaces, fractures, weathered rock and solution channels. Its behavior depends on geology, structure, hydraulic conductivity, storage properties, recharge, discharge and pumping or other extraction. Groundwater commonly responds more slowly than surface runoff, so it provides memory across seasons and droughts.

### 2.1 Aquifer types and controls

The simulation should distinguish conceptual aquifer types:
- **Unconfined aquifers:** water table is the upper saturated boundary; recharge can occur from the land surface.
- **Confined aquifers:** bounded by lower-permeability layers; pressure head may rise above the aquifer top.
- **Semi-confined aquifers:** leakage occurs through an aquitard.
- **Perched aquifers:** local saturated zones above a deeper water table due to a discontinuous low-permeability layer.
- **Fractured-rock aquifers:** flow follows connected fractures and faults; storage may be limited or heterogeneous.
- **Karst aquifers:** dissolution conduits, caves, sinkholes and springs can create rapid, nonuniform transport.
- **Alluvial aquifers:** river deposits can store and exchange water with channels and floodplains.
- **Volcanic aquifers:** fractured lava and pyroclastic deposits can create highly variable infiltration and storage.

An aquifer should not be assigned a universal permeability from a biome. Lithology, weathering, fractures, sediment sorting, compaction and structural connectivity matter. Geology provides the prior; local observations or procedural parameters determine realized behavior.

### 2.2 Water table, hydraulic head and flow

Groundwater flows in response to hydraulic-head gradients. In porous media, Darcy's law provides the basic relation:

[
Q = -K A \, \frac{\Delta h}{\Delta l}
]

where (Q) is discharge, (K) is hydraulic conductivity, (A) is cross-sectional area, and (Delta h / Delta l) is the hydraulic gradient. In a regional model, a simplified finite-volume or network conductance formulation may be sufficient. The important properties are correct direction, bounded rates and conservation.

For an unconfined aquifer, a simplified storage relation can use specific yield. Confined storage uses storativity. These parameters should not be conflated. A water-table rise does not imply the same released/stored volume in every geological material.

A reduced-order regional model can store:
- Groundwater head or water-table elevation.
- Saturated thickness or available storage.
- Hydraulic conductivity class.
- Specific yield/storativity class.
- Recharge rate.
- Baseflow and spring discharge.
- Groundwater evapotranspiration where roots access the water table.
- Exchange with rivers, lakes, wetlands and neighboring aquifer cells.

Neighbor exchange should be conductance-weighted and head-driven. It should be bounded so that numerical steps cannot move more water than either cell contains or can accept.

### 2.3 Recharge and the unsaturated zone

Recharge is not equal to rainfall. Precipitation can be intercepted, evaporated, transpired, stored in soil, routed as runoff or held in depressions before some fraction percolates below the root zone. Recharge depends on rainfall intensity and duration, soil texture and structure, antecedent moisture, vegetation, topography, geology, fractures and preferential flow.

A useful conceptual chain is:
1. Precipitation reaches canopy and ground.
2. Canopy interception evaporates or drips.
3. Infiltration fills soil water deficits subject to infiltration capacity.
4. Excess water becomes runoff or surface storage.
5. Soil drainage moves water downward through unsaturated layers.
6. Root uptake and evaporation remove water along the path.
7. Deep percolation becomes aquifer recharge.
8. Recharge changes head and storage, with delayed lateral redistribution.

Preferential flow through cracks, root channels, macropores and karst features can bypass much of the soil matrix. It should be represented as a distinct pathway or parameterized enhancement, not as a universal multiplier that ignores soil wetness and structure.

A 2026 review of recharge modeling identifies sensitivity to model method, input data and dominant controlling processes. For Seedrift this means recharge should expose uncertainty and material controls rather than pretend a single biome-specific recharge percentage is physically universal. [Source: Khan & Baba (2026)](https://doi.org/10.1007/s12665-026-13033-w).

### 2.4 Groundwater discharge, baseflow and springs

Groundwater discharge sustains rivers during periods without rainfall. Baseflow can be modeled as a delayed, storage-dependent contribution to channel flow. A simple linear reservoir approximation is often adequate for regional fidelity:

[
Q_b = k_b S_g
]

where (S_g) is available groundwater storage and (k_b) is a calibrated discharge coefficient. More advanced implementations may use head differences and conductance between aquifer and river.

Springs form where groundwater intersects the land surface, where a confined aquifer is pressured, or where karst conduits discharge. Spring flow should be stable or variable according to aquifer storage and recharge history. A spring can sustain a localized oasis, wetland, stream, cave ecosystem or thermal habitat. A spring should not be a decorative water emitter disconnected from its source reservoir.

### 2.5 Groundwater-dependent ecosystems

Groundwater-dependent ecosystems include springs, wetlands, rivers, phreatophytic forests, caves and some coastal habitats. Their dependence can be obligate or facultative and may be seasonal. Deep-rooted trees can access groundwater, influence evapotranspiration and alter recharge. A 2026 review focusing on tropical aquifers analyzed 116 selected studies from a larger literature set and emphasizes the importance of land use and root traits in recharge dynamics. [Source: dos Santos & Hirata (2026)](https://doi.org/10.1007/s12665-026-13050-9).

Ecological response should depend on:
- Water-table depth and seasonal range.
- Duration of root-zone access.
- Salinity and redox conditions.
- Groundwater temperature and chemistry.
- Discharge stability and drought history.
- Rooting depth and plant hydraulic strategy.
- Habitat connectivity and species dispersal capacity.

If groundwater falls below a critical depth, vegetation may experience delayed stress rather than immediate death. Groundwater-supported refugia can persist through surface drought but may collapse after prolonged extraction or recharge failure.

### 2.6 Groundwater quality and age

Groundwater chemistry changes along flow paths. Mineral dissolution, ion exchange, redox reactions, microbial activity and residence time alter pH, alkalinity, hardness, iron, manganese, sulfate, nitrate, dissolved organic carbon and trace constituents. Contaminants may move slowly, persist for long periods and emerge far from the original source.

A full chemical speciation model is too expensive for broad simulation. Use a few conservative or reactive tracers:
- Conservative dissolved tracer for plume movement.
- Nitrate or a nutrient proxy with uptake and denitrification.
- Dissolved organic carbon with sorption/degradation.
- Salinity or conductivity proxy.
- Redox class and iron/sulfur indicators where needed.

Groundwater age can be represented by broad residence-time classes or age distributions, not necessarily individual water parcels. Slow response is crucial: aquifer memory should create lag between surface changes and spring/baseflow response.

## 3. River and stream hydraulics

A river reach is a channel segment with geometry, slope, roughness, substrate, flow regime and exchange with surrounding stores. Channel discharge changes with upstream inflow, local runoff, tributary inputs, groundwater discharge, withdrawals, floodplain exchange and evaporation.

### 3.1 Discharge, stage, velocity and cross-section

The basic continuity relation is:

[
Q = A_c \, \bar{u}
]

where (Q) is discharge, (A_c) is wetted cross-sectional area and (ar{u}) is mean velocity. Stage is water-surface elevation relative to a datum. Stage–discharge relationships depend on channel geometry and roughness and may change as the channel aggrades, incises or migrates.

For broad regional simulation, use reach storage and a stage–storage or stage–discharge curve. For local visible reaches, derive water surface and flow direction from channel geometry. Avoid treating a river as a constant-width strip whose depth never responds to flow.

### 3.2 Open-channel flow and roughness

Manning's equation is a common empirical approximation for uniform open-channel flow:

[
v = \frac{1}{n} R^{2/3} S^{1/2}
]

where (n) is roughness, (R) is hydraulic radius and (S) is energy slope. It is not a universal solver for rapidly varied, backwater, unsteady or strongly nonuniform flow. Its use should be limited to suitable reduced-order estimates.

Roughness depends on bed material, vegetation, channel form, woody debris, bank irregularity and flow depth. Floodplain vegetation can slow overbank flow, trap sediment and alter inundation extent. Submerged vegetation changes resistance differently from emergent vegetation.

### 3.3 Flow regimes and habitat

Flow is ecologically meaningful through depth, velocity, turbulence, shear, substrate mobility, temperature, oxygen exchange and seasonal variability. A riffle, pool, run, glide, backwater, side channel and spring-fed reach provide different habitat conditions. A reach-level habitat representation can store proportions of these habitat units or procedural habitat patches.

The simulation should consider:
- Low flow and drought refugia.
- Ordinary seasonal flow.
- High flow and bankfull conditions.
- Flood peaks and recession.
- Flash floods in steep or impermeable catchments.
- Intermittent and ephemeral channels that dry between events.
- Perennial streams sustained by groundwater or consistent runoff.

Intermittency should be a state trajectory, not a permanent stream type. Drying and rewetting affect oxygen, temperature, nutrient pulses, microbial communities, aquatic organism survival and recolonization.

### 3.4 Channel morphology and sediment transport

Rivers erode, transport and deposit sediment. Bed material ranges from clay and silt to sand, gravel, cobbles and boulders. Sediment transport depends on grain size, density, cohesion, bed slope, flow depth, velocity, turbulence, armoring and availability. Fine cohesive sediment behaves differently from noncohesive sand and gravel.

The Exner equation expresses bed-level change through sediment continuity:

[
(1-\lambda_p)\frac{\partial z_b}{\partial t}
+ \nabla \cdot q_s = 0
]

where (lambda_p) is bed porosity, (z_b) is bed elevation and (q_s) is sediment transport flux. Seedrift need not solve this at every point. A reach-scale sediment budget can track incoming load, transport capacity, deposition and erosion, with local geomorphic updates triggered by thresholds.

Channel patterns include:
- Straight or confined channels.
- Meandering alluvial channels.
- Braided channels with multiple active threads.
- Anastomosing or anabranching networks.
- Bedrock channels with rapids, pools, waterfalls and constrictions.
- Ephemeral washes and distributary channels.

Channel pattern emerges from slope, discharge variability, sediment supply, bank strength, vegetation, confinement and base level. It should not be assigned solely by biome. The 2026 review of bedrock river morphodynamics emphasizes the distinct behavior of bedrock-bound channels and the role of incision in landscape evolution. [Source: Venditti (2026)](https://www.annualreviews.org/content/journals/10.1146/annurev-earth-040523-023051).

### 3.5 Floods, thresholds and channel change

Extreme events can exceed ordinary sediment-transport relationships and trigger channel avulsion, bank failure, debris flows, log jams, levee breaches and large sediment pulses. A 2026 review of sediment transport during extreme hydrological events emphasizes multiscale coupling and uncertainty amplification across grain, reach and basin scales. [Source: Xu & Wang (2026)](https://doi.org/10.3390/w18091004).

A game simulation should use event thresholds and bounded updates:
- Erosion begins when applied shear or stream power exceeds a material threshold.
- Bank failure depends on saturation, bank geometry, cohesion, roots and toe erosion.
- Deposition occurs when transport capacity falls below sediment supply.
- Avulsion risk rises when aggradation, channel blockage and floodplain gradient create a favorable alternate path.
- Woody debris can locally redirect flow and create scour/deposition patterns.
- Vegetation roots increase bank resistance, but uprooting can expose sediment and create debris.

Do not reshape terrain continuously from tiny numerical noise. Morphological changes should accumulate and cross explicit thresholds, with deterministic event scheduling and limited affected area.

## 4. Hyporheic exchange and river corridor processes

The hyporheic zone is the region beneath and alongside a stream where surface water and groundwater mix through streambed and bank sediments. It is a biologically active transition zone, not simply groundwater or river water. Flow paths may be short and shallow around riffles or deeper and longer around meanders, bedforms and valley-scale hydraulic gradients.

Hyporheic exchange is driven by:
- Pressure differences over bedforms and channel morphology.
- River stage changes and flood pulses.
- Groundwater gradients.
- Sediment permeability and layering.
- Channel curvature and secondary circulation.
- Obstructions, woody debris and local topography.

It affects temperature buffering, dissolved oxygen, organic matter retention, nutrient transformation, microbial respiration and invertebrate habitat. Water may enter sediments oxygenated and return depleted in oxygen but enriched in transformed solutes.

A reduced-order reach model can represent hyporheic exchange as bidirectional flux between channel and a hyporheic store, with residence-time classes and transformation rates. It should not be a one-way water sink. At minimum, track exchanged water, temperature, oxygen, dissolved organic carbon and a nutrient proxy.

## 5. Lakes, ponds and standing waters

Lakes integrate watershed inputs and have longer residence times than most rivers. Their behavior depends on depth, area, basin shape, inflow/outflow, wind exposure, mixing, light penetration, sediment interaction and biological productivity.

### 5.1 Thermal structure and stratification

Many lakes develop thermal layers:
- Epilimnion: warm, mixed surface water.
- Metalimnion: transition layer, often including a thermocline.
- Hypolimnion: deeper, colder water.

Stratification can isolate deep water from atmospheric reaeration. Seasonal turnover mixes layers in lakes whose temperature structure allows it. Shallow lakes may remain polymictic and mix frequently; deep lakes may stratify for long periods. Salinity and density gradients can also stabilize water columns.

A simplified lake model should use one mixed layer for shallow or frequently mixed ponds, and two or three vertical layers for deeper lakes where oxygen depletion and seasonal turnover matter. Mixing should respond to wind, surface cooling/heating, depth and density stability. Avoid assuming every lake is permanently stratified or fully mixed.

### 5.2 Light, turbidity and primary production

Light attenuates with depth, commonly approximated by Beer–Lambert behavior:

[
I(z) = I_0 e^{-k_d z}
]

where (I_0) is surface irradiance and (k_d) is an attenuation coefficient. Turbidity from suspended sediment, colored dissolved organic matter and phytoplankton changes light penetration. Water clarity influences submerged plants, periphyton and phytoplankton production.

Aquatic primary producers include phytoplankton, cyanobacteria, periphyton, macroalgae and rooted or floating macrophytes. Their growth depends on light, temperature, nutrients, residence time, grazing, mixing and disturbance. Nutrient enrichment can increase productivity, but blooms are not guaranteed: light limitation, flushing, grazing and nutrient stoichiometry matter.

### 5.3 Oxygen budgets and deoxygenation

Dissolved oxygen is supplied by atmospheric reaeration, photosynthesis and mixing, and consumed by respiration, decomposition, nitrification and chemical oxidation. Temperature controls oxygen solubility; warmer water holds less oxygen and often accelerates biological oxygen demand. Stratification can isolate bottom waters from atmospheric replenishment.

A 2026 Nature Reviews synthesis reports declining dissolved oxygen in many inland waters and identifies warming, prolonged stratification, reduced oxygen solubility, microbial respiration and nutrient runoff as important drivers. It also reports regional differences, including increases in a portion of rivers. The implication is not to impose a uniform global decline in the game, but to model local oxygen budgets and climate-sensitive mechanisms. [Source: Deoxygenation in inland freshwater systems (2026)](https://doi.org/10.1038/s43017-026-00795-x).

An oxygen ledger should distinguish:
- Dissolved oxygen concentration and total oxygen mass.
- Atmospheric reaeration.
- Photosynthetic oxygen production.
- Respiration and decomposition demand.
- Nitrification and chemical oxygen demand.
- Inflow/outflow advective transport.
- Mixing between layers.
- Sediment oxygen demand.

Hypoxia can restructure food webs, alter fish habitat, change sediment redox and release or transform nutrients. Anoxia can promote methane production and alter nitrogen and sulfur pathways. Oxygen should be a dynamic state, not a fixed property of water.

### 5.4 Eutrophication and harmful blooms

Nutrient enrichment from watershed runoff, soil erosion, waste, atmospheric deposition or internal sediment release can increase algal and cyanobacterial biomass. Bloom outcomes depend on nutrient ratios, temperature, light, residence time, grazing and mixing. When bloom biomass dies and decomposes, oxygen demand can create hypoxia or anoxia. Some cyanobacteria produce toxins, but toxicity is species- and strain-dependent; visible green water should not automatically imply toxins.

A simplified bloom model should track functional groups and conditions rather than hard-code a bloom event:
- Phytoplankton biomass.
- Nutrient limitation or availability.
- Light limitation.
- Temperature response.
- Grazing pressure.
- Flushing and settling.
- Oxygen demand from decomposition.
- Optional toxin potential only for specific taxa.

### 5.5 Sediment–water exchange

Lake sediments store organic matter and nutrients. Under changing oxygen and redox conditions, sediment can release phosphorus, ammonium, iron and other solutes. Resuspension can return sediment-bound nutrients to the water column. Sediment burial can remove material from active cycling over long periods.

The model should distinguish external watershed loads from internal loading. Otherwise, lake recovery after nutrient input reduction will be unrealistically immediate.

## 6. Wetlands, peatlands and hydroperiod

Wetlands are ecosystems where hydrology controls soil saturation, vegetation, microbial processes and biogeochemical exchange. Wetland types include marshes, swamps, bogs, fens, floodplain wetlands, mangroves, salt marshes, seasonal pools, wet meadows and constructed analogues. Their water sources and chemistry differ.

### 6.1 Hydroperiod

Hydroperiod describes the timing, depth, duration and frequency of inundation or soil saturation. It is often more ecologically informative than average water depth. A wetland can be:
- Permanently inundated.
- Seasonally flooded.
- Temporarily flooded.
- Saturated but rarely surface-flooded.
- Intermittently wet with long dry periods.
- Tidal or salinity-pulsed.

Hydroperiod controls oxygen diffusion into soil, decomposition rates, seed germination, plant zonation, aquatic breeding habitat, methane production and nutrient retention. Model wetland state as a time series or seasonal regime with water depth, saturation duration and drawdown history.

### 6.2 Redox gradients and microbial pathways

Saturated soils restrict oxygen diffusion. Microbial respiration then uses alternative electron acceptors according to energetic availability and local chemistry. Broadly, aerobic respiration gives way to nitrate reduction, manganese and iron reduction, sulfate reduction and methanogenesis as redox conditions become more reducing, though these pathways can overlap in microsites.

Important transformations include:
- Organic matter decomposition and fermentation.
- Nitrification in oxygenated interfaces.
- Denitrification in anoxic zones.
- Iron and manganese reduction/oxidation.
- Sulfate reduction and sulfide production.
- Methanogenesis and methane oxidation.
- Dissolved organic matter release and transport.

A coarse model can represent redox state by saturation, oxygen supply, temperature, organic substrate and electron-acceptor availability. Avoid a single rule that all wet soils immediately become methane sources. Methane production requires suitable substrates and redox conditions; methane oxidation can consume a portion before emission.

### 6.3 Wetland carbon and methane

Wetlands can accumulate large carbon stores because waterlogging slows decomposition, but they can also emit methane. Carbon balance is the net result of plant production, litter inputs, dissolved and particulate export, aerobic and anaerobic decomposition, burial and greenhouse gas emissions.

Methane transport can occur through:
- Diffusion through water and soil.
- Ebullition (bubbles).
- Plant-mediated transport through aerenchyma.
- Lateral export dissolved in water.

A 2026 synthesis of wetland methane models emphasizes the need to represent production, oxidation and transport pathways rather than a single methane-emission coefficient. [Source: Tilak et al. (2026)](https://doi.org/10.1007/s13157-026-02089-w). A 2026 wetland microbiome review also distinguishes well-supported methanogenesis and methane oxidation mechanisms from less directly demonstrated microbial functions. [Source: Wetland microbiomes review (2026)](https://pubmed.ncbi.nlm.nih.gov/43012904/).

For Seedrift, wetland carbon should be stored in vegetation, litter, soil organic matter and dissolved/particulate export pools. Methane should be produced from decomposable organic carbon under reducing conditions, partly oxidized near oxic interfaces, and released through multiple pathways. Do not count the same carbon as both stored peat and emitted methane.

### 6.4 Nutrient retention and release

Wetlands can trap sediment, retain phosphorus through sorption and plant uptake, remove nitrate through denitrification, and transform organic matter. Their retention capacity is finite and changes with redox, flow path, vegetation, sediment accumulation and disturbance. A wetland can switch from nutrient sink to source during floods, drought, drainage, fire or rewetting.

Restoration or conservation can create trade-offs: hydrologic restoration may improve carbon and nitrogen retention while temporarily increasing methane emissions. A 2026 meta-analysis of 353 observations from 66 studies found nonlinear greenhouse-gas responses to wetland status changes, underscoring that one-dimensional “wetland equals carbon sink” logic is insufficient. [Source: Global meta-analysis (2026)](https://doi.org/10.1016/j.eiar.2026.108441).

### 6.5 Vegetation zonation and succession

Wetland plants are filtered by inundation depth, duration, salinity, soil chemistry, oxygen stress, disturbance and competition. Emergent sedges and reeds, floating plants, submerged macrophytes, shrubs and trees occupy different hydrologic niches. Vegetation can trap sediment, stabilize shorelines, shade water, alter flow resistance, provide habitat and influence evapotranspiration.

Succession depends on sedimentation, peat accumulation, water-level changes, fire, herbivory, salinity intrusion and channel migration. A wetland should not be permanently tied to one biome identity; it can shift toward marsh, swamp, wet meadow, open water or dry terrestrial vegetation as hydroperiod changes.

## 7. Estuaries, deltas and freshwater–saline transitions

Where rivers meet oceans or saline lakes, freshwater mixes with saltwater. Estuaries are shaped by tides, river discharge, salinity gradients, sediment supply, density circulation and biological activity. Deltas form where sediment deposition builds distributary networks and wetlands, subject to subsidence, waves, tides and sea-level change.

Even if Seedrift initially uses simplified coastal hydrology, the architecture should preserve:
- Salinity as a dissolved state variable.
- Freshwater discharge and tidal exchange.
- Density-driven stratification where relevant.
- Sediment deposition and channel migration.
- Brackish habitat zones.
- Salt intrusion into aquifers and wetlands.
- Mangrove, marsh and seagrass habitat dependencies where the planet supports them.

Freshwater–saltwater boundaries should be dynamic. Drought and groundwater extraction can move saltwater inland; floods can push freshwater seaward; sea-level rise and subsidence can alter wetland extent. Do not assign salinity solely by distance to coast.

## 8. Aquatic primary production and microbial loops

Aquatic production is distributed among phytoplankton, periphyton, macrophytes, benthic algae and microbial communities. Each group responds to different light, nutrient, substrate and flow conditions.

### 8.1 Phytoplankton and cyanobacteria

Phytoplankton growth depends on light, temperature, nutrient availability, mixing depth, residence time and grazing. In lakes, deep mixing can move cells below the photic zone; stable stratification can favor buoyant taxa; flushing can remove biomass. Cyanobacteria may have traits such as buoyancy regulation or nitrogen fixation, but not all taxa share them.

### 8.2 Periphyton and benthic biofilms

Periphyton grows on rocks, sediments, wood and aquatic plants. Flow controls nutrient delivery, shear stress and detachment. Periphyton contributes to primary production and provides food for grazers. High sediment loads can smother benthic surfaces and reduce light. Grazing and floods can reset biofilm biomass.

### 8.3 Macrophytes and aquatic plants

Submerged, floating and emergent plants modify habitat structure, sediment stability, oxygen microenvironments, nutrient uptake and flow resistance. Dense vegetation can create low-velocity refuges and trap fine sediment; excessive growth can restrict navigation or alter oxygen dynamics after senescence. Rooted plants connect sediment and water-column nutrient cycles.

### 8.4 Microbial loop and decomposition

Dissolved organic carbon supports heterotrophic bacteria, which are consumed by protists and zooplankton and transfer energy to larger consumers. Detrital pathways can dominate in shaded streams, wetlands and humic lakes. Microbial decomposition controls oxygen demand and nutrient regeneration.

A regional model can represent microbial biomass and activity through a few functional pools rather than species-level microbial communities. Use temperature, oxygen, substrate quality and nutrient availability to govern rates.

## 9. Freshwater food webs and animal life histories

Freshwater food webs connect primary producers, detritus, microbes, invertebrates, fish, amphibians, reptiles, birds and mammals. Food-web structure changes with flow, temperature, oxygen, turbidity, substrate, vegetation, connectivity and seasonal life cycles.

### 9.1 Zooplankton and benthic invertebrates

Zooplankton graze phytoplankton and microbial particles, while benthic invertebrates process detritus, graze biofilms, filter suspended particles, prey on other invertebrates and serve as fish food. Functional groups include shredders, collectors, scrapers, filter feeders and predators. Their distribution depends on flow, substrate, oxygen, food and disturbance.

### 9.2 Aquatic insects and emergence

Many aquatic insects have aquatic larval stages and terrestrial adult stages. Their emergence exports aquatic production to riparian food webs, while terrestrial insects falling into streams subsidize aquatic consumers. This is a direct cross-boundary energy transfer. Life cycles may be seasonal, temperature-driven or flow-triggered.

### 9.3 Fish and movement

Fish habitat depends on depth, velocity, temperature, dissolved oxygen, substrate, cover, food, spawning habitat and connectivity. Movement can be longitudinal (migration), lateral (floodplain access), vertical (water-column use) and seasonal. Barriers such as waterfalls, dams, culverts, dry reaches, hypoxic zones and extreme currents can block movement.

Do not model fish as agents that simply prefer a biome. A habitat suitability score may be useful for broad regional distribution, but local movement should consider dynamic flow, oxygen, temperature, cover, life stage and barriers. Sediment can directly affect gills, eggs, feeding and movement; a 2026 ecohydraulic review highlights the importance of incorporating sediment stress into fish habitat and movement frameworks. [Source: Ghani et al. (2026)](https://www.sciencedirect.com/science/article/pii/S1642359326000959).

### 9.4 Amphibians and semiaquatic organisms

Amphibians often require both aquatic breeding habitat and terrestrial refuge. Hydroperiod can determine whether pools persist long enough for larval development. Temporary pools may exclude fish predators but risk drying before metamorphosis. Amphibian life-history models should track breeding windows, egg/larval development, water persistence, temperature and terrestrial dispersal.

### 9.5 Riparian and aquatic-terrestrial subsidies

Aquatic emergence feeds birds, bats, spiders and terrestrial predators. Riparian leaf litter, fruits and insects subsidize streams. Floods move terrestrial organisms and organic matter into aquatic systems; fish and other aquatic animals can move nutrients back onto land. This reciprocal exchange is a core ecosystem connection, not a decorative detail.

## 10. Riparian corridors and floodplain ecology

Riparian zones are transition areas between terrestrial and aquatic systems. They influence stream temperature, bank stability, sediment input, nutrient filtering, habitat structure, organic matter supply and wildlife movement.

### 10.1 Riparian vegetation functions

Riparian vegetation:
- Shades streams and moderates thermal extremes.
- Intercepts sediment and nutrient runoff.
- Stabilizes banks through roots.
- Supplies litter, woody debris, fruits and insects.
- Provides nesting, refuge and movement corridors.
- Alters evapotranspiration and local humidity.
- Modifies floodplain roughness and water residence time.

These effects depend on vegetation type, width, continuity, root depth, season and flow regime. A narrow tree line cannot be assumed to provide the same function as a broad floodplain forest.

### 10.2 Flood pulse and lateral exchange

Flood pulses connect rivers with floodplains, side channels, oxbow lakes and wetlands. Floodwaters deposit sediment and nutrients, recharge floodplain soils, create spawning and nursery habitat, redistribute organisms and renew wetlands. The recession phase can strand organisms or leave isolated pools.

Floodplain state should include:
- Inundation depth and duration.
- Connection threshold to the main channel.
- Water exchange volume.
- Sediment deposition.
- Nutrient and organic matter inputs.
- Vegetation and habitat response.
- Isolated water bodies and drying trajectory.

A flood should not be represented only as a river water-level spike. Its lateral consequences are often the main ecological event.

### 10.3 Riparian vegetation–hydromorphology feedback

Vegetation can reduce flow velocity, trap sediment, strengthen banks and influence channel migration. Floods can uproot vegetation, deposit propagules, create bare bars and reset succession. A 2026 study on flood-induced riparian vegetation disturbance and hydro-morphodynamic feedbacks provides a contemporary example of this coupled problem. [Source: Zhou (2026)](https://doi.org/10.1002/esp.70386).

## 11. Water quality, pollution and ecological stress

Water quality should be modeled as a set of state variables with sources, transport, transformations and sinks. Avoid a single scalar “pollution” value that hides very different effects.

### 11.1 Sediment and turbidity

Suspended sediment reduces light, clogs filter-feeding structures, smothers eggs and benthic habitat, transports phosphorus and contaminants, and alters channel morphology. Sediment pulses can be natural during floods, landslides, volcanic events and bank erosion; chronic excess can reflect land disturbance. Track suspended load and bed storage separately.

### 11.2 Nutrients and organic pollution

Nitrogen and phosphorus enrichment can stimulate production and subsequent oxygen depletion. Organic waste adds biochemical oxygen demand. Nitrate can move through groundwater and streams; phosphorus is often strongly associated with particles and sediment, though dissolved forms matter. Source, chemical form and travel path determine ecological effects.

### 11.3 Pathogens and toxins

Pathogens can enter water from wildlife, livestock, human waste and disturbed sediments. Toxins can originate from specific algal taxa, plants, microbes, geological sources or contamination. For gameplay, use hazard classes and exposure pathways rather than pretending to model every pathogen or chemical species. Separate waterborne exposure from inhalation and contact exposure.

### 11.4 Thermal pollution and salinity

Warm discharges, loss of riparian shade, impoundments and climate warming alter stream temperature. Temperature influences metabolism, oxygen solubility, disease, development and species range. Salinity can rise through coastal intrusion, evaporation, saline groundwater or mineral dissolution. Freshwater organisms have species-specific tolerance ranges.

### 11.5 Contaminant persistence

Some contaminants degrade rapidly; others sorb to sediments, bioaccumulate, transform into more or less toxic compounds, or persist in groundwater. A simple persistence class (labile, degradable, sorbing, persistent) can guide regional transport without a full chemical fate model.

## 12. Drought, floods and climate-driven regime shifts

Freshwater systems are sensitive to the magnitude, duration, frequency, timing and rate of change of hydrologic events. A drought is not merely low precipitation; it can include soil moisture deficit, falling groundwater, reduced baseflow, wetland contraction, warming, concentration of pollutants and loss of connectivity.

### 12.1 Drought propagation

Meteorological drought may propagate into soil moisture drought, groundwater drought and streamflow drought at different speeds. Groundwater buffering can delay streamflow decline, but prolonged drought can exhaust storage. Rewetting may generate nutrient and carbon pulses as dry soils are rewetted.

### 12.2 Flood regimes

Floods vary in peak magnitude, duration, seasonality, rise rate, frequency and sediment load. Ecological consequences depend on whether organisms are adapted to predictable seasonal floods or exposed to unusual extremes. Floods can create habitat, transport propagules, recharge aquifers and reset succession, but can also cause scour, mortality, contamination and channel avulsion.

### 12.3 Regime shifts

Potential regime shifts include:
- Clear-water to turbid shallow lake.
- Oxygenated to seasonally hypoxic deep lake.
- Perennial to intermittent stream.
- Wetland to dry meadow or shrubland.
- Freshwater marsh to saline wetland.
- Stable meandering river to braided or incising channel.
- Groundwater-supported forest to drought-stressed woodland.

Regime shifts should arise from interacting thresholds and feedbacks, not random biome swaps. Hysteresis matters: reversing the original forcing may not immediately restore the previous state because sediment, vegetation, nutrient stores and channel morphology have changed.

## 13. Quantitative model families and appropriate use

The goal is to select model complexity according to scale and gameplay need.

| Process | Established model family | Appropriate Seedrift use | Main limitation |
|---|---|---|---|
| Watershed runoff | Curve-number, infiltration-excess, saturation-excess, conceptual rainfall–runoff | Regional event and seasonal runoff | Parameter sensitivity and scale dependence |
| Soil drainage | Richards equation, bucket models, layered drainage | Detailed local soil; bucket/layer model regionally | Full Richards solve is expensive |
| Groundwater | Darcy flow, MODFLOW-style finite differences, finite volume | Aquifer head and exchange | Heterogeneous geology and boundary conditions |
| Baseflow | Linear/nonlinear reservoirs, conductance exchange | Regional stream support | Simplifies spatial groundwater flow |
| Channel routing | Kinematic/diffusive wave, Muskingum, Saint-Venant | Reach discharge and flood timing | Full dynamic wave can be costly |
| Open-channel flow | Manning, Chezy, hydraulic geometry | Stage/velocity approximations | Not universal under rapidly varied flow |
| Sediment | Shields threshold, transport-capacity formulas, Exner continuity | Erosion/deposition events | Grain mixtures and extreme events are complex |
| Lake mixing | One-box, two-layer, multi-layer energy balance | Seasonal stratification and oxygen | Wind and basin-specific mixing complexity |
| Water quality | Advection–dispersion–reaction, nutrient spiraling | Nutrient and contaminant transport | Reaction rates vary with microhabitat |
| Wetland carbon | Pool models, redox-dependent decomposition, methane production/oxidation | Carbon storage and greenhouse gas flux | Microsite heterogeneity |
| Aquatic food webs | Bioenergetic, functional-group, size-spectrum models | Regional trophic dynamics | Species-specific life histories |
| Habitat | Hydraulic habitat suitability, dynamic occupancy | Fauna distribution and movement | Static suitability misses behavior and history |

### 13.1 Watershed runoff and routing

Use rainfall and snowmelt forcing, infiltration capacity, soil saturation, slope and land cover to estimate runoff. Route water along a directed network with travel-time delays. A simple linear reservoir or Muskingum-style routing may be adequate at low fidelity. Preserve flood-wave timing and volume.

### 13.2 Groundwater

A regional grid or graph can use Darcy conductance between cells. For each cell:
- Compute recharge and discharge.
- Estimate head change from net storage.
- Exchange water with neighboring cells.
- Couple stream leakage/baseflow to head difference.
- Enforce storage and maximum flux bounds.

A full MODFLOW-like solver is a possible future high-fidelity option, not a requirement for every generated world.

### 13.3 Lake and wetland boxes

A one-box lake tracks total water, heat, nutrients, biomass and oxygen. A two-layer lake separates surface and deep water with mixing and sediment exchange. Wetland boxes track surface water, saturated soil, organic matter, redox state and vegetation. These models are cheap, deterministic and interpretable.

### 13.4 Nutrient spiraling

In streams, nutrients are transported downstream while being taken up, transformed, stored and released. Uptake length, uptake velocity and turnover time are useful conceptual metrics. A simplified reach model can calculate dissolved nutrient input, uptake, temporary biomass storage, remineralization and downstream export. It should not treat nutrients as disappearing on plant uptake.

### 13.5 Oxygen and biochemical demand

Track oxygen supply and demand in mass units. For a simplified water volume, oxygen concentration changes with inflow/outflow, reaeration, photosynthesis, respiration, nitrification and sediment demand. Temperature and mixing control solubility and transfer rates. Avoid negative oxygen mass; when oxygen is exhausted, anaerobic pathways should become available rather than continuing aerobic reactions at impossible rates.

## 14. Proposed Seedrift architecture: freshwater domain

This section is a proposed architecture, not a statement that these classes or APIs currently exist.

### 14.1 Ownership boundaries

Recommended subsystem ownership:
- **AtmosphereController:** precipitation, vapor, cloud and atmospheric forcing; does not own river or aquifer storage.
- **Hydrology authority:** authoritative water transfers and water ledger; surface runoff, channel/lake/wetland/groundwater stores and routing.
- **Soil subsystem:** soil water and soil physical state if/when separated; reports drainage/recharge and receives capillary rise/root uptake requests through explicit interfaces.
- **Geology subsystem:** lithology, fractures, permeability priors, basin structure and geomorphic resistance; does not create water.
- **Vegetation subsystem:** canopy interception, transpiration, root uptake demand, shading, litter and bank/root effects; does not independently debit shared water stores.
- **Biogeochemistry subsystem:** carbon, nitrogen, phosphorus, oxygen demand, redox and methane transformations; water movement is supplied by hydrology.
- **Fauna subsystem:** aquatic and semiaquatic organisms, movement, feeding, reproduction and mortality; consumes habitat samples and requests bounded resource transfers.
- **Rendering/terrain systems:** visualize water bodies, flow surfaces, shorelines, vegetation and sediment changes; must not own simulation truth.

A single authoritative hydrology ledger is essential. Other systems may request transfers or publish fluxes, but cannot independently create or destroy water.

### 14.2 Proposed core records

A region-level watershed record might include:
- Catchment ID, parent basin, outlet and downstream reach.
- Precipitation/runoff summaries and seasonal flow regime.
- Soil infiltration and recharge potential.
- Surface-water connectivity and drainage topology.
- Groundwater head/storage summary.
- Major lake, wetland and spring identifiers.

A river reach record might include:
- Reach ID, upstream/downstream links and tributaries.
- Channel length, slope, width/depth class and roughness.
- Discharge, stage, velocity class and wetted fraction.
- Bed substrate and suspended sediment load.
- Bank stability and floodplain connection threshold.
- Temperature, dissolved oxygen, turbidity and nutrient pools.
- Hyporheic exchange capacity and residence-time class.
- Habitat composition and ecological status.

A groundwater cell/aquifer record might include:
- Aquifer unit and lithology.
- Head, saturated thickness and storage.
- Conductivity and storage coefficient classes.
- Recharge, lateral exchange and discharge.
- River/wetland/spring connections.
- Salinity and selected dissolved tracers.
- Residence-time class and drought memory.

A lake record might include:
- Basin area, depth, volume and outlet.
- Mixed/stratified state and layer volumes.
- Temperature and oxygen by layer.
- Turbidity/light attenuation.
- Dissolved nutrients, organic carbon and suspended sediment.
- Phytoplankton, periphyton and macrophyte biomass.
- Sediment nutrient/carbon pools and internal loading.

A wetland record might include:
- Wetland type and water source.
- Hydroperiod, inundation depth and saturation duration.
- Surface water and saturated substrate stores.
- Redox class, oxygen availability and salinity.
- Vegetation functional groups.
- Organic matter/peat pools and methane flux.
- Nutrient retention/export and flood connectivity.

### 14.3 Proposed interfaces

Illustrative interface contracts (names are conceptual, not existing APIs):
- `get_catchment_state(catchment_id)`
- `route_surface_water(source_id, destination_id, volume, interval)`
- `request_groundwater_exchange(cell_id, target_id, desired_flux)`
- `sample_water_body(position, depth)`
- `sample_stream_reach(reach_id, position)`
- `request_root_water_uptake(plant_or_cohort_id, layer_id, demand)`
- `submit_sediment_flux(source_id, destination_id, mass)`
- `submit_nutrient_flux(source_id, destination_id, element, mass)`
- `register_aquatic_organism(entity_id, habitat_id, functional_group)`
- `query_connectivity(origin, destination, pathway, season)`

All transfer requests should be validated by the owning subsystem and committed atomically within a simulation step. If a request cannot be fulfilled, return the actual transferred amount, not the requested amount.

### 14.4 Coupling sequence

A deterministic regional update could follow:
1. Read atmosphere forcing and prior state.
2. Apply precipitation, snowmelt and evaporation inputs.
3. Compute interception, infiltration, soil drainage and runoff.
4. Apply groundwater recharge and head-driven exchange.
5. Route runoff and channel inflow through the drainage graph.
6. Exchange water with lakes, wetlands, floodplains and hyporheic stores.
7. Update water temperature, mixing and oxygen transport.
8. Transport sediment, dissolved/particulate carbon and nutrients.
9. Apply biological uptake, decomposition and redox transformations.
10. Update habitat suitability and aquatic/semiaquatic fauna state.
11. Apply geomorphic thresholds and persistent channel/floodplain changes.
12. Persist snapshots and publish samples for rendering/gameplay.

This sequence is a proposed dependency order. A production implementation may need operator splitting or substeps where fast hydraulics and slow ecology have different time scales. The crucial rule is that all exchanges have a single owner and deterministic commit order.

## 15. Conservation ledgers and numerical safeguards

### 15.1 Water

For each water store:

[
\Delta S_w = P + Q_{in} + R_{in} - ET - Q_{out} - R_{out} - W
]

where terms represent precipitation, inflow, recharge/infiltration, evapotranspiration, outflow, recharge/discharge and withdrawals as appropriate to the store. Avoid applying terms that do not physically cross the store boundary.

### 15.2 Sediment

[
\Delta M_s = M_{in} - M_{out} + E - D
]

where (E) and (D) represent erosion into and deposition out of the tracked pool. Bed storage, suspended load and floodplain deposition must be distinct pools if they can later be remobilized.

### 15.3 Nutrients and carbon

For each element or carbon pool:
- Inputs: weathering, fixation, deposition, runoff, inflow, litter and biological production.
- Transfers: uptake, grazing, decomposition, sorption, desorption, settling, resuspension and advection.
- Outputs: downstream export, groundwater export, burial, gas emission and harvest/removal.

Transformations change chemical form, not elemental mass. For example, nitrification changes nitrogen form and consumes oxygen; denitrification exports nitrogen as gas; methane oxidation transfers methane carbon to CO2; photosynthesis moves inorganic carbon into biomass. The ledger should preserve atoms across these transformations.

### 15.4 Oxygen

Oxygen is consumed by respiration, decomposition, nitrification and chemical oxidation and supplied by reaeration, photosynthesis and inflow. Track oxygen mass, not just concentration, when water volume changes. Mixing redistributes oxygen; it does not create it.

### 15.5 Numerical safeguards

- Clamp transfers by source availability and destination capacity.
- Use stable substeps for rapid flood routing or exchange.
- Prevent negative water, sediment, nutrient, biomass and oxygen pools.
- Keep slow aquifer and soil pools from receiving implausibly large one-step changes.
- Use deterministic ordering for graph traversal and competing transfer requests.
- Track residual mass-balance error as a diagnostic in research/profiling builds, without imposing unrequested runtime validation work.
- Use seeded deterministic event queues for floods, channel change and ecological succession.
- Ensure dormant regions accumulate bounded state changes rather than simulating every missed second at full fidelity.

## 16. Simulation fidelity tiers and region streaming

Freshwater processes span seconds to centuries. One global update rate is unsuitable.

### Tier 0: planetary/biome prior
- Broad drainage basins, climate water balance, major rivers/lakes/wetlands and aquifer provinces.
- Seasonal water availability and broad habitat potential.
- No detailed local hydraulics.

### Tier 1: regional ecology
- Catchment runoff, reach routing, groundwater storage/baseflow, lake/wetland water balance, nutrient and oxygen pools.
- Seasonal/interannual drought and flood memory.
- Functional-group aquatic ecology.
- Persistent sediment and channel-change summaries.

### Tier 2: local interactive region
- Local stage/depth/velocity samples.
- Shoreline and wetland inundation.
- Local turbidity, temperature, oxygen and current effects.
- Habitat patches, aquatic organisms, spawning or refuge behavior.
- Flood and erosion effects on nearby terrain.

### Tier 3: event/high-detail simulation
- Selected flood, waterfall, rapids, spring, cave stream, estuary or lake event.
- More detailed flow and sediment behavior over a limited area and duration.
- High-detail organisms and interactions only near the player or relevant event.

When a region becomes dormant, persist aggregate state: water storage, groundwater head, reach discharge, sediment pools, nutrient/oxygen summaries, wetland hydroperiod, biomass and ecological event memory. On reactivation, advance with bounded coarse steps or analytical approximations. Do not replay thousands of high-cost fluid steps.

## 17. Integration with existing Seedrift foundations

Known current foundations from project context include a deterministic regional simulation, regional ecological/hydrological state, seeded planetary climate/moisture/elevation/biome sampling, atmospheric precipitation/cloud approximations, and persistent regional snapshots. These provide useful entry points, but they do not establish that a complete watershed graph, groundwater aquifer solver, lake stratification model, wetland redox system or aquatic food web is already implemented.

### 17.1 Atmosphere and weather

The current atmosphere system provides regional gases, wind, cloud-water cycle and precipitation accumulation. Freshwater should consume precipitation and temperature forcing through a well-defined interface. It should not duplicate cloud condensation or precipitation generation. Surface evaporation and evapotranspiration can feed atmospheric humidity through a future flux contract.

### 17.2 Existing hydrology and soil work

The current regional simulation is described as holding ecological/hydrological state, but the exact extent of its water ledger and routing mechanisms is not fully verified here. Before implementation, inspect current hydrology ownership and ensure the freshwater architecture extends rather than duplicates it. Soil water and aquifer recharge should have explicit interfaces. Soil biogeochemistry pools described in the soil research document should exchange nutrients and dissolved carbon with surface waters through runoff, erosion, leaching and groundwater discharge.

### 17.3 Geology and terrain

Terrain elevation and geology determine catchment boundaries, channel gradients, aquifer properties, spring emergence and sediment supply. Tectonics, uplift, subsidence, volcanism, landslides and erosion can reorganize drainage networks. The freshwater model should consume geology properties and publish geomorphic changes through controlled terrain updates; it should not directly mutate terrain mesh data.

### 17.4 Vegetation and plant hydraulics

Plant roots can intercept soil water, access groundwater and influence recharge. Canopy shade affects stream temperature; riparian roots stabilize banks; litter supplies aquatic detritus; wetland vegetation changes roughness and sediment trapping. Vegetation requests water uptake from the hydrology authority and publishes structural/functional effects. It must not maintain a second water balance.

### 17.5 Fauna, acoustics and behavior

Aquatic fauna require water-body habitat samples, flow/oxygen/temperature constraints, connectivity and life-stage transitions. Semiaquatic species need transitions between aquatic and terrestrial residency. Aquatic sound propagation differs from airborne acoustics; do not reuse atmospheric sound attenuation as if it applied underwater. If underwater acoustic gameplay is added, create a distinct medium model with frequency-dependent absorption, boundaries, sediment and water-column effects.

### 17.6 Rendering and terrain streaming

Water rendering should be a presentation of simulation state. Visual water surfaces, foam, ripples, reflections, caustics and underwater effects must not create or alter authoritative water volume. Channel geometry and terrain collision should be decoupled from visual detail so a water-surface LOD update does not rebuild unrelated terrain collision. Water-body identifiers and region snapshots should remain stable across streaming.

## 18. Gameplay and world-experience implications

The freshwater system can create meaningful environmental choices without requiring full fluid simulation:
- Rivers provide travel corridors but current, depth and seasonal floods affect crossing.
- Springs and groundwater-fed wetlands provide drought refugia.
- Floods expose new resources, move debris and alter access routes.
- Turbidity reduces visibility and changes predator/prey interactions.
- Low oxygen creates seasonal aquatic dead zones or forces organisms to move.
- Water chemistry can make some water sources unsafe or unsuitable for certain organisms.
- Wetlands can be difficult terrain but rich habitat and resource zones.
- River migration and sediment deposition gradually alter routes and shoreline geometry.
- Aquatic insect emergence can synchronize with terrestrial feeding opportunities.
- Floodplain connectivity creates seasonal breeding and nursery habitat.
- Groundwater changes can create delayed ecological collapse long after surface conditions appear normal.

Player interactions should sample state and request bounded actions. Avoid allowing the player to directly edit the water ledger. Any extraction, contamination, pumping, damming or channel obstruction should be a source/sink or boundary-condition event with traceable consequences.

## 19. Calibration, observation and validation references for future implementation

This section identifies scientific and public data families for future calibration. It does not claim that the project has been calibrated or that any tests were run.

### 19.1 Hydrology and groundwater
- USGS stream gauge discharge and stage records.
- USGS groundwater-level monitoring.
- GRACE/GRACE-FO terrestrial water storage anomalies.
- HydroSHEDS/HydroRIVERS drainage topology and basin data.
- Global runoff and reanalysis products.
- Aquifer and hydrogeological maps from national geological surveys.

### 19.2 Lakes and water quality
- Global lake temperature and water-quality monitoring.
- Long-term dissolved oxygen, nutrient, chlorophyll and transparency records.
- Lake surface temperature remote sensing.
- Field profiles of temperature, conductivity, oxygen and turbidity.

### 19.3 Wetlands
- Wetland extent and hydroperiod remote sensing.
- Peat depth and soil carbon inventories.
- Eddy covariance greenhouse-gas flux records.
- Methane chamber and dissolved gas measurements.
- Vegetation zonation and water-table observations.

### 19.4 Rivers and sediment
- Channel cross-sections and rating curves.
- Suspended sediment and bedload observations.
- Repeat topographic surveys and satellite channel migration.
- Flood extent maps and hydrographs.
- Grain-size distributions and bank material measurements.

### 19.5 Biological communities
- Freshwater fish occurrence and trait databases.
- Aquatic macroinvertebrate surveys.
- Phytoplankton and cyanobacteria monitoring.
- Amphibian breeding and hydroperiod observations.
- Aquatic insect emergence and riparian subsidy studies.

Calibration should use distributions and seasonal patterns rather than one target number. Different geological, climatic and ecological regions need different parameter ranges. Avoid tuning one watershed until it works and then applying its parameters globally.

## 20. Common modeling failures to avoid

1. **Treating every river as a static spline.** Flow, stage, depth, sediment and connectivity must respond to forcing.
2. **Treating groundwater as a hidden lake.** Aquifer storage and flow depend on hydraulic head, geology and long response times.
3. **Equating precipitation with recharge.** Interception, runoff, soil storage and evapotranspiration intervene.
4. **Using one water pool for all stores.** Soil, aquifer, channel, lake and wetland stores have different exchange rates and ecological effects.
5. **Ignoring floodplain connectivity.** Floods move organisms, sediment, nutrients and organic matter laterally.
6. **Making wetland methane a fixed emission.** Methane depends on substrate, redox, temperature, oxidation and transport.
7. **Giving lakes constant oxygen.** Stratification, warming, respiration and sediment demand can cause hypoxia.
8. **Making all nutrient enrichment produce blooms.** Light, grazing, flushing, temperature and nutrient ratios matter.
9. **Treating sediment as only visual dirt.** Sediment affects habitat, chemistry, turbidity, channel form and organism health.
10. **Ignoring aquatic–terrestrial exchange.** Insect emergence, leaf litter, floodplain access and semiaquatic life histories connect both domains.
11. **Using biome labels as physical parameters.** Geology, catchment geometry and hydrologic history matter as much as biome.
12. **Updating every process at one cadence.** Flood routing, oxygen, seasonal ecology, groundwater and channel evolution have different time scales.
13. **Allowing duplicated ownership.** Atmosphere, soil, plants and water systems must not independently create or debit the same water.
14. **Overbuilding global fluid dynamics.** Reduced-order models can preserve ecological causality at far lower cost.
15. **Applying terrain changes continuously.** Use thresholds, sediment budgets and bounded deterministic events.
16. **Assuming connectivity is permanent.** Streams dry, floodplains disconnect, barriers form and groundwater pathways change.
17. **Treating all water as fresh.** Salinity and coastal intrusion can restructure ecosystems.
18. **Claiming ecological realism from visual effects.** Animated water does not establish hydrologic or ecological simulation.

## 21. Implementation staging recommendations (research only)

A rational future sequence would be:

**Stage A — authoritative water accounting**
- Map existing hydrology state and ownership.
- Define explicit stores and transfer interfaces.
- Ensure precipitation, runoff, infiltration, soil drainage, evaporation and streamflow are conserved.

**Stage B — drainage graph and regional routing**
- Derive catchments and connected reaches from terrain.
- Route runoff and baseflow through deterministic graph updates.
- Support intermittent streams and closed basins.

**Stage C — groundwater and springs**
- Add simplified aquifer storage/head and recharge/discharge.
- Couple groundwater to rivers, lakes, wetlands and root uptake.
- Add delayed drought memory and spring persistence.

**Stage D — standing waters and wetlands**
- Add lake/pond water balance, mixing tiers, oxygen and nutrient pools.
- Add wetland hydroperiod, saturation, redox, carbon storage and methane pathways.
- Add floodplain lateral exchange.

**Stage E — sediment and geomorphic feedback**
- Add suspended and bed sediment budgets.
- Add threshold erosion/deposition and riparian bank effects.
- Persist channel and floodplain changes.

**Stage F — aquatic food webs and connectivity**
- Add functional groups, habitat constraints, movement and life histories.
- Connect aquatic insect emergence, riparian subsidies and semiaquatic organisms.
- Add migration barriers and seasonal access.

**Stage G — higher fidelity and special systems**
- Add hyporheic exchange, estuaries, salinity intrusion, lake stratification detail, contaminant fate and underwater acoustics where gameplay justifies them.

This sequence is not a mandate to implement all stages immediately. It establishes dependencies so later systems do not require duplicated or incompatible water models.

## 22. Research conclusions

Freshwater systems are best understood as **watershed networks with memory**. Groundwater stores water across long timescales; soils delay and filter recharge; streams route water and sediment; lakes integrate catchment inputs; wetlands couple waterlogging to carbon and nutrient transformations; floodplains connect aquatic and terrestrial habitats; and organisms move through the network according to changing flow, oxygen, temperature and barriers.

For Seedrift, the most valuable first abstraction is not a full fluid solver. It is a deterministic, conserved, multiscale water network with explicit stores, pathways and ecological feedbacks. Once this foundation exists, more detailed hydraulics, sediment transport, water chemistry and aquatic life can be added without breaking ownership or duplicating mass.

The strongest integration opportunities are:
- Hydrology ↔ soil: infiltration, recharge, capillary rise, erosion and dissolved export.
- Hydrology ↔ groundwater: head-driven exchange, baseflow, springs and drought memory.
- Hydrology ↔ geology: permeability, fractures, channel incision, sediment and basin structure.
- Hydrology ↔ atmosphere: precipitation, evaporation, humidity and thermal forcing.
- Hydrology ↔ vegetation: transpiration, shade, bank strength, wetland zonation and litter.
- Hydrology ↔ biogeochemistry: nutrient spiraling, oxygen demand, redox, carbon export and methane.
- Hydrology ↔ fauna: habitat, migration, breeding, emergence, refugia and trophic subsidies.
- Hydrology ↔ region streaming: persistent aggregate stores and bounded dormant evolution.

**Current implementation boundary:** existing Seedrift foundations include deterministic regional simulation, ecological/hydrological state, seeded climate/moisture/elevation/biome sampling and simplified atmospheric precipitation/cloud behavior. The complete watershed graph, aquifer solver, river morphodynamics, hyporheic exchange, lake stratification, wetland redox/methane, freshwater food webs and integrated water-quality network described here are proposed or unverified. No runtime implementation, tests, audits, parser checks or validation are claimed in this research batch.

## Selected scientific sources

1. Deoxygenation in inland freshwater systems. *Nature Reviews Earth & Environment* (2026). https://doi.org/10.1038/s43017-026-00795-x
2. Venditti, J. G. Morphodynamics of Bedrock Rivers. *Annual Review of Earth and Planetary Sciences* 54 (2026). https://doi.org/10.1146/annurev-earth-040523-023051
3. Hydrologic Connectivity in Floodplain Systems: A Multiscale Review of Concepts, Metrics and Management. *Hydrological Processes* (2025). https://doi.org/10.1002/hyp.70260
4. Khan, U. & Baba, A. Groundwater recharge and MAR modelling: Input data, controlling processes, and future research priorities. *Environmental Earth Sciences* (2026). https://doi.org/10.1007/s12665-026-13033-w
5. dos Santos, C. F. & Hirata, I. Aquifer recharge: unpacking the impact of deep roots and land use. *Environmental Earth Sciences* (2026). https://doi.org/10.1007/s12665-026-13050-9
6. Tilak, A. S. et al. Review and Synthesis: Peatland and Wetland Models Simulating CH4 Production, Oxidation and Transport Pathways. *Wetlands* (2026). https://doi.org/10.1007/s13157-026-02089-w
7. Wetland microbiomes: diversity, biogeochemical functions, climate feedbacks, and emerging frontiers (2026). PubMed record: https://pubmed.ncbi.nlm.nih.gov/43012904/
8. Effects of wetland status changes on greenhouse gas emissions: A global meta-analysis. *Environmental Impact Assessment Review* (2026). https://doi.org/10.1016/j.eiar.2026.108441
9. Xu, J. & Wang, F. Multiscale Modeling of Sediment Transport During Extreme Hydrological Events: Advances, Challenges, and Future Directions. *Water* 18(9) (2026). https://doi.org/10.3390/w18091004
10. Zhou, Y. Modelling Flood-Induced Riparian Vegetation Disturbance and Hydro-Morphodynamic Feedbacks. *Earth Surface Processes and Landforms* (2026). https://doi.org/10.1002/esp.70386
11. Ghani, J. et al. Hydro-sediment controls on fish habitat and movement in sediment-laden rivers: An ecohydraulic review with perspectives from the Yellow River. *Ecohydrology & Hydrobiology* (2026). https://doi.org/10.1016/j.ecohyd.2026.100822
12. Self-organization and nonlinear dynamics in fluvial systems: a review. *Journal of South American Earth Sciences* (2026). https://doi.org/10.1016/j.jsames.2026.106101
13. A new framework for interpreting ex situ wetland methane production and consumption rates. *Biogeochemistry* (2026). https://doi.org/10.1007/s10533-025-01293-w
14. Multi-Decadal Dynamics of Wetland Methane Emissions Revealed by Knowledge-Guided Machine Learning. *Global Change Biology* (2026). https://doi.org/10.1111/gcb.70899
15. Climate Constraints on the Methane–Carbon Efficiency of Global Wetlands. *Earth's Future* (2026). https://doi.org/10.1029/2025EF008003

---
*Research synthesis only. Proposed mechanisms and contracts require repository-level design review and implementation before they can be treated as existing Seedrift functionality.*
