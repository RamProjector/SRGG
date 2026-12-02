# Seedrift Integrated Planetary Water Cycle, Moisture Recycling, Precipitation Extremes and Hydrological Memory Research

**Date:** 2026-12-02  
**Project:** Seedrift (SRGG)  
**Repository:** `RamProjector/SRGG`  
**Status:** Research and architecture guidance; not an implementation claim  
**Scope:** Planetary water and energy budgets; atmospheric moisture; evaporation and transpiration; moisture recycling and transport; precipitation phase and extremes; snow, ice and glacier storage; soils, groundwater, rivers, lakes, wetlands and oceans; drought propagation; flood cascades; hydrological memory; climate feedbacks; deterministic simulation architecture.

---

## 1. Executive synthesis

The planetary water cycle should be represented as a connected system of reservoirs, fluxes, phase changes and transport pathways. Water evaporates from oceans, lakes, rivers, soils, wet canopies and snow; plants transpire water drawn through roots; atmospheric circulation transports vapor; condensation produces clouds and precipitation; precipitation is intercepted, infiltrates soil, runs off, accumulates as snow or ice, recharges groundwater, flows through rivers and wetlands, and eventually returns to the ocean or atmosphere. Water also remains stored for very different durations in soil pores, aquifers, lakes, glaciers, ice sheets, wetlands, ocean basins and the atmosphere.

Seedrift already has separate research foundations for regional atmosphere, freshwater, groundwater, wetlands, marine systems, soils, vegetation and cryosphere. The missing architectural step is to make their transfers coherent. They must not each invent their own water quantity or independently apply rainfall, evaporation, infiltration, snowmelt or runoff. A single authoritative accounting framework should identify who owns each reservoir, who owns each transfer, when it occurs, and how it is conserved across regional boundaries and simulation fidelity levels.

The recommended architecture is a **multi-reservoir, multi-timescale water ledger**:
1. A planetary climate and atmospheric circulation layer controls broad moisture supply, transport and energy conditions.
2. An atmospheric water layer tracks vapor, cloud condensate and precipitation fluxes by phase.
3. Surface exchange systems calculate evaporation, transpiration, sublimation, interception and deposition.
4. Land hydrology owns soil water, groundwater, surface water, rivers, lakes, wetlands and runoff.
5. Cryosphere owns snowpack, firn, glacier and ice-sheet water-equivalent stores.
6. Marine systems own ocean water, salinity, sea ice, currents and coastal exchange.
7. Watershed and basin networks route water and preserve upstream/downstream dependencies.
8. Drought and flood event systems interpret persistent anomalies in storage and fluxes; they do not create water.

This architecture must account for both mass and energy. Evaporation consumes latent heat; condensation releases latent heat; freezing and melting exchange latent heat; snow and ice modify albedo; soil moisture affects sensible/latent heat partitioning; vegetation changes transpiration and roughness; ocean temperatures and currents affect atmospheric moisture supply. A water-only model misses these feedbacks.

The core principle is **one water inventory, many process owners, explicit transfer contracts**. A regional approximation can still be scientifically coherent if all stores and fluxes have clear units, update order, source/destination, boundary conditions, and conservation checks.

## 2. Existing Seedrift foundations and evidence boundaries

Known project foundations include:
- Godot 4.3 and deterministic regional fixed-step simulation.
- `AtmosphereController` with regional gas composition, wind transport, vertical profiles, simplified cloud-water behavior, condensation/evaporation and precipitation accumulation.
- `WeatherController` with weighted weather states such as Clear, Rain, Storm and Spore Fog.
- Planetary sampling for seeded elevation, climate, moisture and biome fields.
- Regional simulation with bounded fixed-step work, persistence and snapshot/restore.
- Soil research covering horizons, soil organic matter, microbial processes, nutrient cycling, water interactions and soil food webs.
- Plant research covering root uptake, xylem hydraulics, stomatal regulation, photosynthesis, transpiration, drought stress and vegetation–climate feedback.
- Freshwater research covering rivers, lakes, groundwater, wetlands, floodplains, hyporheic exchange, water quality and aquatic–terrestrial connectivity.
- Marine research covering ocean circulation, coastal dynamics, sea-level change, marine ecosystems and blue carbon.
- Cryosphere research covering snow, sea ice, glaciers, ice sheets and permafrost as a proposed next integrated domain.

These foundations do not establish that a unified planetary water ledger, physically calibrated global moisture tracking, full watershed solver, groundwater flow solver, snow hydrology, glacier dynamics or climate-quality precipitation model already exists in runtime.

### 2.1 Existing strengths

- A deterministic regional simulation cadence can support reproducible water transfers.
- Atmosphere already accumulates simplified cloud water and precipitation.
- Hydrology has a research-defined downstream owner for rainfall and runoff.
- Soil and vegetation research provide mechanisms for infiltration, storage, root uptake and transpiration.
- Marine and cryosphere research define additional long-lived reservoirs.
- Existing regional persistence provides a place to store slow hydrological memory.

### 2.2 Explicit limitations

Do not describe the current atmosphere as a full atmospheric water-cycle model. Do not describe current regional precipitation as a calibrated forecast. Do not imply that all proposed reservoir, transfer or drought mechanisms are implemented. The architecture below is a research target and must be reconciled with current scripts before implementation.

## 3. Planetary water inventory and control volume

A water cycle model begins with a defined control volume. For a planetary simulation, the global inventory includes atmosphere, land surface, soil, groundwater, snow, glaciers, ice sheets, lakes, rivers, wetlands, sea ice and ocean. Transfers between these stores redistribute water; only explicit boundary processes such as atmospheric escape or external delivery change the total planetary inventory.

### 3.1 Reservoir inventory

Recommended conceptual stores:
- Atmospheric vapor.
- Cloud liquid water.
- Cloud ice.
- Precipitation in transit (rain, snow, ice particles).
- Canopy-intercepted water.
- Surface water films and puddles.
- Soil water by layer and retention class.
- Groundwater by aquifer or hydrogeologic region.
- River channel storage.
- Lake and reservoir storage.
- Wetland and floodplain storage.
- Snowpack and firn.
- Glacier and ice-sheet water equivalent.
- Sea ice.
- Ocean water.
- Permafrost ground ice where represented.

