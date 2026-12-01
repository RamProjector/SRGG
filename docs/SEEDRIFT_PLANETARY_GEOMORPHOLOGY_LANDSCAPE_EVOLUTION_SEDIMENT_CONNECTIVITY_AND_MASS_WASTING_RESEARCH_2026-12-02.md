# Seedrift Planetary Geomorphology, Landscape Evolution, Sediment Connectivity and Mass Wasting Research

**Date:** 2026-12-02  
**Project:** Seedrift (SRGG)  
**Repository:** RamProjector/SRGG  
**Status:** Research and proposed architecture; not an implementation claim  
**Scope:** Tectonic forcing, relief production, weathering, hillslope transport, river incision, alluvial systems, sediment budgets, glaciers, permafrost, dunes, karst, coasts, deltas, landslides, debris flows, landscape memory, ecological feedbacks, numerical models and planetary-scale LOD.

---

## 1. Executive synthesis

Geomorphology is the science of landforms and the processes that create, modify and destroy them. A landscape is not simply an elevation field. It is a connected material system: rock is uplifted, fractured and weathered; soil and sediment move downslope; rivers carry dissolved and particulate material; glaciers abrade and quarry bedrock; wind transports grains; groundwater dissolves soluble rock; waves and tides redistribute coastal sediment; and mass-wasting events rapidly reorganize slopes. Vegetation, soil organisms, climate and hydrology modify nearly every pathway.

A credible Seedrift landscape model should therefore represent **landform domains, material provenance, transport pathways and process timescales**, not attempt to deform every terrain vertex every frame. The world can retain a stable high-resolution visual surface while a lower-frequency geomorphic state tracks sediment production, storage, transport, deposition, uplift, subsidence and disturbance. Near the player, selected processes can resolve into local terrain changes. Far away, they can be aggregated into conserved sediment and elevation budgets.

Recent research reinforces a crucial modeling point: no single transport law describes all landscapes. A 2026 global analysis maps eight geomorphic process domains and finds that soil-mantled hillslopes and flatlands dominate area, while a small proportion of river corridors and other specialized domains transport a disproportionate share of sediment to oceans. [1] River corridors occupy a small fraction of land but convey most continental sediment export in that study. This suggests Seedrift should classify process domains and allocate simulation detail by process importance, not by visual area alone.

The system must connect to the prior Seedrift research on tectonics, weathering, soil formation, water cycle, atmosphere, cryosphere, freshwater, marine ecosystems and biogeochemistry. The central design decision is a **sediment ledger**: every eroded particle enters a mobile or stored sediment pool, every transport step moves it between owners, and every deposition event adds it to a receiving landform. Dissolved weathering products follow the elemental/water ledgers rather than being counted as sediment. Erosion cannot simply delete terrain mass, and deposition cannot invent it.

## 2. Existing Seedrift foundations and evidence boundaries

Known project foundations from previous repository research:
- Seeded planetary terrain and climate/moisture/elevation/biome sampling.
- Terrain streaming and planetary clipmap rendering.
- Terrain collision generation coupled to visual terrain rebuilds in some paths.
- Planetary interior, tectonics, volcanism, impacts and geological evolution research documents.
- Soil formation, hydrology, rivers, wetlands, freshwater, marine and water-cycle research.
- Cryosphere and glacier-related research.
- Regional ecological simulation and vegetation/soil interactions.

These foundations do not establish a complete evolving geomorphology system. Do not claim that the runtime already has mass-conserving sediment transport, process-domain classification, river incision, landslide runout, glacial erosion, dune migration, karst cave growth, coastal morphodynamics or long-term landscape evolution. The proposed architecture below is research guidance until separately implemented and verified.

### 2.1 Distinguish surface representation from physical terrain state

Seedrift has streamed terrain visuals and collision. A geomorphology system must not assume the rendered mesh is the authoritative material inventory. Terrain should have:
1. A persistent coarse geological substrate and elevation representation.
2. Soil/regolith thickness and material composition.
3. Mobile sediment stores and transport fluxes.
4. Landform-specific process state.
5. A visual representation generated from those states at the active LOD.

This separation avoids losing material when visual chunks unload or LOD rings rebuild.

## 3. The landscape as a coupled control-volume network

A landscape can be partitioned into cells, hillslope units, catchments, channel reaches, sediment stores, coastal compartments and geological source regions. Each control volume has a boundary and tracks material entering, leaving and transforming.

### 3.1 Core balance

For a sediment class k in a control volume:
`change(storage_k) = production_k + incoming_flux_k - outgoing_flux_k - permanent_or_deep_burial_k`
For elevation:
`change(surface_elevation) = uplift - subsidence - net_erosion + net_deposition`
The equations are coupled but not identical. Bedrock erosion can create sediment; soil creep redistributes regolith; deposition changes surface elevation; compaction and consolidation can lower elevation without removing the same mass from the system.

### 3.2 Sediment classes

At minimum distinguish:
- Dissolved weathering products (owned by hydrology/geochemistry, not sediment transport).
- Clay and fine silt.
- Coarse silt and sand.
- Gravel and cobbles.
- Boulders and blocks.
- Organic detritus and peat where relevant.
- Ice-rich debris and snow/ice as cryospheric material.
- Volcanic ash and pyroclastic material.
- Carbonate and evaporite fragments where lithology matters.

Particle class influences entrainment threshold, settling velocity, transport mode, abrasion, porosity and habitat properties.

