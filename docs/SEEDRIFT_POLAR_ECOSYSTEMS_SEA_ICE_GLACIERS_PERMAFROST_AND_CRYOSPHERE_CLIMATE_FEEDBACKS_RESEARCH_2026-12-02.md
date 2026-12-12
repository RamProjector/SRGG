# Seedrift Research: Polar Ecosystems, Sea Ice, Glaciers, Permafrost and Cryosphere–Climate Feedbacks

**Date:** 2026-12-02  
**Branch:** feature/biome-ground-cover-instancing  
**Status:** Research and architecture proposal; not a claim of runtime implementation.

## Executive synthesis

The cryosphere is a coupled planetary subsystem, not a collection of frozen surface materials. Snow, seasonal lake and river ice, sea ice, glaciers, ice sheets, ice shelves, permafrost and ground ice have different geometries, mass balances, mechanics, thermal regimes and ecological roles. They exchange heat, freshwater, salt, sediment, carbon and organisms with the atmosphere, ocean, lithosphere, hydrosphere and biosphere.

Seedrift should use a shared cryosphere domain with distinct process models and explicit exchange contracts. A single global ice amount or temperature threshold cannot represent floating sea ice, grounded glacier ice, marine ice shelves, snowpack and frozen soil. Each requires distinct state while all transfers reconcile through shared ledgers.

The central pathways are:
1. Sea ice changes ocean heat and salt exchange; freezing rejects salt and melting freshens and stratifies surface waters.
2. Sea ice changes atmospheric heat and moisture exchange through insulation, albedo, leads, roughness and melt ponds.
3. Ocean heat can melt ice shelves from below; thinning and loss of buttressing can accelerate grounded ice discharge.
4. Grounded land-ice loss adds water to the ocean; floating sea-ice melt has negligible direct sea-level effect.
5. Permafrost thaw changes soil structure, drainage, microbial decomposition, vegetation and CO2/CH4 fluxes.
6. Snow and sea ice regulate light, habitat, primary production, breeding, migration and predator–prey interactions.
7. Glaciers erode, transport and deposit sediment; freeze–thaw changes rock fracture, slope stability, coastlines and river sediment loads.