Not every store requires an individual high-resolution object. Distant regions can aggregate reservoirs while preserving total water equivalent and routing behavior.

### 3.2 Units and conventions

Use a consistent internal mass unit, preferably kilograms or cubic metres with explicit density conversion. For gridded/regional stores, millimetres of water equivalent over a declared cell area are convenient, but the cell area must be available and stable. Fluxes should carry units such as kg/s, m³/s or mm/timestep. Never mix depth, volume and mass without an explicit conversion.

Every water quantity should declare:
- Reservoir owner.
- Spatial support and cell/region area.
- Liquid/solid/vapor phase.
- Temperature or enthalpy state if phase changes matter.
- Salinity or dissolved-solute context where relevant.
- Update tick and time interval.
- Whether the value is a store, rate, cumulative flux or anomaly.

### 3.3 Global closure

For a closed planetary model:
`change(total_water) = external_input - external_loss`
Internal transfers cancel when summed over all reservoirs. Atmospheric escape, impact delivery, volcanic outgassing of water and other boundary fluxes should be explicit if included. Do not use a generic “water regeneration” term to hide missing transfers.

### 3.4 Regional closure

For each region:
`storage_change = inflow - outflow + local_sources - local_sinks`
Boundary fluxes between neighboring regions must be paired: the donor loses exactly what the receiver gains. A region crossing a streaming boundary must not duplicate or discard water.

## 4. Atmospheric moisture reservoirs

Atmospheric moisture is not one undifferentiated humidity scalar. It includes vapor, liquid cloud droplets, ice crystals, precipitation particles and possibly aerosols that act as cloud condensation or ice-nucleating particles.

### 4.1 Water vapor

Vapor is transported by wind, mixed vertically, evaporated from surfaces and removed by condensation or deposition. A regional model can represent column-integrated vapor or a small number of vertical layers. A column store is cheaper, while layered vapor helps represent boundary-layer moisture, midlevel dryness and vertical shear environments.

### 4.2 Cloud liquid and ice

Cloud liquid and ice depend on temperature, supersaturation, aerosol/ice nuclei and cloud dynamics. Their conversion includes condensation, deposition, freezing, melting, collision-coalescence, aggregation and precipitation formation. A reduced game model should track bulk liquid and ice separately if precipitation phase and latent heat are meaningful.

### 4.3 Precipitation in transit

Rain and snow are fluxes from cloud to surface, not persistent atmospheric stores unless a falling-particle reservoir is deliberately modeled. A precipitation event should have phase, rate, spatial footprint, duration and destination routing.

### 4.4 Atmospheric storage timescale

Atmospheric water has relatively short residence time compared with groundwater, glaciers and oceans. This difference is central to drought: atmospheric moisture may recover quickly while depleted aquifers or glacier stores take much longer.

## 5. Evaporation, transpiration and sublimation

Evapotranspiration is a coupled land–atmosphere flux. It depends on available energy, vapor-pressure deficit, wind, surface resistance, soil water, vegetation traits, canopy structure and atmospheric stability.

### 5.1 Open-water evaporation

Evaporation from oceans, lakes and rivers depends on net radiation, water temperature, humidity gradient, wind and surface roughness. Ocean evaporation is a major atmospheric moisture source. Inland water bodies can strongly influence local humidity and convection.

### 5.2 Soil evaporation

Soil evaporation is limited by surface energy and the availability of water near the surface. As the surface dries, hydraulic supply from deeper layers may become limiting. A model that subtracts a fixed daily evaporation amount regardless of soil moisture will create negative water or unrealistically dry soils.

### 5.3 Canopy interception and evaporation

Rain can be intercepted by leaves, branches and vegetation surfaces. Intercepted water may evaporate before reaching soil, drip to the ground or run down stems. Canopy storage should be bounded by vegetation structure and leaf area. Interception changes through seasons and plant phenology.

### 5.4 Plant transpiration

Roots acquire soil water, transport it through xylem and release vapor through stomata. Transpiration responds to photosynthetically active radiation, vapor-pressure deficit, temperature, soil water potential, hydraulic conductivity and plant strategy. Plants should not transpire water that their root-accessible soil reservoir does not contain.

### 5.5 Sublimation and deposition

Snow and ice can exchange directly with atmospheric vapor. Sublimation removes solid water without melting; deposition adds vapor to snow/ice. These fluxes depend on temperature, humidity, wind and energy balance. They should not be approximated as ordinary liquid evaporation where snow persistence matters.

### 5.6 Shared surface-exchange contract

A surface exchange service should calculate potential demand, then request water from the owning reservoir. The reservoir owner approves a bounded actual flux. This avoids vegetation, soil and atmosphere independently subtracting the same water.

## 6. Atmospheric moisture transport and precipitation recycling

Precipitation at a location can originate from moisture evaporated locally, from nearby land, from distant ocean or from mixed source regions. Atmospheric circulation transports moisture across watersheds and continents. Evapotranspiration can therefore influence downwind precipitation, creating land–atmosphere feedbacks.

### 6.1 Local and advected moisture

For a regional atmospheric column:
`vapor_change = evaporation + transpiration + vapor_inflow - vapor_outflow - condensation - deposition`
This can be solved as a reduced finite-volume budget. Wind transports vapor between neighboring regions; source terms add vapor from surface exchange.

### 6.2 Moisture recycling ratio

A regional recycling ratio describes the fraction of precipitation sourced from evapotranspiration within a defined region or upwind footprint. It is not a universal constant. It changes with season, circulation, region size, wind, vegetation and ocean proximity.

A 2025 Loess Plateau study using moisture tracking found that vegetation/land-cover-driven evapotranspiration changes were associated with enhanced local and downwind precipitation, with approximately 80% of the modeled ET enhancement contributing to downwind precipitation in that particular study context. This should not be generalized as a universal recycling efficiency. [3]