### 3.3 Provenance and composition

Sediment should optionally retain source lithology, mineral composition, grain size, angularity, weathering state and organic fraction. Full per-particle provenance is unnecessary at global scale; use composition fractions or cohorts. This allows downstream soil fertility, river turbidity, beach texture and sediment chemistry to respond to upstream geology.

## 4. Tectonics and the creation of relief

Tectonics supplies long-term boundary conditions for landscape evolution. Uplift and subsidence alter gradients, drainage networks, base levels, erosion potential and sediment accommodation.

### 4.1 Rock uplift and surface uplift

Rock uplift describes movement of rock relative to a datum; surface uplift describes change in land-surface elevation. Erosion can expose deeper rocks while surface elevation remains stable. These should not be conflated.

### 4.2 Orogeny and mountain building

Convergence, crustal thickening, folding, faulting, magmatic addition and isostatic response create mountain belts. Relief is then modified by climate-driven erosion and mass wasting. Mountain range shape is not a direct map of uplift rate alone.

### 4.3 Rifting and basin formation

Extension thins crust, creates normal faults and subsiding basins, changes drainage divides and creates sediment accommodation. Rift shoulders may become steep source areas; basins become sediment sinks.

### 4.4 Fault scarps and structural controls

Faults can create steep scarps, linear valleys, springs, fractured aquifers and lithologic contrasts. Fault geometry can guide rivers and landslides. Do not make every fault a visible surface rupture; many structures are buried or inactive.

### 4.5 Isostasy and unloading

Erosion removes mass and can promote isostatic rebound; sediment accumulation loads basins and can cause subsidence. Glacial loading/unloading and groundwater extraction can also alter elevation. These processes matter at longer timescales and should be represented as slow vertical adjustments.

### 4.6 Base-level changes

Sea level, lake level, tectonic barriers and downstream channel changes influence upstream incision and deposition. A base-level fall can propagate an incision wave upstream; a rise can promote aggradation and valley filling.

## 5. Weathering and regolith production

Weathering transforms bedrock into regolith and dissolved solutes. It is controlled by lithology, fractures, climate, water availability, temperature, organisms, relief and exposure time.

### 5.1 Physical weathering

Freeze-thaw, thermal expansion, salt crystallization, unloading, abrasion, root wedging and impact fragment rock. Fragmentation increases surface area and can accelerate chemical weathering.

### 5.2 Chemical weathering

Dissolution, hydrolysis, oxidation, carbonation and hydration alter minerals. Weathering produces secondary clays and dissolved ions. Carbonate and evaporite rocks can dissolve rapidly under suitable water chemistry; silicate weathering is generally slower and strongly dependent on mineralogy and climate.

### 5.3 Biological weathering

Roots penetrate fractures; lichens and microbes release acids and chelators; burrowing organisms mix soil and expose fresh material. Vegetation can both stabilize slopes and enhance weathering through root and rhizosphere processes.

### 5.4 Regolith thickness

Regolith production and removal compete. Thick regolith may insulate bedrock and change water storage; thin regolith can expose bedrock and increase runoff. A simple thickness state is often more valuable than a detailed mineral reaction simulation everywhere.

### 5.5 Soil formation connection

Pedogenesis adds horizons, organic matter, aggregation and bioturbation. Soil is not merely loose rock: it has structure, porosity, roots, microbes and water retention. Soil formation should remain owned by the soil system, while geomorphology moves and truncates soil profiles.

## 6. Hillslope processes and sediment production

Hillslopes connect weathering source areas to channels and basins. Their transport laws differ across soil-mantled, bedrock, colluvial, periglacial and landslide-dominated settings.

### 6.1 Diffusive soil creep

Slow downslope transport can be approximated by a slope-gradient flux:
`q_s = -D * grad(z)`
where D depends on material, vegetation, soil moisture, biological disturbance and climate. This is a useful coarse model for soil-mantled slopes, but it is not universal.

### 6.2 Nonlinear hillslope transport

As slope approaches material stability limits, transport may rise sharply. A nonlinear law can represent increasing soil flux and eventual transition to mass wasting. Avoid numerical singularities near the critical slope; cap flux and use a separate failure process.

### 6.3 Bioturbation

Roots, burrowing animals and soil fauna mix material, create macropores and move particles. Bioturbation can increase soil production or downslope transport, but can also stabilize soil through root networks and aggregation.

### 6.4 Colluvial stores

Material accumulates at slope toes, hollows, fans and valley margins. These stores can remain for long periods before a storm or channel migration remobilizes them. Landscape memory requires explicit storage, not instant source-to-ocean transport.

### 6.5 Rockfall and talus

Jointed cliffs produce blocks that fall, bounce, roll and accumulate as talus. Block size, slope angle, impact energy, friction and obstacles determine runout. A coarse simulation can use event-based block cohorts and deposition fans.

### 6.6 Hillslope-channel connectivity

Not all eroded material reaches a river. Vegetation, terraces, floodplains, colluvial hollows and low-gradient benches trap sediment. Connectivity changes with rainfall, fire, slope failure, channel incision and land cover.

## 7. River incision and bedrock channel evolution

Rivers cut valleys, transport sediment and establish drainage networks. Bedrock channels differ from alluvial channels because the bed itself is being eroded.

### 7.1 Stream power family