A 2026 synthesis combining 42 independent estimates found Greenland and Antarctica together lost 11,309 ± 565 billion tonnes of ice between 1979 and 2023, with glacier dynamical imbalance responsible for 84% of the loss in that analysis. This demonstrates why ice-sheet mass balance cannot be represented by surface temperature or surface melt alone. [Nature Scientific Data, 2026](https://www.nature.com/articles/s41597-026-08088-0)

## 1. System boundaries and polar geography

### 1.1 Distinct reservoirs

- Snowpack: atmospheric snow accumulated on land or sea ice; porous, compressible and metamorphic.
- Seasonal ground frost: shallow freezing of soil and pore water, often reversible each year.
- Permafrost: ground that remains at or below 0°C for at least two consecutive years; it may contain ice, liquid brine, unfrozen water films, minerals and organic matter.
- Active layer: the surface layer above permafrost that thaws seasonally and refreezes.
- River/lake ice: freshwater ice with properties distinct from sea ice.
- Sea ice: frozen seawater floating at the ocean surface; saline, mobile and mechanically fractured.
- Glacier: perennial land ice that deforms and flows under gravity.
- Ice sheet: continental-scale grounded ice mass with large-scale flow and drainage basins.
- Ice shelf: floating extension of grounded ice, attached to coastlines or pinning points.
- Iceberg: detached floating ice mass calved from a glacier or ice shelf.
- Ground ice: pore ice, segregated ice, ice lenses, ice wedges and massive ice within soil, sediment or rock.

These reservoirs are not interchangeable. Their mass can move between reservoirs, but transfers must preserve the correct physical interpretation.

### 1.2 Arctic and Antarctic are not symmetric

The Arctic is an ocean basin surrounded by continents, with extensive land permafrost, boreal and tundra ecosystems, large river discharge, a halocline and connections to the North Atlantic and Pacific gateways. Arctic sea ice has become thinner and younger, with a large seasonal component.

Antarctica is a continent surrounded by the Southern Ocean. Its sea ice is influenced by circumpolar winds, ocean fronts, coastal polynyas, shelf geometry and regional circulation. Antarctica has a continental ice sheet, large floating ice shelves, ice-free coastal oases and distinct terrestrial and marine ecosystems. Its exposed permafrost is not comparable in extent to Arctic permafrost.

Do not use one generic polar-biome preset. Regional parameters must reflect geography, circulation, elevation, substrate, ice-shelf geometry and species assemblages.

## 2. Sea-ice formation and thermodynamics

### 2.1 Nucleation and growth

Seawater freezes near -1.8°C depending on salinity and pressure. Cooling can generate frazil crystals in turbulent water; crystals aggregate into grease ice and nilas, then consolidate into continuous sheets. Wind and waves create fragmented, rougher ice. Calm sheltered waters may form smoother congelation ice.

Ice exchanges heat with air and ocean. Freezing releases latent heat; further growth slows as ice thickens because ice and snow insulate the ocean from cold air. Snow cover can strongly suppress basal growth.

### 2.2 Brine rejection and salt transport

Most dissolved salts are excluded from the ice crystal lattice and concentrated in brine inclusions and channels. Brine drains over time through gravity, brine channels, flushing and mechanical processes. Dense, cold brine-enriched water can sink and contribute to local water-mass formation and ventilation.

The salt ledger must account for:
- salt retained in young-ice brine;
- brine drainage into underlying seawater;
- salt export with drifting ice;
- freshwater release during melt;
- changes in mixed-layer salinity.

Sea-ice formation is not a pure freshwater phase change. Brine rejection can promote convection and dense shelf-water formation, but the outcome depends on bathymetry, stratification, winds, mixing and exchange with deeper water.

### 2.3 Ice categories and internal structure

Represent sea ice using categories or distributions:
- open water and leads;
- new and young ice;
- thin and thick first-year ice;
- multiyear ice;
- ridged and deformed ice;
- landfast ice;
- mobile pack ice;
- seasonal snow-covered ice.

A grid cell can store fractional area by category, mean thickness, snow depth, surface temperature, bulk salinity, age class, melt-pond fraction and deformation state. Fractions must remain bounded and sum consistently with total concentration.

### 2.4 Snow on sea ice

Snow is an insulator and high-albedo surface. It slows heat transfer through the ice and delays basal growth. Heavy snow can depress thin ice below sea level, flood the snow with seawater and form saline slush or snow ice. This is particularly relevant in parts of Antarctica with thin ice and substantial snowfall.

Snow depth must remain distinct from ice thickness. Snow affects thermal resistance, loading, surface energy and melt timing.

### 2.5 Melt ponds and albedo

Meltwater pools in surface depressions and lowers effective albedo. Ponds absorb more solar energy than snow-covered ice, accelerating melt and potentially increasing pond coverage. Leads and open water absorb still more solar energy.

Pond coverage depends on ice topography, snow, drainage, permeability, melt rate and refreezing. Calculate effective albedo from fractions of snow, bare ice, ponds and open water rather than applying one polar albedo.

### 2.6 Leads, ridges and mechanical deformation

Wind and ocean currents move ice. Divergence opens leads; convergence and compression create rafting and ridging. Shear fractures ice and changes floe arrangement. Ridging redistributes ice mass into keels and sails, increasing local thickness and mechanical resistance without creating new ice mass.

A full viscous-plastic or elastic-viscous-plastic solver is expensive. A coarse model can:
- advect concentration and category area with regional drift;
- estimate divergence, convergence and shear;
- transfer mass between level and deformed categories;
- open leads under divergence;
- increase ridge fraction under compression;
- conserve ice volume and area.

Do not generate ridges independently at random; deformation should respond to wind, currents, coastlines and neighboring ice.

### 2.7 Drift, export, fast ice and polynyas

Sea ice moves under atmospheric drag, ocean drag, Coriolis effects, internal stress and coastline constraints. Landfast ice is attached to the coast or grounded on shallow features; mobile pack ice drifts and exports ice between basins. Ice transport redistributes freshwater, heat insulation and age.

Polynyas are recurrent open-water areas within otherwise ice-covered regions. They form through wind-driven divergence or ocean heat and can be important for air–sea exchange, dense-water formation, primary production and wildlife access. Marginal ice zones have strong wave–ice, light, mixing and ecological gradients. Polynyas should emerge from forcing and circulation rather than exist only as static map decorations.

## 3. Arctic–Antarctic differences and observed change

Arctic sea ice has a long-term decline in extent and thickness, with loss of older multiyear ice and increased mobility. NSIDC reported a 2026 September minimum of 4.60 million km², tied for tenth lowest in the satellite record; the last twenty years were the twenty lowest minima in that record. [NSIDC 2026 minimum](https://nsidc.org/news-analyses/news-stories/arctic-sea-ice-has-reached-minimum-extent-2026-antarctic-sea-ice-maximum-most-likely-reached-well)

Antarctic sea ice has shown substantial interannual variability and a shift to persistently low extents since 2016. NSIDC reported a likely 2026 maximum of 17.59 million km² on September 14, the third lowest maximum in the satellite record if the estimate holds. [NSIDC 2026 analysis](https://nsidc.org/sea-ice-today/analyses/arctic-zigs-antarctic-zags)

Do not infer identical mechanisms from similar extent anomalies. The poles have different ocean geometries, wind regimes, freshwater inputs, ice shelves, stratification and circulation.

The 2026 review of sea-ice properties emphasizes that sea ice covers only a fraction of the global ocean but strongly affects planetary energy balance; changes in properties and processes matter beyond area alone. [Nature Reviews Earth & Environment, 2026](https://www.nature.com/articles/s43017-026-00816-9)

Metrics that must remain distinct:
- Extent: area of ocean grid cells above a chosen ice-concentration threshold.
- Area: concentration-weighted ice-covered area.
- Volume: integrated concentration × thickness.
- Thickness distribution: fraction in each thickness category.
- Age: persistence across melt seasons.
- Snow depth: insulation and loading.
- Drift velocity: movement of ice mass.
- Deformation: ridging, rafting and lead formation.
- Seasonal timing: freeze-up, maximum, melt onset, minimum and freeze-up return.

Extent alone cannot show whether ice is thin or thick, young or old, mobile or landfast.

## 4. Snowpack, firn and terrestrial cryosphere

### 4.1 Snow accumulation and redistribution

Snow accumulation depends on precipitation phase, wind redistribution, sublimation, canopy interception, topography and surface roughness. Wind scours ridges and deposits deep drifts in lee zones. Forest canopies intercept snow, alter sublimation and redistribute meltwater.

Store snow water equivalent (SWE), depth, density, temperature profile, liquid water fraction, grain/metamorphic class and age. Depth and SWE are not equivalent because density changes through compaction and metamorphism.

### 4.2 Snow energy balance

Snow responds to incoming/outgoing shortwave radiation, longwave radiation, sensible and latent heat flux, ground heat, rain heat, internal conduction, melt, refreezing and sublimation. Fresh snow generally has high albedo; grain growth, soot/dust deposition, wetness and exposure of underlying vegetation or ground reduce reflectivity.

### 4.3 Firn and glacier accumulation zones

Firn is old snow that has survived at least one melt season and densified but has not yet become glacier ice. Firn compaction, meltwater percolation and refreezing influence surface elevation and conversion of snowfall into ice. Firn air content affects how much meltwater can refreeze before runoff occurs.

A glacier/ice-sheet surface mass balance model should distinguish snowfall, rain, sublimation, evaporation, wind erosion, melt, runoff and refreezing. A snow-depth threshold is not an adequate mass-balance model.

### 4.4 Seasonal frost and active layer

Soil freezing depends on water content, texture, organic layers, snow insulation, vegetation, topography and ground thermal properties. Ice formation changes hydraulic conductivity and soil strength; latent heat buffers temperature near phase change.

The active layer thaws in summer and refreezes in winter. Its thickness varies across terrain and year to year. The permafrost table is not a fixed depth; it responds to long-term surface energy and hydrology.

## 5. Permafrost, ground ice and abrupt thaw

### 5.1 Permafrost state

Permafrost is a thermal condition, not a synonym for permanently frozen water. Ground can remain below freezing while containing unfrozen liquid films, saline porewater and organic matter. Store vertical temperature, ice content, liquid water, salinity where relevant, organic carbon pools, mineral texture, porosity and active-layer depth.

### 5.2 Ground-ice types

Pore ice occupies soil voids. Segregated ice and ice lenses form through cryosuction. Ice wedges form through repeated thermal contraction cracking. Massive ice bodies and buried glacier ice can occur in sediments. Excess ground ice can cause major settlement when thawed.

Ground-ice abundance controls physical response. Ice-poor permafrost may become wetter or drain; ice-rich permafrost can collapse, form thermokarst and reorganize drainage.

### 5.3 Thermokarst and landscape reorganization

Thermokarst is terrain subsidence and deformation caused by thawing ground ice. It can create ponds and wetlands, drain lakes, destabilize slopes, expose old organic matter and change stream networks. It includes gradual settlement, thaw slumps, retrogressive thaw slumps, lake expansion, lake drainage and coastal erosion.

A causal sequence:
1. warming, fire, erosion or hydrologic disturbance increases ground heat;
2. excess ice melts;
3. soil volume collapses and surface elevation changes;
4. drainage pathways and ponding change;
5. exposed carbon decomposes or is transported;
6. vegetation and microbial communities reorganize;
7. new snow, water and vegetation feedbacks alter future ground temperature.

A scalar thaw percentage cannot represent this sequence.

### 5.4 Permafrost carbon feedback

Frozen soils store large organic carbon stocks accumulated under cold, often waterlogged conditions. Thaw can expose carbon to microbial decomposition. Aerobic decomposition tends to release CO2; anaerobic conditions can produce methane as well as CO2. The balance depends on water table, substrate quality, temperature, microbial communities, nutrient availability and transport.

Model particulate and dissolved organic carbon, microbial biomass/activity, oxygen/redox, water table and drainage, CO2 production, methane production/oxidation/ebullition, lateral carbon export by streams and coastal erosion, and fire-derived carbon. Avoid assigning a fixed methane fraction to all thawed soil.

### 5.5 Methane hydrate and deep pathways

Methane can be generated in anoxic thawed soils, released from lakes, transported through sediments or oxidized before reaching the atmosphere. Methane hydrates and deep geological methane systems have distinct pressure-temperature stability controls and must not be conflated with ordinary permafrost organic-carbon decomposition. Subglacial microbial carbon cycling exists, but the magnitude and fate of emissions are uncertain and site-dependent.

Treat poorly constrained hydrate or deep methane pathways as optional research-tier mechanisms with explicit uncertainty, not universal catastrophic bursts.

## 6. Glaciers and ice sheets

### 6.1 Glacier mass balance

A glacier gains mass through snowfall, wind deposition and refreezing, and loses mass through surface melt/runoff, sublimation, calving, basal melt and ice discharge. Local accumulation and ablation zones are connected by ice flow. A glacier can lose mass even if some high-elevation zones gain snow.

Store glacier-wide and elevation-band mass balance separately. Use a consistent water-equivalent convention when transferring mass to hydrology or sea-level systems.

### 6.2 Ice deformation and flow

Glacier ice deforms under gravitational stress. Flow depends on thickness, surface slope, temperature, crystal fabric, basal conditions and geometry. Basal sliding depends on bed roughness, water pressure, sediment and effective pressure. Ice streams are fast-flowing corridors within slower ice.

A regional model can approximate flow using shallow-ice or shallow-shelf formulations where appropriate, with simplified flowline models for glaciers and ice streams. Do not apply one approximation indiscriminately: shallow-ice is more appropriate for slow, thick grounded interiors; shallow-shelf better represents fast flow and floating shelves.

### 6.3 Grounding lines and marine ice sheets

The grounding line is the transition between ice grounded on bedrock and floating ice. Its position depends on ice thickness, bed elevation, ocean depth, basal traction and ice dynamics. Where bedrock deepens inland, retreat can potentially become self-sustaining under some conditions (marine ice-sheet instability), but outcomes depend on geometry, buttressing, pinning points, lateral drag and feedbacks.

Grounding-line migration should be a high-fidelity regional process, not a random glacier-retreat animation.

### 6.4 Ice shelves and buttressing

Ice shelves float but can resist or buttress grounded ice flow through sidewalls, islands, pinning points and internal stresses. Ocean-driven basal melt thins shelves; fracture and calving can reduce area and buttressing. Loss of buttressing can accelerate upstream grounded ice flow and discharge.

Floating ice-shelf melt does not directly raise sea level like grounded ice loss because the shelf already displaces seawater. Its indirect effect on grounded discharge can be substantial.

### 6.5 Basal melt and ocean heat delivery

Warm ocean water can enter shelf cavities and melt ice shelves from below. Basal melt depends on ocean temperature relative to local freezing point, salinity, pressure, circulation, cavity geometry, turbulence and boundary-layer exchange. Fresh meltwater can rise along the ice base, entrain warmer water and affect cavity circulation.

Model a shelf cavity as a regional exchange volume or boundary layer rather than resolving a full ocean cavity everywhere. Couple basal melt to ocean heat and freshwater ledgers.

### 6.6 Surface hydrology

Surface meltwater can collect in supraglacial lakes, drain through crevasses and moulins, travel through englacial conduits and reach the bed. Basal water can alter effective pressure and sliding, but responses are spatially and seasonally variable; more surface melt does not imply uniform acceleration.

Represent surface meltwater storage, drainage, refreezing, englacial transfer and basal discharge separately at higher fidelity.

### 6.7 Calving and iceberg lifecycle

Calving depends on crevasse depth, ice thickness, water depth, stress, mélange, sea ice, ocean forcing and geometry. Icebergs drift, melt, fragment and release freshwater and sediment.

A bounded iceberg cohort can track mass, dimensions, drift, melt, fragmentation and grounding. Iceberg melt contributes freshwater and, where evidence supports it, iron/nutrients to marine systems.

## 7. Ice–ocean–atmosphere coupling

### 7.1 Surface energy and insulation

Sea ice suppresses direct air–sea heat and moisture exchange. Leads expose open water and can release substantial heat and moisture into cold air. Ice concentration, thickness, snow cover and lead fraction control effective exchange.

### 7.2 Ocean stratification and freshwater

Sea-ice melt, glacier runoff, iceberg melt and river discharge add freshwater. Brine rejection adds dense saline water. These processes influence mixed-layer depth, halocline strength, vertical mixing, nutrient availability and deep-water formation.

Track freshwater by source and location. The same volume delivered at a shelf edge, fjord, surface mixed layer or deep cavity can have different consequences.

### 7.3 Overturning circulation

High-latitude water-mass formation is influenced by heat loss, salinity, sea-ice processes, wind, bathymetry and mixing. Freshwater can increase stratification and reduce surface density, but circulation response is regional and model-dependent.

Do not encode a deterministic global “meltwater shuts down circulation” switch. Use density, buoyancy, stratification and transport anomalies with uncertainty.

### 7.4 Clouds, aerosols and boundary layers

Polar cloud phase, aerosols, humidity inversions and stable boundary layers influence longwave radiation and surface energy. Sea-ice loss changes moisture availability and roughness. Snow/ice surfaces influence aerosol deposition and radiative absorption. Cloud feedback signs vary by season, cloud phase and surface state.

A global climate model is outside local game simulation scope. Seedrift can approximate local feedbacks through regional surface-energy budgets, clearly separating these from a validated atmospheric circulation model.

### 7.5 Polar amplification

Warming can be amplified through snow/ice albedo feedback, lapse-rate effects, atmospheric/oceanic heat transport, cloud feedbacks and changes in heat storage. Albedo is important but not the only mechanism. Avoid a single polar-amplification multiplier.

## 8. Polar ecosystems and food webs

### 8.1 Light and seasonal timing

Polar photoperiod includes long periods of daylight and darkness. Light controls photosynthesis, migration, reproduction and seasonal behavior. Snow and sea ice regulate underwater light. Seasonal calendars should use latitude, solar geometry, local topography and ice cover rather than generic seasons.

### 8.2 Sea-ice algae and phytoplankton

Ice-associated algae grow within brine channels and at the ice underside. They can provide early-season food before or during open-water blooms. Production depends on light transmission, snow depth, ice structure, nutrients, temperature and grazing. Melt can release cells and nutrients.

Open-water phytoplankton blooms respond to light, stratification, nutrients, grazing and ice retreat. Timing and species composition matter: bloom shifts can create mismatch with zooplankton and larval consumers.

### 8.3 Arctic marine food webs

Arctic systems include ice algae, phytoplankton, copepods, amphipods, krill, fish, seabirds, seals, whales and polar bears. Species differ in dependence on sea ice, migration, prey and habitat. Ice loss can reduce access to ice-associated prey, change predator travel costs and shift prey distributions. Human activity, underwater noise, contaminants and disease can compound climate stressors.

### 8.4 Antarctic marine food webs

Antarctic systems include ice algae, phytoplankton, copepods, krill, fish, penguins, seals and whales. Krill are a key trophic link and contribute to carbon cycling. Sea ice influences habitat and winter food availability, but responses vary regionally and seasonally.

A 2026 study finds regional and seasonal differences in climate-signal emergence across sea ice, phytoplankton, krill, fish and penguins; some higher-trophic responses may emerge before clear signals in lower-trophic indicators. [Nature Climate Change, 2026](https://www.nature.com/articles/s41558-026-02561-9)

A 2024 review highlights sea ice control of light, mixing, freshwater balance and physical habitat, with consequences propagating through plankton, krill and higher consumers. [Antarctic pelagic ecosystems review](https://doi.org/10.1016/j.tree.2024.08.007)

### 8.5 Trophic cascades and mismatch

Polar food webs can be relatively short, so changes at the base can cascade rapidly. But the response is not universal collapse: species differ in flexibility, migration, prey switching and regional refugia. Model primary production and composition, zooplankton/krill phenology, fish recruitment, predator condition and reproduction, migration, habitat access, seasonal mismatch and recruitment failure.

### 8.6 Polar terrestrial ecology

Arctic tundra includes mosses, lichens, graminoids, dwarf shrubs and shrubs. Warming can alter growing seasons, shrub cover, snow trapping, soil insulation, albedo, evapotranspiration and habitat structure. Treeline shifts and shrubification are constrained by soils, disturbance, moisture, seed dispersal and herbivory.

Antarctic terrestrial ecosystems are patchier and concentrated in ice-free coastal regions and islands, including microbial mats, lichens, mosses, algae and invertebrates. They are not a mirror of Arctic tundra.

### 8.7 Wildlife life histories

Polar species depend on tightly timed breeding, molting, migration and feeding windows. Species models need seasonal resource requirements and habitat suitability, not just temperature tolerance. Sea ice can be a platform, refuge, hunting surface, breeding substrate or migration barrier depending on species.

## 9. Coastal, geomorphic and freshwater consequences

### 9.1 Sea-level contribution and fingerprints

Grounded ice loss adds water to the ocean and raises global mean sea level. Regional change differs because of gravitational attraction, Earth rotation, crustal deformation, ocean dynamics and glacial isostatic adjustment. Ice loss can reduce local gravitational attraction and produce sea-level fall near the source even while far-field regions experience larger rises.

A game-scale model can use global equivalent sea-level contribution plus regional fingerprint coefficients or low-resolution fields. Do not assume identical rise at every coastline.

### 9.2 Glacial isostatic adjustment

The solid Earth deforms under ice loading and rebounds after unloading. Response is delayed and depends on lithospheric thickness and mantle viscosity. It affects relative sea level, coastlines, drainage and gravity. For long-timescale worlds, represent it as slow geological state, not instantaneous terrain offset.

### 9.3 Glacial erosion and sediment

Glaciers abrade and quarry bedrock, transport sediment and deposit moraines, outwash, tills and glaciofluvial sediments. Meltwater channels reorganize drainage. Sediment delivery affects deltas, coastal turbidity, nutrient transport and habitat.

### 9.4 Permafrost coastlines

Thawing ground ice, wave action, sea-level rise and storm surges can accelerate Arctic coastal erosion. Eroded carbon and sediment enter coastal waters and can be mineralized, buried or transported. Coastal retreat can alter estuaries, lagoons and habitat.

### 9.5 Meltwater and river regimes

Glacier-fed rivers have seasonal discharge driven by snowmelt, ice melt, rainfall and storage. Permafrost thaw can increase or decrease drainage depending on ground-ice content, topography and connectivity. Rivers should receive water from snow, glacier, ice-sheet and permafrost stores through explicit runoff pathways.

## 10. Disturbance and compound extremes

Important disturbances include extreme melt seasons, rain-on-snow, winter warm spells and midwinter melt–refreeze, snow drought, anomalous snowfall, sea-ice breakup/freeze-up anomalies, coastal storm surge and wave attack, glacier lake outburst floods, ice-dammed lake drainage, permafrost thaw slumps, tundra/boreal wildfire and marine heatwaves.

Compound events should emerge from shared state. A warm summer can increase snow/ice melt, freshwater delivery, soil thaw, vegetation stress and fire risk. A storm can redistribute sea ice, expose open water, drive coastal erosion and affect wildlife access. Independent hazard rolls miss the causal chain.

## 11. Quantitative model families

### 11.1 Sea-ice thermodynamics

Use an energy balance across atmosphere, snow, ice and ocean: surface radiation and turbulent fluxes, snow/ice conduction, latent heat of freezing/melting, ocean basal heat flux and salinity-dependent freezing point. A zero-layer model is a first tier; multilayer thermodynamics is higher fidelity. Thickness change must be limited by available energy and mass.

### 11.2 Sea-ice dynamics

Candidate models include Lagrangian floe advection, Eulerian concentration/thickness transport, viscous-plastic or elastic-viscous-plastic rheology at higher fidelity, and reduced-order stress/deformation at world scale. Use conservative advection and track ice area and volume separately.

### 11.3 Snow and firn

Use multilayer enthalpy/temperature and water-equivalent state for high fidelity; degree-day or energy-index methods may be used for distant regions with explicit limitations. Firn compaction and refreezing are needed for credible ice-sheet surface mass balance.

### 11.4 Permafrost thermal–hydrology–carbon

Couple one-dimensional vertical heat conduction with phase change; liquid/ice water movement; active-layer depth and ground-ice fraction; soil carbon pools and microbial decomposition; oxygen/redox and methane production/oxidation; and surface elevation/thermokarst transitions. Reduced models can use vertical soil layers; detailed thaw slumps should be event-based local patches.

### 11.5 Glacier and ice-sheet dynamics

Candidate tiers: empirical mass-balance/volume response for distant regions; elevation-band mass balance and flowline for regional glaciers; shallow-ice/shallow-shelf approximations for selected ice-sheet domains; higher-order stress and grounding-line models only in high-fidelity study regions. Separate surface mass balance, basal mass balance and ice discharge. Include firn corrections when converting volume to mass.

### 11.6 Polar food webs

Use functional groups and stage-structured populations. Seasonal production, recruitment, mortality, prey availability and habitat suitability respond to light, ice, temperature and nutrients. Constrain trophic transfers to avoid creating energy or biomass.

### 11.7 Sea level and solid Earth

Track grounded ice mass loss and convert to global equivalent sea-level contribution. Add regional fingerprints and slow isostatic adjustment in appropriate tiers. Floating sea ice and shelves must not be counted as grounded-ice contribution.

## 12. Proposed Seedrift cryosphere architecture

### 12.1 Domain modules

Proposed modules:
- CryosphereController: regional orchestration, deterministic scheduling and sampling API.
- SeaIceModel: concentration, thickness categories, snow, salinity, drift and deformation.
- SnowpackModel: land snow, SWE, density, temperature, melt and refreezing.
- PermafrostModel: ground thermal state, active layer, ground ice, hydrology and carbon.
- GlacierModel: glacier geometry, mass balance, flow and calving.
- IceSheetModel: ice-sheet mass balance, drainage basins, ice streams and grounding lines.
- IceShelfModel: shelf geometry, buttressing, basal melt and calving.
- PolarEcologyModel: ice algae, plankton, krill/copepod groups, tundra vegetation and habitat effects.
- SeaLevelModel: grounded-ice contribution, regional fingerprints and isostatic response.

These are proposals, not claims that these scripts exist.

### 12.2 Ownership contracts

| State | Authoritative owner | Consumers |
|---|---|---|
| Air temperature, wind, radiation, precipitation | Atmosphere/weather | Snow, sea ice, glacier, permafrost |
| Ocean temperature, salinity, currents, mixed layer | Marine/ocean domain | Sea ice, ice shelves, ecology |
| Snow water equivalent and snow enthalpy | Snowpack/cryosphere | Hydrology, vegetation, glacier |
| Sea-ice area, volume, drift, brine | SeaIceModel | Ocean, atmosphere, polar ecology |
| Ground temperature, ground ice, active layer | PermafrostModel | Soil, hydrology, geology, ecology |
| Glacier/ice-sheet grounded mass and flow | Glacier/IceSheetModel | Hydrology, sea level, geology |
| Ice-shelf floating mass and buttressing | IceShelfModel | Ocean, ice sheet, sea level |
| Soil carbon and microbial pools | Soil domain | Atmosphere, hydrology, vegetation |
| Species/population state | Ecology/fauna | Cryosphere habitat queries |
| Global/regional sea-level response | SeaLevelModel | Coastal hydrology, terrain, marine |

No downstream consumer should independently modify another domain's authoritative state.

### 12.3 Exchange contracts

Use typed transfer records:
- SnowfallTransfer: location, water-equivalent mass, density, temperature and source.
- SnowmeltRunoffTransfer: meltwater mass, sensible heat and dissolved load.
- SeaIceGrowthTransfer: ocean water mass, salt retained, brine rejected and latent heat.
- SeaIceMeltTransfer: freshwater mass, salt release, melt heat and location.
- IcebergMeltTransfer: freshwater, sediment and optional nutrient release.
- GlacierRunoffTransfer: meltwater, sediment and dissolved carbon/nutrients.
- BasalMeltTransfer: ice-shelf mass loss, freshwater and heat exchange.
- GroundThawTransfer: ground-ice melt, liquid water, subsidence and exposed substrate.
- CarbonFluxTransfer: CO2, CH4, DOC, POC and burial/export terms.
- GroundedIceDischargeTransfer: ice mass crossing a grounding-line boundary.
- SeaLevelContributionTransfer: grounded-ice mass converted to ocean-volume equivalent.

Every transfer needs stable source/destination IDs, simulation time, units and an idempotency or sequence key.

### 12.4 Conservation ledgers

**Water:** precipitation, snow, soil water, ground ice, rivers, lakes, groundwater, sea ice, glaciers, ice sheets, shelves, ocean and atmospheric vapor.

**Salt:** ocean salt, sea-ice brine, brine drainage, meltwater dilution and shelf-water export.

**Energy:** shortwave, longwave, sensible, latent, conductive, geothermal and ocean heat fluxes.

**Carbon:** vegetation, litter, soil organic matter, permafrost pools, dissolved/particulate export, methane, CO2, marine biomass and burial.

**Sediment:** glacial erosion, suspended load, bed load, coastal erosion, deposition and export.

**Ice mass:** snow, sea ice, glacier ice, grounded ice sheet, floating shelf and iceberg cohorts.

A melt event moves mass from ice to liquid water; it does not create water. Brine rejection moves salt. Gas release reduces the source carbon pool. Transfers must be explicit.

### 12.5 Deterministic coupling order

Proposed regional sequence:
1. Read frozen atmospheric and ocean boundary snapshots.
2. Update precipitation phase and snow accumulation.
3. Solve snow/ice surface energy and phase change.
4. Update sea-ice drift and deformation using wind, currents and coast constraints.
5. Update brine rejection, meltwater and ocean freshwater/salt transfers.
6. Update glacier and ice-sheet surface mass balance.
7. Update ice flow, grounding line and calving at slower cadence.
8. Update ice-shelf basal exchange using ocean heat.
9. Update permafrost enthalpy, active layer and ground-water phase.
10. Resolve thermokarst events under bounded work budgets.
11. Transfer meltwater, runoff and sediment into hydrology.
12. Update soil carbon and greenhouse-gas fluxes.
13. Update polar primary production, food-web resources and habitat.
14. Reconcile ledgers and publish immutable regional snapshots.

Avoid circular same-step dependencies. Use prior-step or predictor-corrector boundary values where necessary.

### 12.6 Multi-rate simulation

- Active local weather and surface melt: seconds to minutes.
- Sea-ice drift and regional ocean exchange: minutes to hours.
- Snow metamorphism and soil thermal profiles: hours to days.
- Glacier/ice-sheet flow and mass balance: days to seasons.
- Permafrost carbon and vegetation transitions: days to years.
- Isostatic adjustment and long-term landscape change: years to centuries.

Use deterministic accumulators and fixed update windows. Cap active regions, soil columns, cavities, event queues and cohorts. Dormant regions should advance analytically or with bounded coarse steps while preserving mass balance.

### 12.7 Fidelity tiers

- Tier 0: latitude, elevation, climate envelope, seasonal snow probability and broad ice/permafrost presence.
- Tier 1: snow water equivalent, seasonal sea-ice fraction, glacier mass balance, active-layer estimate and coarse freshwater/carbon fluxes.
- Tier 2: multi-category sea ice, layered snow/soil enthalpy, thermokarst events, glacier flowlines, ice-shelf cavity exchange and local food webs.
- Tier 3: detailed sea-ice rheology, high-order ice flow, grounding-line migration, coupled ocean-cavity circulation, explicit microbial carbon pathways and spatial polar food webs.

Tier changes must transfer state conservatively. Promoting a coarse region to detailed simulation must initialize local subgrid state from regional totals, not duplicate mass.

## 13. Integration with current Seedrift foundations

The repository context describes existing systems for deterministic regional simulation, seeded planetary climate/moisture/elevation/biome sampling, a simplified weather controller, a regional atmosphere controller with gas transport and precipitation, and regional hydrology/ecology state. These are foundations, not a complete cryosphere model.

### Atmosphere

Consume temperature, wind, radiation and precipitation as boundary conditions; return surface heat/moisture and greenhouse-gas fluxes; receive CO2/CH4 from thawed soil; allow ice concentration and leads to modify surface exchange. The current atmosphere is a regional approximation, not a validated polar boundary-layer or global climate model.

### Hydrology and soil

Hydrology should own routed liquid-water movement; cryosphere owns phase and frozen-store state. Snowmelt, glacier runoff, ground-ice melt and iceberg melt enter hydrology through explicit transfers. Soil owns organic matter and microbial carbon pools; permafrost supplies temperature, phase and thaw exposure.

### Marine and ocean

Marine owns ocean temperature, salinity, currents and water-mass state. Cryosphere supplies sea-ice boundary conditions, brine/freshwater fluxes, iceberg melt and ice-shelf exchange. Avoid duplicate ocean-temperature or salinity authorities.

### Geology and terrain

Geology owns substrate, bedrock and long-term tectonic/geomorphic properties. Cryosphere contributes glacial erosion, sediment transport, frost weathering, ground-ice subsidence and coastal thaw events. Terrain deformation should be event-driven and bounded.

### Vegetation and fauna

Vegetation receives snow depth, soil freeze/thaw, growing-season length, water availability and disturbance. Fauna receives habitat suitability, seasonal access, prey resources and ice-platform state. Species should not infer sea-ice conditions from a generic biome label.

### Region simulation and persistence

Cryosphere state should use deterministic region IDs and serializable snapshots. Save data should version each model state and support migration from worlds without cryosphere records. Do not serialize transient render objects or full-resolution research arrays into ordinary saves.

## 14. Illustrative state contracts

These are sketches, not existing code. Use SI units internally and document conversions at system boundaries. Store conserved extensive quantities alongside intensive properties.

Sea-ice regional state should include category concentration, category thickness, snow water equivalent, melt-pond fraction, surface temperature, bulk salinity, drift velocity, lead fraction, ridge fraction, landfast fraction, age distribution and schema version.

Permafrost column state should include layer thickness, temperature, liquid water, ice water, organic carbon, microbial carbon, oxygen/redox state, active-layer depth, excess ground-ice fraction, surface-elevation offset and schema version.

Glacier basin state should include grounded ice mass, snowfall accumulation, surface melt, refrozen meltwater, basal melt, discharge, mean thickness, surface velocity, grounding-line position and schema version.

## 15. Numerical stability, uncertainty and failure modes

Common failures:
- negative snow, ice, water or carbon pools;
- sea-ice concentration above one or category fractions that do not sum correctly;
- thickness changing without corresponding volume change;
- counting floating ice melt as sea-level rise;
- treating snow depth as water equivalent;
- ignoring snow insulation in ice growth;
- freezing seawater without salt rejection;
- moving ice mass without freshwater and heat consequences;
- permafrost thaw without phase-change latent heat;
- methane release without carbon-pool depletion;
- thermokarst subsidence without ground-ice accounting;
- glacier runoff without glacier mass loss;
- counting ice discharge as both calving and grounding-line flux;
- applying global mean sea-level rise identically at every coastline;
- applying Arctic ecosystem parameters to Antarctic communities;
- turning uncertainty into deterministic catastrophe triggers.

Controls:
- conservative flux limiters;
- positivity-preserving updates;
- category normalization with residual accounting;
- timestep adaptation around phase transitions;
- bounded event generation;
- unit-aware interfaces;
- deterministic seeded uncertainty where stochasticity is needed;
- uncertainty intervals and confidence flags for poorly constrained processes.

## 16. Calibration and data requirements

Reference data families:
- NSIDC Sea Ice Index, concentration, age, drift and thickness products;
- satellite altimetry and gravimetry for ice-sheet mass/elevation;
- IMBIE reconciled Greenland and Antarctic mass balance;
- NASA IceBridge and ICESat-2 elevation/thickness observations;
- Copernicus Climate Change Service ice-sheet and sea-ice indicators;
- ERA5 atmospheric reanalysis and polar surface-energy fields;
- ocean reanalyses and hydrographic profiles for shelf and upper-ocean conditions;
- permafrost borehole temperature networks and active-layer monitoring;
- GTN-P and CALM permafrost/active-layer observations;
- Arctic carbon flux, eddy-covariance and soil-carbon datasets;
- glacier mass-balance monitoring networks;
- polar ecological time series for sea-ice algae, krill, plankton, fish, seabirds and mammals.

Calibration must separate parameter fitting from independent evaluation. Match multiple observables, not only ice extent: thickness, age, drift, snow depth, mass balance, surface elevation, runoff, active-layer depth and carbon flux.

## 17. Research-to-implementation sequence

1. Establish shared units, region identifiers, deterministic clocks and transfer-ledger conventions.
2. Add seasonal snow stores and snowmelt transfers to existing hydrology.
3. Add reduced sea-ice concentration/thickness/snow coupled to ocean boundary conditions.
4. Add permafrost thermal columns and ground-ice phase change, initially without methane complexity.
5. Add carbon decomposition and CO2/CH4 fluxes after soil-carbon ownership and conservation are explicit.
6. Add glacier elevation-band mass balance and runoff.
7. Add iceberg cohorts and coastal freshwater exchange.
8. Add regional ice-shelf basal melt and grounding-line flow where geometry justifies it.
9. Add polar primary production and functional food-web groups.
10. Add higher-fidelity local patches for thermokarst, sea-ice deformation, glacier flow and polar habitat dynamics.
11. Integrate sea-level fingerprints and slow isostatic response after grounded-ice mass balance is credible.
12. Calibrate, profile and validate each tier before claiming physical fidelity.

This is a proposal. No runtime changes are made by this document.

## 18. Open research questions

- Which regional ocean heat pathways dominate basal melt for the represented ice-shelf geometries?
- What minimum sea-ice category structure captures thickness and age without excessive state cost?
- Which sea-ice rheology approximation remains stable at Seedrift regional resolution?
- How should snow redistribution interact with terrain and canopy without expensive particle transport?
- What vertical soil resolution preserves active-layer and carbon dynamics?
- How can abrupt thermokarst conserve water, carbon and sediment while modifying terrain?
- Which permafrost methane pathways are sufficiently constrained for simulation rather than optional scenario modeling?
- How should grounded ice discharge and regional sea-level fingerprints work in a finite game world?
- Which polar species groups provide the most important ecological consequences at each fidelity tier?
- How should uncertainty propagate across climate, cryosphere, hydrology and ecology?

## 19. Evidence and interpretation notes

The 2026 combined ice-sheet mass-balance dataset combines 42 independent estimates and partitions mass change into surface mass balance and ice dynamics. Its stated 1979–2023 combined loss is 11,309 ± 565 Gt. The study notes that its accounting does not include all ice-shelf thinning/retreat or grounded ice retreat below sea level in the same sea-level-contributing metric. Interpret the metric precisely. [Nature Scientific Data, 2026](https://www.nature.com/articles/s41597-026-08088-0)

NSIDC's sea-ice science material describes brine drainage, snow loading, melt ponds, thermodynamic growth and mechanical deformation. These processes justify separate snow, salt, heat and mechanical state. [NSIDC: Science of Sea Ice](https://nsidc.org/learn/parts-cryosphere/sea-ice/science-sea-ice)

A 2026 review of Arctic and Antarctic sea-ice properties emphasizes monitoring properties and processes beyond extent. [Nature Reviews Earth & Environment, 2026](https://www.nature.com/articles/s43017-026-00816-9)

A 2026 Antarctic ecosystem study reports regionally and seasonally distinct climate-signal emergence across sea ice and multiple trophic levels. [Nature Climate Change, 2026](https://www.nature.com/articles/s41558-026-02561-9)

A 2026 krill review emphasizes food-web and elemental-cycling roles while identifying substantial knowledge gaps. [ICES Journal of Marine Science, 2026](https://doi.org/10.1093/icesjms/fsag090)

## 20. Final architectural conclusions

1. Build a shared cryosphere domain but keep sea ice, snow, permafrost, glaciers, ice sheets and shelves as distinct process models.
2. Make water, salt, heat, ice mass, carbon and sediment explicit conserved ledgers.
3. Separate floating ice from grounded ice in all sea-level calculations.
4. Couple sea ice to ocean circulation, atmosphere, light and polar ecology.
5. Couple permafrost to soil structure, hydrology, microbial carbon, vegetation and geomorphology.
6. Couple glacier and ice-sheet mass balance to runoff, ocean discharge, sea level and terrain.
7. Use multi-rate deterministic simulation, coarse regional state and bounded high-fidelity patches.
8. Represent Arctic and Antarctic as distinct coupled systems with region-specific parameters and food webs.
9. Treat uncertainty as first-class state for poorly constrained processes; do not invent deterministic collapse thresholds.
10. Preserve a clear boundary between current Seedrift foundations and proposed cryosphere functionality.

**Implementation status:** research only. This document does not add or modify runtime systems and does not report tests, audits, parser checks or runtime validation.