### 6.3 Source attribution

For gameplay-scale simulation, full tagged moisture tracers may be too expensive. Use an optional low-order source attribution:
- Local surface evaporation.
- Vegetation transpiration.
- Inland water evaporation.
- Oceanic inflow.
- Imported moisture from neighboring regions.

Tagged fractions should sum to one for the tracked vapor pool. They are diagnostics, not additional water mass. If source tracking is omitted at distant LOD, preserve total vapor and broad provenance classes.

### 6.4 Vegetation–rainfall feedback

Vegetation can affect moisture through transpiration, canopy interception, roughness and energy partitioning. Deforestation, afforestation, fire, crop change or biome shifts can change regional humidity and potentially downwind rainfall. The effect depends on atmospheric circulation and should not be a deterministic “more trees always means more rain” rule.

### 6.5 Moisture convergence

Precipitation potential depends on moisture availability and convergence/lifting, not humidity alone. A humid stable region may have little rain; a convergent moist flow with lift can produce intense rainfall. Atmospheric circulation research and moisture-transport events should supply this context.

## 7. Condensation, clouds and precipitation formation

Condensation occurs when air reaches saturation and water vapor changes phase. Cooling can occur through uplift, radiative processes, surface cooling or mixing. Cloud droplets and ice crystals then evolve through microphysical processes.

### 7.1 Cloud formation

A reduced model can use temperature, pressure, relative humidity, vertical motion proxy and aerosol activation to estimate cloud fraction and condensate. Cloud fraction should not be identical to precipitation probability.

### 7.2 Warm-rain processes

Cloud droplets grow through condensation and collision-coalescence. A bulk model can represent autoconversion and accretion with temperature- and condensate-dependent rates.

### 7.3 Mixed-phase and ice processes

Mixed-phase clouds contain supercooled liquid water and ice. Ice growth, aggregation, riming, melting and sedimentation affect snowfall and rainfall. Full microphysics is not required everywhere, but a phase-aware parameterization is important in cold climates and mountains.

### 7.4 Precipitation efficiency

Only part of cloud condensate reaches the ground. Evaporation below cloud base can create virga and cool/dry lower air. Precipitation efficiency varies with cloud depth, humidity, wind shear and microphysics. Do not convert all condensed water directly into surface rainfall.

### 7.5 Orographic precipitation

Moist flow forced over terrain cools and condenses. Windward precipitation enhancement and leeward rain shadows depend on terrain orientation, flow stability, freezing level and moisture transport. Terrain height alone is not sufficient.

## 8. Precipitation phase, freezing level and rain-on-snow

Surface precipitation can be rain, snow, sleet, freezing rain or hail depending on the vertical temperature profile and hydrometeor history. A surface temperature threshold is only a rough proxy.

### 8.1 Phase diagnosis

Use wet-bulb temperature or a simplified vertical temperature profile to estimate phase. Include freezing-level height and melting-layer depth where possible. Snow can melt before reaching the ground; rain can freeze on contact with subfreezing surfaces.

### 8.2 Snow accumulation and melt

Snow accumulation depends on snowfall, wind redistribution, sublimation, compaction, melt and refreezing. Melt depends on net radiation, sensible/latent heat, rain heat and snowpack state. Snow water equivalent (SWE) is the water mass stored in snow divided by area.

### 8.3 Rain-on-snow

Warm rain falling on existing snow can accelerate runoff through heat transfer and snowpack saturation. Flood risk depends on SWE, snow temperature, soil frost, basin storage and rainfall intensity. The atmosphere should provide rainfall and energy forcing; cryosphere owns snowpack mass and melt; hydrology owns runoff routing.

### 8.4 Frozen ground

Frozen soil can reduce infiltration and increase runoff, but macropores, thawed layers and soil structure complicate this. Use a frozen-soil infiltration modifier rather than an absolute “frozen means zero infiltration” rule.

## 9. Land surface partitioning and infiltration

After precipitation reaches land, it is partitioned among interception, infiltration, surface storage, runoff, evaporation and snow/ice storage. The partition depends on intensity, soil texture, antecedent moisture, slope, vegetation, land cover, crusting, compaction, frozen ground and subsurface permeability.

### 9.1 Infiltration capacity

Infiltration rate is constrained by soil hydraulic conductivity, capillary suction, soil moisture deficit and surface condition. Intense rainfall can exceed infiltration capacity and generate infiltration-excess runoff.

### 9.2 Saturation-excess runoff

When soil and shallow storage approach saturation, additional precipitation becomes runoff. This mechanism can dominate in wet basins, wetlands and shallow-soil landscapes.

### 9.3 Surface routing

Surface runoff should follow terrain gradients and drainage networks. Avoid routing each cell directly downhill without accounting for depressions, channels, floodplains and endorheic basins.

### 9.4 Infiltration and soil layers

Soil water should be layered or represented by a compact bucket profile with depth-dependent capacity and conductivity. Root water uptake should draw from accessible layers. Percolation transfers excess water downward; it must not be counted as both soil storage and groundwater recharge.

### 9.5 Urban and disturbed surfaces

Impervious surfaces reduce infiltration and increase rapid runoff. Compaction, roads, mines, fire scars and vegetation loss can alter infiltration and erosion. Land-cover changes should update surface parameters, not directly spawn flood events.

## 10. Groundwater, aquifers and delayed water-cycle response

Groundwater is a slow reservoir that buffers drought and sustains rivers, springs, wetlands and vegetation. Aquifer storage and flow depend on geology, porosity, permeability, recharge, pumping or extraction if modeled, and hydraulic gradients.

### 10.1 Recharge

Recharge is the fraction of infiltrated water that reaches the saturated zone. It can be delayed by soil, vadose-zone storage, evapotranspiration and perched layers. Recharge should not equal all infiltration.

### 10.2 Groundwater discharge

Groundwater can discharge to rivers, lakes, wetlands, springs, coastal waters and the ocean. Baseflow sustains streamflow during dry periods. A basin model should couple groundwater gradients to river stage and geology.