A common reduced-order model relates incision to drainage area and channel slope:
`E = K * A^m * S^n`
where K summarizes erodibility and process conditions, A is contributing area and S is channel slope. This is a useful model family, not a universal law. Thresholds, sediment cover, lithology, width, discharge variability and tools-versus-cover effects matter.

### 7.2 Tools and cover effects

Sediment can abrade bedrock and increase erosion (tools effect), but thick sediment cover can shield bedrock (cover effect). Thus, more sediment does not always mean more incision. Grain size, transport capacity and bedrock exposure influence the balance.

### 7.3 Channel width and hydraulic geometry

Channel width, depth, slope and roughness respond to discharge, sediment load, bank strength and vegetation. A fixed-width channel may be adequate for a first approximation but cannot reproduce full planform evolution.

### 7.4 Knickpoints and incision waves

Base-level fall, uplift changes or resistant lithology can create knickpoints. These migrate upstream and alter tributary profiles. A coarse graph model can propagate incision signals along a drainage network.

### 7.5 Waterfalls, rapids and bedrock steps

Bedrock channel forms create local hydraulic and ecological niches. They should emerge from lithology, structure and discharge where possible rather than be randomly placed decorative features.

### 7.6 River capture and drainage reorganization

Headward erosion can breach divides and capture another basin. Tectonic tilting, glacial overdeepening, landslides and lake outburst events can reorganize drainage. Drainage networks should be able to change over long timescales, but not flicker from small numerical noise.

## 8. Alluvial rivers, floodplains and sediment storage

Alluvial rivers flow over their own sediment. They braid, meander, aggrade, incise and migrate.

### 8.1 Sediment transport modes

- Bedload: grains roll, slide or saltate along the bed.
- Suspended load: fine particles are carried in the water column.
- Wash load: very fine material remains largely controlled by upstream supply.
- Dissolved load: solutes are carried by water but belong to chemical/water accounting.

### 8.2 Transport capacity and supply

Transport depends on flow shear stress, grain size, density, channel geometry and bed roughness. If supply exceeds capacity, deposition occurs; if capacity exceeds supply, stored sediment may be entrained. This creates dynamic channel and floodplain storage.

### 8.3 Exner-style bed evolution

Bed elevation changes according to divergence in sediment flux:
`(1 - porosity) * dz_b/dt = -div(q_s)`
with consistent dimensional units and sign conventions. The model must account for porosity because deposited sediment occupies bulk volume greater than solid grain volume.

### 8.4 Meanders and lateral migration

Outer-bank erosion and inner-bank deposition shift bends. Cutoffs create oxbow lakes and abandoned channels. Migration depends on discharge, bank material, vegetation, sediment load and confinement. A simplified centerline model can capture migration without simulating every grain.

### 8.5 Braided rivers

High sediment supply, variable discharge, shallow channels and weak bank cohesion can promote braiding. Bars split flow into multiple channels; channels avulse and reconnect.

### 8.6 Floodplains and levees

Overbank flows deposit fine sediment and build floodplain elevation. Natural levees form near channels; backswamps and wetlands accumulate fine sediment and organic matter. Floodplain connectivity is a key nutrient and habitat pathway.

### 8.7 Channel avulsion

An elevated or obstructed channel can abandon its course and establish a new path across a floodplain or delta. Avulsion can rapidly reorganize water, sediment and ecosystem connectivity.

## 9. Catchments, sediment budgets and connectivity

A catchment is an integrated source-to-sink system. Sediment production, storage and export must be tracked at nested scales.

### 9.1 Sediment budget

For a catchment:
`change(storage) = hillslope production + upstream input - downstream export - deep burial`
Track storage in hillslopes, colluvial hollows, channels, floodplains, lakes, reservoirs, wetlands and deltas.

### 9.2 Connectivity index

A useful conceptual connectivity score combines:
- Slope and flow path length.
- Vegetation and roughness.
- Soil infiltration and surface sealing.
- Barriers and depositional stores.
- Channel proximity and network structure.
- Event magnitude and antecedent wetness.

This score should guide routing probability or flux capacity, not replace mass balance.

### 9.3 Event-driven export

A large fraction of sediment export can occur during a small number of storms, floods, landslides or glacial melt episodes. Annual mean erosion rates can miss these pulses. Event simulation should preserve sediment storage and release.

### 9.4 Sediment cascades

Sediment can move through a sequence: hillslope → gully → tributary → main channel → floodplain → lake → estuary → delta → shelf. Each store changes grain size, chemistry, organic content and travel time.

## 10. Glacial and periglacial geomorphology

Glaciers erode, transport and deposit material. Their effects depend on ice dynamics, basal conditions, bedrock, debris content, topography and meltwater.

### 10.1 Glacial abrasion and quarrying

Debris embedded in basal ice abrades bedrock; pressure and fracture processes quarry blocks. Erosion depends on sliding, basal water pressure, sediment, ice thickness and lithology. A 2025 global synthesis of 181 glacier erosion rates found environment-specific controls; velocity alone was not the strongest predictor across all settings. [8]

### 10.2 U-shaped valleys and cirques

Glacial erosion can widen and deepen valleys, create cirques and overdeepen basins. These landforms alter postglacial hydrology and lake formation.

### 10.3 Moraines and till

Glaciers deposit unsorted till and construct lateral, medial, terminal and recessional moraines. Moraines can dam lakes and create unstable slopes.

### 10.4 Outwash plains

Meltwater sorts and transports sediment downstream, creating braided channels, terraces and outwash fans. Sediment export varies with melt season, ice dynamics and storage.

### 10.5 Glacial lakes and outburst floods

Glacial lakes store water and sediment behind ice, moraine or bedrock dams. Dam failure can generate catastrophic floods and debris flows. A 2026 review emphasizes their coupled hydrological, geomorphological, ecological and societal roles. [9]

### 10.6 Permafrost and thaw-driven mass wasting

Ice-rich permafrost can lose strength as it thaws. Active-layer detachments, retrogressive thaw slumps and frozen debris lobes alter terrain and export sediment and carbon. A 2025 review synthesizes these mechanisms and their landscape consequences. [10]

### 10.7 Periglacial processes

Frost creep, solifluction, patterned ground, rock glaciers and freeze-thaw weathering reshape cold landscapes even where glaciers are absent.

## 11. Aeolian geomorphology: wind, dunes and dust

Wind transports sediment by creep, saltation and suspension. Aeolian processes shape deserts, beaches, dry lake beds, volcanic terrains and other exposed surfaces.

### 11.1 Entrainment threshold

Grains move when wind shear exceeds a threshold influenced by grain size, density, cohesion, moisture, crusting and vegetation. Very fine particles may be cohesive; coarse grains require stronger winds.

### 11.2 Saltation and splash

Saltating grains impact the surface and eject other grains, sustaining transport. Grain impacts can abrade rock and alter surface roughness.

### 11.3 Dune morphology

Barchan, transverse, linear, star, parabolic and reversing dunes form under different wind regimes, sediment supply and vegetation conditions. Dune orientation records prevailing wind and sediment availability.

### 11.4 Vegetation and surface connectivity

Vegetation traps sand, changes near-surface wind and stabilizes dunes. 2025 coastal dune modeling shows wind direction and slope affect transport regimes, while vegetation can reduce slope erosion and promote deposition near dune toes. [5]

### 11.5 Dust emission and global nutrient transfer

Fine particles can travel long distances and transport iron, phosphorus and other minerals. Dust connects geomorphology to atmosphere, ocean productivity and biogeochemistry. Dust emission should depend on exposed fine sediment, wind, soil moisture, crust and vegetation.

## 12. Karst, caves and soluble-rock landscapes

Karst develops where groundwater dissolves soluble rocks such as limestone, dolomite, gypsum or salt. It creates caves, sinkholes, springs, conduits, towers and underground drainage.

### 12.1 Dissolution kinetics

Water chemistry, CO2, acidity, saturation state, temperature and flow determine dissolution. Fractures and bedding planes guide conduit development.

### 12.2 Epikarst and infiltration

The near-surface weathered zone stores and routes water into fractures and conduits. Surface streams may disappear into sinkholes and re-emerge at springs.

### 12.3 Cave evolution

Small fractures enlarge through dissolution; conduits capture more flow and enlarge faster. Cave networks can reorganize as base level changes and passages become abandoned.

### 12.4 Sinkhole mechanisms

Sinkholes can form by dissolution, cover subsidence or cover collapse. Collapse depends on cavity geometry, sediment arching, groundwater fluctuations, loading and material strength. A 2026 review describes collapse as a progressive process involving dissolution, particle loss, cavity expansion and eventual surface failure. [11]

### 12.5 Speleothems and mineral deposition

When water degasses CO2 or becomes supersaturated, calcite can precipitate as stalactites, stalagmites and flowstone. This is a deposition process coupled to carbon chemistry.

### 12.6 Karst hazards and water vulnerability

Karst aquifers can transmit contaminants rapidly through conduits. Sinkhole collapse can be sudden and difficult to predict from surface morphology alone. Represent uncertainty and subsurface state rather than deterministic warning from one surface indicator.

## 13. Coastal geomorphology and sediment cells

Coasts are shaped by waves, tides, currents, storms, sea-level change, sediment supply, geology and vegetation.

### 13.1 Wave-driven transport

Wave approach angle and breaking patterns create longshore transport. Sediment moves between beaches, dunes, bars, inlets and offshore stores.

### 13.2 Tides and tidal flats

Tidal currents transport sediment through estuaries and tidal channels. Mudflats, salt marshes and mangroves trap fine sediment and organic matter, while channels migrate.

### 13.3 Storm erosion and recovery

Storms can erode beaches, breach dunes and move sediment offshore. Recovery may take months to years and depends on sediment availability and subsequent wave climate. A storm is not simply a permanent beach-height subtraction.

### 13.4 Sea-level rise and accommodation

Rising sea level creates accommodation space, but shoreline response depends on sediment supply, coastal slope, subsidence, barriers and hydrodynamics. Relative sea level includes both ocean level and land vertical motion.

### 13.5 Coastal sediment cells

A sediment cell has sources, transport pathways, stores and sinks. Interventions or disturbances in one part can affect adjacent beaches and inlets. Avoid isolated per-tile beach erosion.

## 14. Deltas, estuaries and depositional basins

Deltas form where sediment-laden rivers enter standing water and deposit material faster than it is removed. Formation depends on supply, retention, waves, tides, currents, accommodation and subsidence.

### 14.1 Delta architecture

Delta plains contain distributary channels, levees, crevasse splays, wetlands, lakes, mouth bars and interdistributary bays. Delta lobes grow, abandon and shift.

### 14.2 River-, wave- and tide-dominated forms

Different coastal forcing produces different planforms and sediment sorting. High sediment supply alone does not guarantee delta growth; retention efficiency and coastal energy are critical. [12]