### 10.3 Aquifer classes

Useful reduced classes:
- Shallow unconfined aquifer.
- Deep or confined aquifer.
- Fractured bedrock aquifer.
- Karst conduit system.
- Perched groundwater.
- Low-permeability aquitard.

Different classes should have different storage, transmissivity, recharge and response times.

### 10.4 Groundwater memory

Groundwater drought may lag meteorological and surface-water drought. A 2026 global analysis examines propagation from meteorological/hydrological drought to groundwater drought, emphasizing that groundwater response is delayed and regionally variable. [5] A 2026 GRACE-based study estimates effective terrestrial-water-storage memory across major basins on multi-month timescales and links declining storage with reduced drought buffering in many basins. These results support explicit memory and lag rather than instantaneous groundwater response. [4]

### 10.5 Groundwater–surface water exchange

Rivers can gain water from aquifers or lose water to them. This exchange depends on hydraulic head, channel stage, bed permeability and aquifer properties. It should be one signed transfer with equal donor and receiver updates.

## 11. River networks, lakes, wetlands and floodplains

The freshwater system routes water through connected catchments. River discharge integrates upstream precipitation, snowmelt, soil runoff, groundwater baseflow, lake/wetland release and human or geological boundary conditions if included.

### 11.1 Catchment hierarchy

A drainage basin should contain subcatchments, hillslope units, channels, tributaries, floodplains and outlet. Each region has upstream and downstream relationships. Basin topology should be derived from terrain and stable across streaming boundaries.

### 11.2 Channel routing

Use a reduced routing model such as linear reservoirs, Muskingum-style routing or kinematic-wave approximations depending on fidelity. The model must represent travel time and attenuation; instantaneous transfer from all upstream cells to the ocean is not credible.

### 11.3 Lakes and reservoirs

Lakes store water and attenuate discharge. Their storage changes with inflow, outflow, evaporation, precipitation and seepage. Large lakes can affect local humidity and temperature. Reservoir operations are optional gameplay systems and should not be conflated with natural lakes.

### 11.4 Wetlands and floodplains

Wetlands store water, slow flows, exchange with groundwater and rivers, and support biogeochemical transformations. Floodplains activate when channel stage exceeds bankfull thresholds and later return water through drainage, infiltration and evaporation.

### 11.5 Hyporheic exchange

Water moves between stream channels and shallow sediments. This affects residence time, temperature, oxygen and nutrient processing. A reduced model can represent it as exchange storage rather than resolving pore-scale flow.

## 12. Ocean exchange and coastal water balance

The ocean is the largest water reservoir and a major atmospheric moisture source. Evaporation, precipitation, river discharge, sea ice formation/melt, currents and ocean circulation redistribute freshwater and salt.

### 12.1 Freshwater fluxes

Ocean surface freshwater balance includes precipitation, evaporation, river discharge, ice melt/freezing and ocean transport. Freshwater fluxes alter salinity and density, influencing stratification and circulation.

### 12.2 Estuaries and deltas

River discharge interacts with tides, waves, salinity gradients and sediment. Deltas and estuaries store and redistribute freshwater and sediment. Storm surge and sea-level change can push saline water inland, altering soil and freshwater availability.

### 12.3 Coastal groundwater

Groundwater can discharge to the sea, while seawater intrusion can move inland in coastal aquifers. Sea-level rise and groundwater extraction can change the interface. A simplified salinity front may be a high-value feature for coastal ecology and resource dynamics.

### 12.4 Basin closure

Endorheic basins do not drain to the ocean. Water may accumulate in terminal lakes, evaporate or infiltrate. The global water ledger must support closed inland basins rather than assuming every river reaches a sea.

## 13. Drought as a multistage propagation process

Drought is not a single state. It is a sequence of deficits in precipitation, soil moisture, streamflow, groundwater and ecosystem water availability. Different drought types have different onset, duration, severity and recovery times.

### 13.1 Meteorological drought

Precipitation deficit relative to local seasonal climatology. It is the atmospheric forcing stage, not necessarily immediate ecological damage.

### 13.2 Agricultural/ecological drought

Root-zone soil moisture becomes insufficient for vegetation and crops. Impact depends on plant traits, rooting depth, phenology, hydraulic safety, soil properties and evaporative demand.

### 13.3 Hydrological drought

Streamflow, lake storage, reservoir storage or wetland water levels decline. It can lag meteorological drought because catchments store water.

### 13.4 Groundwater drought

Aquifer heads and storage decline, often with long lags. Springs and baseflow may weaken after surface conditions have changed.

### 13.5 Snow and glacier drought

Reduced snow accumulation or earlier melt changes seasonal water supply. Glacier retreat can temporarily increase meltwater before long-term ice-storage loss reduces late-season discharge.

### 13.6 Propagation graph

Represent drought propagation as conditional transitions:
precipitation deficit -> atmospheric moisture anomaly -> soil moisture deficit -> vegetation stress and reduced transpiration -> altered local recycling -> streamflow deficit -> groundwater/baseflow decline -> wetland/lake contraction -> ecosystem and fire stress.

The arrows are not universal or guaranteed. A deep aquifer, lake, irrigation system or humid oceanic inflow can interrupt or delay propagation.

### 13.7 Drought recovery

Recovery requires more than one rain event. Soil surface moisture may recover rapidly, while deep soil, groundwater, lakes and glacier storage remain depleted. A persistent drought index should depend on reservoir refill and anomaly decay, not simply a rain threshold.

## 14. Hydrological memory and basin buffering

Hydrological memory describes persistence of past water storage and flux conditions. It arises from soil retention, groundwater, lakes, wetlands, snowpack, glaciers, vegetation, basin geometry and climate variability.

### 14.1 Reservoir-specific memory

Each store has its own response time:
- Canopy water: short.
- Surface puddles: short.
- Soil surface: days to weeks, context-dependent.
- Root-zone soil: weeks to seasons.
- Shallow groundwater: months to years.
- Deep aquifers: years to decades or longer.
- Lakes and wetlands: weeks to years.
- Snowpack: seasonal.
- Glaciers: years to centuries.
- Ocean: broad range from days to millennia depending on depth and circulation.