### 14.3 Sediment retention

A 2026 global analysis estimated that about 28% ± 14% of global river sediment discharge is retained on delta plains, with strong differences among delta types. [13] This is a global estimate, not a universal per-delta parameter.

### 14.4 Delta response lag

A 2025 study of 60 major deltas found that changes in delta growth can lag sediment supply changes, with response varying by delta type and sediment availability. [14] Delta morphology therefore has memory.

### 14.5 Subsidence

Compaction, sediment loading, tectonics, groundwater extraction and urban development can lower delta surfaces. A 2026 Nature study using observations across 40 deltas found subsidence can dominate relative sea-level rise in many deltas. [15]

### 14.6 Avulsion and lobe switching

Distributary channels can become elevated and switch to new pathways. Abandoned lobes subside, compact and transition to wetlands or open water. These changes reshape habitats and human settlement suitability.

## 15. Mass wasting: landslides, debris flows, rock avalanches and lahars

Mass wasting rapidly moves material downslope under gravity. It is controlled by slope geometry, material strength, water, seismic shaking, vegetation, fractures and disturbance history.

### 15.1 Slope stability

A simplified factor of safety compares resisting strength to driving stress. Effective stress decreases as pore-water pressure rises; root cohesion and material friction increase resistance. A slope may fail when factor of safety falls below unity, but real failure depends on geometry and heterogeneity.

### 15.2 Rainfall-triggered landslides

Rainfall infiltration raises pore pressure, adds weight and may weaken soil. Antecedent wetness matters: the same storm can have different outcomes on dry and saturated slopes. Rainfall intensity-duration thresholds are useful but imperfect and scale-dependent. Recent 2026 work emphasizes spatial extent and false-positive limitations in debris-flow threshold methods. [6]

### 15.3 Earth slides and rotational slumps

Failure surfaces may be shallow and translational or deeper and rotational. Material type, bedding, weathering and groundwater influence movement.

### 15.4 Debris flows

Water-rich mixtures of sediment, boulders, wood and debris can travel rapidly through channels and fans. Runout depends on volume, slope, confinement, entrainment, rheology and topography.

### 15.5 Rockfalls and rock avalanches

Blocks detach from cliffs and move through bouncing, rolling, fragmentation and granular flow. Runout can extend far beyond the source slope.

### 15.6 Lahars

Volcanic ash and debris mixed with water form destructive flows in valleys. They can occur during eruptions or long after, when rainfall remobilizes deposits.

### 15.7 Seismic triggering

Ground acceleration changes slope forces and can trigger many failures simultaneously. Shaking also alters sediment supply and may dam rivers, creating later outburst-flood hazards.

### 15.8 Post-failure landscape memory

A landslide leaves scarps, hummocky deposits, displaced channels, unstable headwalls and altered drainage. Recovery includes vegetation recolonization, soil development, incision and remobilization. Do not erase the event once the initial animation ends.

## 16. Compound geomorphic hazards and cascading events

Geomorphic hazards often cascade:
- Earthquake → landslide → river dam → impoundment → dam breach flood.
- Volcanic eruption → ash deposition → rainfall → lahar → river aggradation.
- Wildfire → vegetation loss and soil change → intense runoff → debris flow.
- Glacier retreat → moraine-dammed lake → outburst flood → downstream sediment pulse.
- Extreme rainfall → slope failure → channel blockage → avulsion.
- Coastal storm → dune breach → overwash → barrier migration and saltwater intrusion.

Each event should read the authoritative state of terrain, water, sediment, vegetation and geology. Do not create independent event damage values that bypass those systems.

## 17. Vegetation, roots and biogeomorphic feedbacks

Plants both respond to and modify landforms.

### 17.1 Root reinforcement

Roots add cohesion, bind soil aggregates and alter infiltration. Root strength varies with species, depth, age, moisture and decay. Root reinforcement is spatially heterogeneous.

### 17.2 Canopy and ground cover

Canopies intercept rainfall and reduce raindrop impact; litter and ground cover protect soil from splash and overland flow. Vegetation changes roughness and sediment trapping.

### 17.3 Bioconstruction

Corals, mangroves, salt marsh plants, seagrasses, microbial mats and reef organisms can build or stabilize landforms. Their structures change wave energy, sediment deposition and habitat geometry.

### 17.4 Disturbance feedback

Fire, drought, grazing, disease or deforestation can reduce cover and increase erosion. Sediment burial or salinity can then impede vegetation recovery. Conversely, recolonization can stabilize sediment and redirect flow.

### 17.5 Ecosystem engineering

Beavers, burrowing fauna, reef builders and vegetation can alter drainage, sediment retention and channel morphology. These effects should emerge through habitat and material processes rather than decorative biome tags.

## 18. Landscape evolution model families

### 18.1 Diffusion models

Represent gradual hillslope transport as flux down slope gradients. Efficient for broad soil-mantled terrain, but inadequate for channels, glaciers, dunes and landslides.

### 18.2 Stream-power incision models

Represent channel incision driven by discharge/area and slope. Useful for long-term bedrock river profiles; requires lithology, thresholds, sediment cover and hydrology to improve realism.

### 18.3 Detachment-limited and transport-limited models

Detachment-limited systems erode bedrock slowly relative to transport capacity; transport-limited systems have abundant sediment and limited transport capacity. Real rivers can transition between regimes.

### 18.4 Sediment transport and Exner models

Use sediment flux divergence to update bed elevation, with porosity and grain-size classes. Suitable for channels, fans and coastal profiles at local or reach scale.

### 18.5 Cellular and graph-based models

Represent catchment flow direction, sediment routing and storage on a grid or drainage graph. Efficient for regional simulation and streaming.

### 18.6 Event-based mass wasting

Trigger failures when stability conditions cross thresholds, then route event material using simplified runout models. Better than applying a small continuous erosion term to represent rare catastrophic events.

### 18.7 Process-domain models

Select process laws according to terrain class: soil hillslope, bedrock slope, alluvial river, bedrock river, glacial, aeolian, lacustrine, coastal or karst. A 2026 global process-domain study provides a useful conceptual basis for this approach. [1]

## 19. Proposed Seedrift architecture and ownership

The design should reuse existing owners and avoid proliferating autoloads. Conceptual responsibilities:

- **Geology/Tectonics:** uplift, subsidence, faults, lithology, base-level forcing and deep geological sources.
- **Weathering/Soil:** regolith production, soil profiles, mineral transformation and soil properties.
- **Geomorphology:** process-domain classification, elevation budget, hillslope transport and landform state.
- **Hydrology:** water routing, runoff, groundwater and flow energy.
- **SedimentLedger:** conserved sediment inventory, grain classes, provenance and transfer records.
- **River/Freshwater:** channel hydraulics, incision, alluvial transport, floodplains and lake stores.
- **Cryosphere:** ice flow, glacial erosion/deposition, permafrost and meltwater sediment.
- **Atmosphere:** wind forcing and dust transport.
- **Marine/Coastal:** waves, tides, shoreface, beaches, estuaries and deltaic exchange.
- **Ecology/Vegetation:** root reinforcement, cover, bioconstruction, bioturbation and succession.
- **Hazard orchestration:** event triggers and cross-domain cascading event coordination.

These are ownership boundaries, not necessarily separate scripts or singleton services.

### 19.1 Terrain material ownership

Bedrock, regolith, soil, mobile sediment, deposited sediment, ice and organic matter must remain distinct. A terrain mesh is a view of those materials, not their owner.

### 19.2 Sediment transaction contract

Each transfer records:
- Transfer ID and simulation tick.
- Source and destination pool.
- Sediment class and mass/solid volume.
- Bulk volume and porosity if elevation changes.
- Grain-size/composition/provenance fractions.
- Transport mode and process.
- Position or catchment/reach identity.
- Energy/water context where relevant.
- Donor availability and receiver capacity.
- Deterministic replay key.

Transfers are atomic and paired. If a destination is unloaded, material must enter a persistent boundary/store pool, not disappear.

### 19.3 Dissolved versus particulate

Weathering can create dissolved ions and residual particles. Dissolved flux is carried by hydrology/geochemistry; particulate sediment by geomorphology. Both may originate from the same rock mass but must be accounted separately.

## 20. Multiscale scheduling and simulation LOD

### 20.1 Planetary scale

Store broad tectonic uplift/subsidence, lithology, relief class, process domain, basin connectivity and long-term sediment budgets. Update slowly.

### 20.2 Continental and basin scale

Resolve catchment networks, sediment sources/sinks, major rivers, glaciers, deserts, coastal cells and deltas. Use aggregated fluxes and event summaries.

### 20.3 Regional scale

Resolve hillslope units, channel reaches, floodplains, lakes, dunes, fans, landslide susceptibility and local stores. This aligns with Seedrift's regional simulation model but requires separate state ownership.

### 20.4 Local scale

Near the player, resolve terrain deformation, individual rockfalls, gullies, small channels, bank erosion, local deposition, cave passages or dune movement where gameplay justifies it.

### 20.5 Visual LOD independence

Terrain visual LOD must not trigger physical erosion or reset sediment stores. Collision LOD must not determine material inventory. Visual mesh changes should consume stable terrain snapshots.

### 20.6 Deterministic update phases

1. Read terrain, water, weather, vegetation and geology snapshots.
2. Compute weathering and sediment production proposals.
3. Compute hillslope and channel transport proposals.
4. Resolve source availability and destination capacity.
5. Commit paired sediment transfers.
6. Update elevation/regolith/bed stores from committed mass and porosity.
7. Emit changed terrain tiles and event summaries.
8. Persist state and deterministic event identities.

## 21. Terrain streaming, boundaries and persistence

### 21.1 Boundary ownership

A chunk boundary must not become a physical wall. Sediment crossing unloaded terrain must be routed to a persistent edge store or catchment graph. Later loading resumes from that state.

### 21.2 Tile seams

Erosion and deposition near chunk edges require shared boundary conditions and consistent height/material samples. Otherwise cracks, duplicated sediment or nonconservation occur.

### 21.3 Save/load

Persist slow state: lithology, regolith thickness, sediment stores, channel profiles, landslide deposits, dune state, cave state where modeled, delta elevation and long-term uplift/subsidence. Transient flow details can be reconstructed if deterministic.

### 21.4 Versioning

Snapshots need schema versions and migration rules. Never reinterpret old terrain snapshots as new sediment state without explicit migration.

## 22. Calibration, observations and uncertainty