These are qualitative classes, not universal constants.

### 14.2 Effective memory

A compact model can represent memory as a response kernel or a small cascade of reservoirs with distinct time constants. A single exponential memory scalar is cheaper but may fail to capture fast and slow components simultaneously.

### 14.3 Buffering versus impaired recovery

Longer memory is not always greater resilience. Persistent depleted storage can create long-lived drought memory because recovery is impaired. The 2026 terrestrial-water-storage study explicitly distinguishes buffering capacity from persistent depletion. [4]

### 14.4 Basin wetness state

Track a basin-level wetness anomaly from soil, groundwater, lakes, wetlands and snowpack. This state conditions runoff response and drought resilience. Do not simply average precipitation over the last few days.

## 15. Floods, flash floods and compound hydrological extremes

Flooding occurs when water input and routing exceed storage or conveyance capacity. Drivers include rainfall intensity, duration, antecedent wetness, snowmelt, rain-on-snow, storm surge, ice jams, dam or landslide blockage and rapid runoff.

### 15.1 Pluvial flooding

Rainfall exceeds local infiltration and drainage capacity. Urban surfaces and compacted soils can increase rapid runoff.

### 15.2 Fluvial flooding

River discharge exceeds channel capacity, inundating floodplains. Peak flow depends on storm footprint, tributary timing, basin travel time, channel geometry and antecedent storage.

### 15.3 Flash floods

Short response times in steep, small or urban catchments create rapid dangerous flows. High rainfall intensity, low infiltration, steep slopes and constrained channels matter.

### 15.4 Snowmelt and rain-on-snow floods

Snowpack releases water during warming; rainfall can accelerate melt and runoff. Soil frost and basin saturation alter infiltration.

### 15.5 Coastal compound flooding

Storm surge, tide, waves, sea-level anomaly and river discharge can combine to impede drainage or push water inland. Coastal and river systems must share boundary levels.

### 15.6 Floodplain storage and recession

Floodwater should not vanish when an event ends. It should drain, infiltrate, evaporate or remain in lakes/wetlands. Flood recession can leave sediment, nutrients, pollutants and organic matter.

### 15.7 Event timing and antecedent state

Recent 2026 global research on precipitation extremes and compound events highlights short-duration intensity and antecedent wet/dry conditions as important contributors to flood impacts. [1][2] The model should therefore use storm intensity, duration, spatial footprint and basin memory.

## 16. Soil erosion, sediment and water quality feedbacks

Water transports sediment, nutrients, organic matter, salts, contaminants and organisms. Hydrological extremes can alter geomorphology and ecosystem state.

### 16.1 Erosion and sediment yield

Erosion depends on rainfall energy, runoff shear, slope, soil cohesion, vegetation cover, land disturbance and sediment availability. Sediment should move from hillslope to channels, floodplains, lakes, deltas and ocean.

### 16.2 Deposition

Floodplains and wetlands trap sediment; reservoirs and lakes settle particles; estuaries redistribute fine sediment. Deposition changes channel and habitat geometry over long timescales.

### 16.3 Nutrient transport

Dissolved and particulate nitrogen, phosphorus, carbon and micronutrients move with runoff and groundwater. Flood pulses can deliver nutrients to aquatic systems but can also trigger eutrophication and hypoxia.

### 16.4 Water quality

Water quality should be a set of state variables (temperature, dissolved oxygen, turbidity, nutrients, salinity, contaminants, pH) with sources, sinks and transformations. A generic “pollution” scalar cannot capture oxygen depletion, nutrient pulses or salinity intrusion.

### 16.5 Erosion feedback

Vegetation loss increases erosion and runoff; sediment deposition can alter channels and wetlands; channel incision can lower water tables and disconnect floodplains. These feedbacks are slow and should be represented at geomorphic timescales.

## 17. Water–energy–carbon coupling

The water cycle cannot be separated from energy and carbon. Evaporation cools surfaces; transpiration is regulated by stomata and photosynthesis; soil moisture changes sensible and latent heat; snow and ice alter albedo; clouds affect radiation; wetlands and soils emit or store carbon; ocean circulation transports heat and freshwater.

### 17.1 Surface energy partition

Net radiation is partitioned among sensible heat, latent heat, ground heat and storage. A reduced model should preserve sign and plausible bounds. If soil water is depleted, latent heat flux generally becomes constrained and sensible heating can increase.

### 17.2 Plant carbon and water tradeoff

Stomatal opening supports CO2 uptake but increases water loss. Drought can reduce photosynthesis, growth and transpiration. Vegetation types differ in rooting depth, stomatal strategy, hydraulic safety and phenology.

### 17.3 Soil carbon and moisture

Soil moisture and temperature regulate microbial decomposition, oxygen availability and carbon fluxes. Flooding can create anoxic conditions; drying and rewetting can produce pulses of microbial activity and nutrient release.

### 17.4 Cloud feedback

Clouds affect shortwave reflection and longwave trapping. Cloud changes can modify surface energy, evaporation and precipitation. A reduced cloud-radiation coupling is more defensible than a direct “cloudy means cool” rule.

### 17.5 Ocean freshwater and circulation

Precipitation, evaporation, river discharge and ice melt alter salinity and density. Freshwater anomalies can affect stratification and ocean circulation, which feeds back on atmospheric moisture supply.

## 18. Quantitative model families and reduced-order choices

### 18.1 Water balance

- Control-volume conservation.
- Finite-volume flux accounting.
- Soil water bucket and layered soil models.
- Surface and groundwater storage equations.
- Catchment water balance and runoff coefficients as low-fidelity approximations.

### 18.2 Atmospheric water

- Column-integrated water vapor and moisture flux.
- Vertically integrated vapor transport (IVT).
- Moisture tracking and recycling models.
- Cloud bulk microphysics and precipitation efficiency.
- Orographic precipitation parameterizations.