Potential data and reference families:
- Global digital elevation models and derived slope/curvature.
- Lithology and geological maps.
- Global river networks and catchment boundaries.
- Sediment discharge and suspended-sediment datasets.
- Cosmogenic nuclide erosion-rate compilations.
- Thermochronology and uplift constraints.
- Glacier mass balance, velocity and erosion estimates.
- Landslide inventories and rainfall-trigger thresholds.
- Permafrost terrain-change observations.
- Aeolian sand transport and dune migration measurements.
- Karst aquifer, cave and sinkhole inventories.
- Coastal shoreline-change and bathymetry products.
- Delta elevation, subsidence and sediment retention datasets.
- Long-term ecological and land-cover observations.

### 22.1 Calibration targets

- Catchment sediment yield by lithology and climate.
- Hillslope regolith thickness and slope distributions.
- River longitudinal profiles and incision rates.
- Sediment grain-size sorting and storage.
- Floodplain and delta accretion rates.
- Glacial erosion and outwash flux.
- Dune migration rates and wind dependence.
- Landslide frequency-size and runout distributions.
- Karst dissolution and conduit growth rates.
- Shoreline response and coastal sediment budgets.
- Conservation across terrain streaming and LOD.

### 22.2 Uncertainty

Geomorphic parameters vary with spatial scale, measurement method and event history. Use ranges and process domains. Do not calibrate one global erodibility constant to every lithology and biome. Rare events and sediment storage make short observations insufficient for long-term predictions.

## 23. Common modeling failures

1. Treating elevation as the entire terrain state.
2. Deleting eroded mass rather than transferring it.
3. Creating deposition without a sediment source.
4. Confusing dissolved load with particulate sediment.
5. Applying one erosion law to all landforms.
6. Ignoring sediment storage and delayed remobilization.
7. Assuming all hillslope sediment reaches channels.
8. Treating river discharge and sediment supply as interchangeable.
9. Ignoring grain size, porosity and provenance.
10. Applying stream-power incision to alluvial channels without cover/supply effects.
11. Treating glaciers as only moving ice meshes.
12. Ignoring vegetation's stabilizing and destabilizing effects.
13. Modeling landslides as instant slope flattening.
14. Treating dunes as static decorative meshes.
15. Ignoring groundwater in karst and sinkhole evolution.
16. Assuming sediment supply alone determines delta growth.
17. Ignoring subsidence and relative sea level.
18. Letting terrain visual LOD change physical mass.
19. Losing cross-chunk sediment during streaming.
20. Updating process domains without hysteresis and causing flickering.
21. Using event thresholds without antecedent state.
22. Applying annual average erosion to represent rare catastrophic events.

## 24. Integrated scenarios

### 24.1 Mountain uplift to delta growth

Tectonic uplift increases relief and channel gradients. Orographic precipitation increases runoff on windward slopes. Weathering produces regolith; hillslope processes move it to channels. Rivers incise bedrock and transport sediment through alluvial reaches. Floodplains and lakes store some material; the rest reaches an estuary and delta. Waves, tides and subsidence determine retention and shoreline response. This scenario connects tectonics, climate, water, soil, sediment, ecology and coastal systems.

### 24.2 Wildfire–storm–debris flow cascade

Fire reduces vegetation cover and changes soil properties. Intense rainfall generates runoff and pore pressure. Shallow landslides and debris flows move sediment into channels. Channel aggradation raises flood risk; sediment pulses enter wetlands and coastal waters. Vegetation recovery stabilizes slopes over years, but legacy deposits remain.

### 24.3 Glacier retreat and outburst flood

A glacier retreats, exposing unstable sediment and creating a moraine-dammed lake. Meltwater and slope failures increase sediment delivery. A dam breach releases water and debris, erodes a channel, deposits fans and changes downstream river connectivity. The event changes habitat, carbon and nutrient transport.

### 24.4 Dune migration across a vegetated boundary

Wind transports sand by saltation. Vegetation traps particles and stabilizes some surfaces. Drought or disturbance reduces cover, opening transport corridors. Dunes migrate and bury soils or infrastructure; later recolonization stabilizes parts of the dune field.

### 24.5 Karst collapse and groundwater reorganization

Groundwater dissolves soluble bedrock along fractures. Conduits enlarge and subsurface drainage captures surface streams. A cavity roof weakens; collapse creates a sinkhole and reroutes surface water. The event alters groundwater recharge and creates a new ecological habitat.

### 24.6 Delta sediment starvation and subsidence

Upstream sediment supply falls due to reservoir trapping or changed erosion. Delta deposition slows; compaction and subsidence continue. Relative sea-level rise increases flooding and salinity intrusion. Wetland vegetation changes, sediment trapping weakens and the delta may transition to open water. The response is delayed rather than instantaneous.

## 25. Research-derived design priorities

1. Classify geomorphic process domains before selecting process laws.
2. Establish persistent material and sediment stores independent of terrain meshes.
3. Create a sediment ledger with mass/volume/porosity consistency.
4. Connect weathering and regolith production to soil and geology.
5. Connect hillslope routing to hydrology and channel networks.
6. Model alluvial storage and bedrock incision as distinct processes.
7. Add event-driven mass wasting with antecedent wetness and material strength.
8. Couple cryosphere, aeolian, karst and coastal processes through explicit domain interfaces.
9. Treat deltas as sediment-retention and subsidence systems with memory.
10. Preserve deterministic behavior through streaming and LOD.
11. Resolve high detail only where gameplay and process importance justify it.
12. Keep visual terrain and physical material state independent.

## 26. Broader cross-domain research sequence

This landscape study exposes further linked subjects that warrant complete research documents:

### 26.1 Natural hazards and cascading disasters
Earthquakes, landslides, debris flows, lahars, avalanches, sinkholes, floods, coastal storm impacts, wildfire and compound hazards. Focus on trigger mechanics, event propagation, exposure, recovery and persistent geomorphic legacy.

### 26.2 Cryosphere and frozen-ground system
Snow metamorphism, glacier flow, ice-sheet dynamics, sea ice, permafrost, rock glaciers, glacial lakes, thaw settlement, carbon release and cryo-hydrological sediment transport.

### 26.3 Planetary radiation and photochemistry
Spectral solar input, UV, visible and infrared transfer, scattering, absorption, surface albedo, greenhouse gases, photochemical reactions and organism exposure.

### 26.4 Animal movement and population geography
Home ranges, dispersal, migration, corridors, metapopulations, population genetics, predation, resource tracking and climate-driven range shifts.

### 26.5 Reproduction and developmental life cycles
Mating systems, gametes, fertilization, embryogenesis, metamorphosis, parental care, propagule dispersal, dormancy, recruitment and demographic bottlenecks.

### 26.6 Evolutionary genetics and speciation
Mutation, recombination, drift, gene flow, selection, local adaptation, hybridization, genomic architecture, reproductive isolation and extinction.

### 26.7 Ecosystem disturbance, succession and restoration
Fire, storms, floods, disease, grazing, volcanic disturbance, soil legacies, seed banks, alternative stable states, resilience and recovery trajectories.

### 26.8 Planetary habitability and biosignatures
Energy gradients, solvents, redox disequilibria, atmospheric composition, mineral catalysis, climate stability, life detection and false-positive discrimination.

### 26.9 Simulation reliability and performance
Deterministic event scheduling, mass conservation, numerical stability, save compatibility, rollback, streaming seams, profiling and fidelity budgets.

---

## Selected scientific and observational sources

1. Martin, H. K. & Lamb, M. P. (2026). “Earth is mostly diffusive: A global analysis of landscape evolution.” *Science Advances*, 12(27), eaeb5187. https://doi.org/10.1126/sciadv.aeb5187
2. Zhao, J. et al. (2026). “Thresholds in the controls of denudation rates: A global analysis of tectonic, climatic and biological factors based on machine learning.” *Earth and Planetary Science Letters*, 119750. https://doi.org/10.1016/j.epsl.2025.119750
3. Venditti, J. G. (2026). “Morphodynamics of Bedrock Rivers.” *Annual Review of Earth and Planetary Sciences*, 54, 209–337. https://doi.org/10.1146/annurev-earth-040523-023051
4. Pourteimouri, P. et al. (2025). “Numerical modelling of airflow and sediment transport patterns over Aeolian coastal sand dunes: Effects of dune slope and wind direction.” *Geomorphology*, 486, 109883. https://doi.org/10.1016/j.geomorph.2025.109883
5. Guthrie, R. H. et al. (2026). “Improving predictions of rainfall-triggered debris flows using area-based probability intensity curves.” *Landslides*. https://doi.org/10.1007/s10346-026-02755-4
6. Wang, J. et al. (2025). “Untangling the interplay among tectonics, climate, and erosion in the Himalayas using landscape evolution modeling.” *Earth and Planetary Science Letters*, 658, 119305. https://doi.org/10.1016/j.epsl.2025.119305
7. Delaney, I. et al. (2025). “Drivers of global glacial erosion rates.” *Nature Geoscience*, 18, 732–739. https://www.nature.com/articles/s41561-025-01747-8
8. Zhang, T. et al. (2026). “Ecohydrological and geomorphological importance of glacial lakes.” *Earth-Science Reviews*, 273, 105356.
9. “Permafrost Mass Wasting in Ice-Rich Landscapes: Recent Advances (2013 to 2024) on Mechanisms, Dynamics and Impacts.” *Permafrost and Periglacial Processes* (2025), 37, 284–304. https://doi.org/10.1002/ppp.70015
10. “Understanding Karst collapse mechanism with triggering factors and present approach – a review.” (2026).
11. “Low sediment retention efficiency limits delta formation in tectonically confined high-energy coastal systems.” *Earth Surface Processes and Landforms* (2026), e70304. https://doi.org/10.1002/esp.70304
12. Nienhuis, J. H. et al. (2026). “Global River Sediment Retention on Delta Plains.” *AGU Advances*, 7(7), e2026AV002503. https://doi.org/10.1029/2026AV002503
13. Wang, J. et al. (2025). “Response time of global deltas to changes in fluvial sediment supply.” *Nature Communications*, 16, 5573. https://doi.org/10.1038/s41467-025-60531-9
14. Ohenhen, L. O. et al. (2026). “Global subsidence of river deltas.” *Nature*, 649, 894–901. https://doi.org/10.1038/s41586-025-09928-6
15. Remondo, J. et al. (2024). “Human-driven global geomorphic change.” *Geomorphology*, 457, 109233. https://doi.org/10.1016/j.geomorph.2024.109233
16. “A 7000-year record of human influence on Global River Deltas: Geomorphology, stratigraphy, the Anthropocene overprint and future.” *Earth-Science Reviews* (2025), 271, 105302.

*This document is research and architecture guidance. It does not claim that dynamic terrain deformation, a conserved sediment ledger, process-domain classification, river incision, glacial erosion, dune migration, karst evolution, landslide runout or coastal morphodynamics have been implemented, tested or calibrated in Seedrift.*