### 18.3 Hydrology

- Green–Ampt or Richards-equation concepts for infiltration.
- Darcy flow and groundwater storage/flow.
- Linear reservoir and Muskingum routing.
- Kinematic-wave channel approximations.
- Degree-day and energy-balance snowmelt models.
- Lake/wetland storage and exchange models.

### 18.4 Drought and flood diagnostics

- Standardized precipitation anomaly.
- Soil moisture percentile and root-zone deficit.
- Streamflow and groundwater percentile anomalies.
- Terrestrial water storage anomaly.
- Runoff ratio and baseflow index.
- Event duration, severity, spatial extent and recovery.
- Compound event graph and antecedent wetness indices.

### 18.5 Model selection

Use process-specific fidelity:
- Distant planet: latitude-band water budget and basin climatology.
- Distant region: aggregated soil/groundwater/surface stores and coarse atmospheric moisture.
- Active watershed: subcatchment routing, soil layers, floodplain and lake/wetland stores.
- Player vicinity: local infiltration, runoff, snow, stream and surface-water effects.
- High-impact event: refined precipitation footprint and flood/landslide interactions.

A global high-resolution hydrology solver is unnecessary for a game if regional mass balance and event consequences are preserved.

## 19. Proposed Seedrift architecture and ownership

Conceptual modules (proposed, not verified as existing scripts):
- **PlanetaryWaterLedger:** global inventory, units, external boundary fluxes and conservation diagnostics.
- **AtmosphericWaterColumn:** vapor, cloud liquid/ice and precipitation flux state.
- **MoistureTransportSystem:** advection, convergence, moisture source attribution and atmospheric-river inputs.
- **SurfaceExchangeSystem:** evaporation, transpiration, sublimation, canopy interception and deposition requests.
- **LandWaterSystem:** surface storage, soil layers, infiltration, percolation and runoff.
- **GroundwaterSystem:** aquifers, recharge, discharge, head gradients and delayed memory.
- **WatershedNetworkSystem:** catchment topology, channel routing, floodplain exchange and lake/wetland connectivity.
- **CryosphereWaterSystem:** snow, firn, glaciers, ice sheets, sea ice and meltwater.
- **MarineWaterSystem:** ocean freshwater/salinity balance, coastal exchange and river discharge.
- **HydroExtremeSystem:** drought, flood, rain-on-snow, compound events and recovery.
- **WaterQualitySystem:** sediment, nutrients, dissolved oxygen, salinity and contaminants.

Do not automatically create a separate autoload for every conceptual service. The existing project has bounded simulation systems; new ownership can initially be implemented as internal modules or data contracts within appropriate controllers. Avoid architecture proliferation.

### 19.1 Authority map

| Quantity/process | Authoritative owner |
|---|---|
| Atmospheric vapor/cloud condensate | Atmospheric water system |
| Horizontal/vertical atmospheric transport | Atmosphere/circulation system |
| Precipitation production and phase | Atmospheric microphysics |
| Precipitation surface delivery | Surface forcing bridge |
| Canopy interception | Vegetation/surface exchange |
| Root uptake/transpiration | Plant hydraulics using soil water grants |
| Soil water and infiltration | Soil/land hydrology |
| Groundwater and aquifers | Groundwater |
| Rivers, lakes, wetlands, floodplains | Freshwater/watershed |
| Snow, glaciers, ice sheets | Cryosphere |
| Ocean water and salinity | Marine |
| Water-quality transformations | Aquatic biogeochemistry |
| Drought/flood classification | Hydro-extreme diagnostics over owner stores |

### 19.2 Transfer contract

Each transfer should include:
- Stable transfer ID.
- Source reservoir ID and owner.
- Destination reservoir ID and owner.
- Water mass/volume and phase.
- Associated energy/enthalpy where needed.
- Solute/sediment payload where relevant.
- Spatial location and area basis.
- Simulation tick and time interval.
- Transfer reason/process.
- Whether the transfer is internal, boundary or external.

A transfer is applied once. The donor and receiver updates are paired. Failed transfers must not partially mutate either store.

## 20. Deterministic scheduling and conservation ledgers

The regional simulation already uses deterministic fixed-step scheduling and bounded work. Water systems should use staged updates and immutable snapshots to prevent update-order dependence.

### 20.1 Proposed step order

1. Snapshot climate, circulation and ocean/cryosphere boundary conditions.
2. Calculate surface energy and atmospheric moisture forcing.
3. Calculate evaporation, transpiration and sublimation requests.
4. Resolve requests against authoritative reservoir availability.
5. Update atmospheric vapor and moisture transport.
6. Calculate cloud formation and precipitation fluxes.
7. Deliver precipitation to land, ocean and cryosphere.
8. Resolve interception, infiltration, surface runoff and snow accumulation.
9. Route groundwater, rivers, lakes, wetlands and floodplains.
10. Update water quality and sediment transfers.
11. Update drought/flood diagnostics from completed stores.
12. Commit paired transfers and persist state.

The exact schedule can be simplified at distant LOD, but all systems should consume a consistent tick snapshot.

### 20.2 Conservation ledgers

Maintain separate ledgers for:
- Total water mass.
- Liquid/solid/vapor phase conversion.
- Salt and dissolved solutes.
- Sediment and particulate matter.
- Carbon and nutrients where transported.
- Energy/enthalpy and latent heat.

Phase change does not create or destroy water. Evaporation, condensation, freezing, melting and sublimation transfer water between phases and exchange energy.

### 20.3 Numerical safeguards

- Clamp fluxes to available source storage.
- Prevent negative reservoir values.
- Bound flow rates and gradients.
- Use stable time steps or subcycling for fast local events.
- Apply donor/receiver updates atomically.
- Track residuals explicitly; do not silently renormalize large errors.
- Preserve conservation during region unload/reload and LOD transitions.
- Avoid double-counting precipitation as both atmospheric storage and surface input.

## 21. Streaming, spatial LOD, persistence and performance

### 21.1 LOD hierarchy

- Planetary: global inventory, climate anomalies and major basin summaries.
- Continental: moisture recycling, river basin and aquifer state.
- Regional: subcatchment, soil moisture, river routing, snowpack and wetlands.
- Local: surface runoff, stream interaction, puddles, snow and local flooding.

### 21.2 LOD conservation

When detailed regions are demoted, aggregate their water stores into coarse reservoirs. When promoted, disaggregate deterministically using stored fractions, terrain and soil properties. The sum before and after transition must remain identical within a declared numerical tolerance.

### 21.3 Persistence

Persist slow stores and memory:
- Soil layer moisture.
- Groundwater and aquifer storage.
- Lakes and wetlands.
- Basin/channel storage.
- Snowpack and glacier mass.
- Long-lived atmospheric climate modes if needed.
- Active drought/flood event state and recovery phase.

Derived local flux fields can be recomputed deterministically. Include schema versions and preserve older saves.

### 21.4 Performance

- Use coarse basin networks far from the player.
- Aggregate distant soil/groundwater stores.
- Update slow aquifers less frequently.
- Use event-driven refinement for floods and storms.
- Bound active water bodies and event counts.
- Cache terrain drainage topology.
- Avoid per-frame global neighbor traversal.
- Keep deterministic ordering for transfer resolution.

## 22. Calibration and reference datasets

Potential scientific data sources:
- WMO State of Global Water Resources for global hydrological status and river/storage anomalies.
- GRACE and GRACE-FO terrestrial water storage anomalies.
- ERA5 atmospheric moisture, precipitation, temperature and wind reanalysis.
- GPM satellite precipitation estimates.
- Global Runoff Data Centre (GRDC) river discharge.
- FAO soil and land information resources.
- ISIMIP hydrological impact simulations.
- Global lake and wetland inventories.
- Snow cover and snow water equivalent satellite products.
- Glacier mass-balance and ice-sheet observations.
- Stable-isotope precipitation and moisture-tracking studies.
- Soil moisture satellite products and in situ networks.

Calibration should focus on process statistics:
- Global and regional water-budget closure.
- Seasonal precipitation and evapotranspiration.
- Moisture source and recycling patterns.
- Soil-moisture persistence.
- Groundwater and terrestrial-water-storage memory.
- Basin runoff ratio and hydrograph timing.
- Snow accumulation/melt timing.
- Drought propagation lag.
- Flood peak and recession behavior.
- Water-quality and sediment pulse response.
- Deterministic replay and LOD conservation.

Do not claim forecast skill from matching a few weather events. Distinguish mass conservation, process plausibility, statistical resemblance and gameplay balance.

## 23. Common architectural and scientific failure modes

1. Treating precipitation as an isolated local event rather than an atmospheric moisture transfer.
2. Giving every subsystem its own rainfall or evaporation scalar.
3. Allowing vegetation to transpire water without debiting soil storage.
4. Treating all infiltration as groundwater recharge.
5. Making groundwater respond instantly to rainfall.
6. Treating drought as precipitation deficit alone.
7. Treating long hydrological memory as automatically beneficial resilience.
8. Routing all runoff instantly to the ocean.
9. Ignoring lakes, wetlands, floodplains and endorheic basins.
10. Treating every high-intensity rainfall event as the same flood hazard.
11. Ignoring antecedent soil, snow, groundwater and channel storage.
12. Converting all cloud condensate into surface precipitation.
13. Using surface air temperature alone to determine snow/rain phase.
14. Ignoring rain-on-snow and frozen-ground effects.
15. Omitting latent heat from evaporation, condensation, freezing and melting.
16. Allowing regional streaming to duplicate or delete water.
17. Updating adjacent regions in order-dependent ways.
18. Treating water quality as one pollution number.
19. Assuming more vegetation always increases precipitation.
20. Building a costly global fine-grid solver where a reduced basin/column model is sufficient.

## 24. Integrated process scenarios

### 24.1 Forest–atmosphere moisture recycling

Rain wets canopy and soil. Some water is intercepted and evaporates; some infiltrates and becomes available to roots. Plants transpire according to energy, VPD and hydraulic status. Moisture enters the boundary layer and is transported downwind. Convergence and uplift produce precipitation. Changes in forest cover alter roughness, energy partition and moisture supply, but regional response depends on circulation and oceanic moisture import.

### 24.2 Multi-season drought propagation

A precipitation deficit reduces soil moisture. Plants close stomata and reduce transpiration; vegetation stress increases. Surface heating increases as latent cooling becomes constrained. Streamflow falls after catchment storage is depleted. Groundwater decline lags and reduces baseflow. Wetlands contract and lakes fall. A later rain event rapidly wets the surface but does not immediately restore deep soil, aquifer or lake storage.

### 24.3 Atmospheric river, snowpack and flood cascade

A moisture corridor transports vapor to a mountain range. Orographic uplift produces precipitation; phase depends on the vertical thermal profile. At low elevations, rainfall generates runoff; at high elevations, snow accumulates. A warm storm raises freezing level and produces rain-on-snow. Snowmelt and rainfall combine with antecedent soil saturation to produce a flood peak. Sediment and nutrients are transported downstream.

### 24.4 Tropical cyclone and coastal compound flooding

A cyclone produces heavy precipitation over a watershed while wind and pressure drive coastal surge. High tide and surge elevate estuary levels and impede river drainage. Upstream runoff arrives later due to basin routing. Floodplain and wetland storage attenuate some flow. Saline water intrudes into coastal wetlands and aquifers. The event leaves sediment, nutrient and salinity changes after surface water recedes.

### 24.5 Glacier-fed basin transition

Glacier melt temporarily sustains summer discharge during warm periods. As glacier mass declines, meltwater contribution can initially increase and later decrease after peak water. Snowpack changes alter seasonal timing. Groundwater and lakes buffer some variation. Downstream ecosystems and wetlands experience changing flow seasonality even if annual precipitation remains similar.

### 24.6 Fire, soil hydrophobicity and post-fire floods

Wildfire removes vegetation, changes soil structure and can increase water repellency. The first intense rainfall may generate rapid runoff and erosion. Ash, nutrients and sediment enter streams and lakes. Later vegetation recovery gradually restores interception, root structure and soil protection. A fire should therefore modify hydrological parameters with a recovery trajectory rather than applying a permanent binary land-cover flag.

## 25. Recommended research-to-implementation sequence

1. Inventory existing runtime water stores and assign one authoritative owner to each.
2. Define units, area basis, phase and transfer contract.
3. Establish a global/region water inventory and closure accounting.
4. Unify precipitation delivery from atmosphere into land, ocean and cryosphere.
5. Make evaporation, transpiration and sublimation request water from reservoir owners.
6. Connect soil infiltration, percolation and runoff without double counting.
7. Connect groundwater recharge/discharge and delayed response.
8. Formalize watershed topology, channel routing and floodplain storage.
9. Connect snow accumulation/melt and rain-on-snow to hydrology.
10. Connect ocean freshwater/salinity exchange and estuary boundaries.
11. Add hydrological memory and multi-stage drought diagnostics.
12. Add flood event classification from rainfall, storage, routing and coastal boundary state.
13. Add sediment, nutrient and water-quality transfer contracts.
14. Implement LOD aggregation/disaggregation with conservation.
15. Calibrate process statistics and replay determinism before claiming fidelity.

This is a research sequence, not authorization to change runtime code.

## 26. Final conclusions

A coherent planetary water cycle is a network of conserved stores and fluxes operating over widely different timescales. The atmosphere transports moisture quickly; soils and vegetation mediate exchange over days to seasons; rivers and wetlands route and buffer water; aquifers and lakes preserve longer memory; snow and glaciers store seasonal and multi-year water; oceans dominate the planetary inventory and provide major atmospheric moisture and heat sources.

Seedrift should avoid a collection of independent weather, soil, river and plant water variables. Instead, it needs one explicit inventory model with subsystem ownership and paired transfer contracts. This creates meaningful causal pathways: vegetation can alter atmospheric moisture; soil saturation can amplify rainfall into runoff; groundwater can delay drought; snowpack can shift seasonal discharge; ocean and coastal levels can compound river floods; and sediment/nutrient pulses can reshape aquatic ecosystems.

The best practical implementation is a deterministic, multi-rate, multi-fidelity model. Use coarse planetary and basin budgets at distance, detailed hydrology near active regions, and event-driven refinement for storms, floods and drought transitions. Preserve water mass through every update and streaming transition; track energy when phase changes and surface fluxes matter; and represent drought recovery as reservoir refill rather than a single rain event.

**The most important design decision is to unify ownership and accounting before adding more hydrological effects.** One water inventory, one owner per reservoir, one paired contract per transfer, and explicit memory across timescales will make the atmosphere, land, freshwater, marine and cryosphere systems behave as one planet.

---

## Selected scientific and observational sources

1. Green, A.C. et al. (2026). “Precipitation extremes in 2025.” *Nature Reviews Earth & Environment*, 7, 337–339. https://www.nature.com/articles/s43017-026-00794-y
2. Raymond, C. et al. (2026). “Compound weather and climate events in 2025.” *Nature Reviews Earth & Environment*, 7, 340–342. https://www.nature.com/articles/s43017-026-00797-9
3. “Local and downwind precipitation has been boosted by evapotranspiration change-induced moisture recycling in the Chinese Loess Plateau.” *Agricultural and Forest Meteorology* (2025). https://doi.org/10.1016/j.agrformet.2025.110623
4. Ferreira, V. et al. (2026). “Declining terrestrial water storage is associated with changes in effective hydrological memory and drought buffering.” *Scientific Reports*. https://doi.org/10.1038/s41598-026-73365-2
5. Liu, L. et al. (2026). “Global characteristics of drought propagation from surface water to groundwater.” *Journal of Hydrology*, 665, 134734.
6. Haddad, K. (2026). “Teleconnection driven drought to flood sequences and spatially compound events in urban water systems for resilient cities.” *Discover Cities*, 3, 146. https://doi.org/10.1007/s44327-026-00333-w
7. Qi, W. et al. (2026). “Anthropogenic climate change accelerates the onset of global flood timing.” *Nature Communications*, 17, 6977. https://www.nature.com/articles/s41467-026-73839-x
8. Pradhan, S., Wasko, C. & Peel, M.C. (2026). “Global trends in atmospheric river-induced precipitation.” *npj Natural Hazards*, 3, 68. https://www.nature.com/articles/s44304-026-00231-6
9. Cai, Y. et al. (2026). “Global water cycle changes in a warming climate: Projection from CMIP6 multi-model ensemble mean.” *Atmospheric Research*, 336, 108864. https://doi.org/10.1016/j.atmosres.2026.108864
10. World Meteorological Organization (2026). *State of Global Water Resources 2025*. https://wmo.int/resources/publication-series/state-of-global-water-resources/2025
11. World Meteorological Organization (2026). “Recent water trends have serious future implications.” https://wmo.int/news/media-centre/wmo-recent-water-trends-have-serious-future-implications
12. Guo, S. et al. (2026). “Vegetation transpiration contributions to precipitation recycling in a semi-arid grassland: an isotope-constrained source partitioning framework.” *Frontiers in Plant Science*, 17, 1867593. https://doi.org/10.3389/fpls.2026.1867593
13. NASA GRACE and GRACE-FO terrestrial water storage mission resources: https://grace.jpl.nasa.gov/
14. ECMWF ERA5 reanalysis: https://www.ecmwf.int/en/forecasts/dataset/ecmwf-reanalysis-v5
15. NASA Global Precipitation Measurement: https://gpm.nasa.gov/
16. Global Runoff Data Centre: https://grdc.bafg.de/

*This document is research and architecture guidance. It does not claim that a unified planetary water ledger, full moisture recycling, aquifer memory, cryosphere routing, flood/drought propagation or water-quality coupling has been implemented, tested or calibrated in Seedrift.*
