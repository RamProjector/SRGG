# Seedrift Planetary Atmospheric Circulation, Monsoons, Jet Streams, Storm Tracks and Extreme Weather Research

**Date:** 2026-12-02  
**Project:** Seedrift (SRGG)  
**Repository:** `RamProjector/SRGG`  
**Research status:** Scientific and architecture research; not an implementation claim  
**Scope:** Planetary circulation, rotating-fluid dynamics, thermal structure, pressure systems, monsoons, jet streams, planetary waves, storm tracks, tropical cyclones, atmospheric rivers, blocking, severe convection, compound extremes and climate variability.

---

## 1. Executive synthesis

Seedrift currently has a regional atmospheric approximation: seeded gas composition, regional winds, weather-state transitions, pressure and thermal-gradient influences, vertical atmospheric profiles, simplified cloud-water behavior, and deterministic regional scheduling. This is a foundation for local environmental state, not a planetary circulation model. A physically meaningful climate layer must explain how large-scale pressure gradients, planetary rotation, differential heating, ocean heat transport, land–sea contrasts, topography, moisture, and atmospheric waves organize regional wind and weather over seasons and years.

The recommended direction is a hierarchical circulation system:
1. A slowly evolving planetary climate state defines solar forcing, seasonal insolation, broad temperature gradients, pressure belts and circulation regimes.
2. A coarse atmospheric circulation field represents prevailing winds, jets, trade winds, monsoon flow, storm-track corridors and regional moisture transport.
3. Regional weather systems evolve within that background, responding to fronts, convection, topography, ocean state, humidity and stability.
4. High-impact events such as tropical cyclones, atmospheric rivers, severe convective storms and blocking episodes become bounded event objects with explicit lifecycle and resource budgets.
5. Local weather and the existing atmosphere controller consume the circulation field as boundary conditions rather than independently inventing wind and weather.

The key insight is that **weather is multiscale**. Daily storms are embedded in synoptic systems; synoptic systems are shaped by planetary waves and storm tracks; seasonal circulation is organized by the annual solar cycle, land–sea contrasts and ocean-atmosphere variability; long-term climate emerges from the planetary energy and water budgets. Seedrift can represent these scales with deterministic reduced-order fields and event objects rather than solving global three-dimensional fluid dynamics continuously.

Recent research emphasizes interactions across timescales and the difficulty of representing blocking and compound extremes. A 2026 review identifies persistent model challenges in blocking frequency, duration and geographic distribution, while highlighting Rossby-wave propagation, wave breaking, moist convection, cloud-radiative feedback and land–ocean coupling as important mechanisms. A 2026 global monsoon analysis reports that intraseasonal variability associated with the Madden–Julian Oscillation accounts for a substantial fraction of precipitation variability across monsoon subregions, illustrating why a fixed seasonal rain switch is inadequate. These findings support a model with interacting seasonal, intraseasonal and synoptic modes rather than independent random weather rolls. [1][2]

## 2. Existing Seedrift foundations and evidence boundaries

The known project foundation includes:
- Godot 4.3 with Compatibility renderer.
- `AtmosphereController` as an autoloaded regional atmospheric system.
- Seeded regional gas composition derived from planetary sampling, biome profiles and tectonic offsets.
- Regional wind seeded by planet seed and region, with storm state affecting wind.
- Neighbor diffusion and first-order upwind advection for atmospheric constituents.
- A separate `WeatherController` with weighted weather-state cycling (Clear, Rain, Storm, Spore Fog).
- Atmospheric surface, boundary and upper profiles with altitude interpolation and vertical exchange.
- Terrain-influenced wind, pressure and thermal gradients contributing to regional wind.
- Simplified cloud-water behavior, condensation/evaporation and precipitation accumulation routed to hydrology.
- Deterministic regional fixed-step simulation with bounded catch-up and work budgets.
- Regional atmosphere persistence and snapshot/restore.

These capabilities do not establish that the project already contains a global circulation solver, Coriolis-aware vector wind field, pressure-level dynamics, Hadley/Ferrel/Polar circulation cells, Rossby waves, jet streams, synoptic fronts, monsoon onset, tropical cyclone dynamics, atmospheric rivers, blocking regimes or climate projections.

### 2.1 Existing strengths

The current architecture offers useful prerequisites:
- Stable regional coordinates and seeded planetary fields.
- Deterministic regional update cadence.
- Existing wind and pressure/temperature concepts.
- Regional atmospheric transport and moisture state.
- Weather descriptors that can be replaced or conditioned by physically informed regimes.
- Hydrology and ocean/cryosphere research that provide downstream owners for precipitation and heat/water transfers.

### 2.2 Explicit limitations

Do not describe the current weather controller as a numerical weather prediction system or the current atmosphere as a general circulation model. The current wind field is a regional approximation. The weighted weather-state cycling is a gameplay regime mechanism, not evidence of dynamically generated synoptic weather. All large-scale circulation mechanisms in this document are proposed unless separately verified in runtime code.

## 3. Planetary energy forcing and climate boundary conditions

Atmospheric circulation begins with uneven energy input. Insolation varies with latitude, season, axial tilt, orbital geometry, time of day and planetary albedo. Surface and atmospheric heating differ across land, ocean, ice, vegetation and deserts because they have different heat capacities, moisture availability, roughness and radiative properties.

### 3.1 Solar geometry

A planetary climate layer should calculate:
- Solar declination from orbital phase and axial tilt.
- Day length by latitude and season.
- Solar zenith angle by latitude, longitude and time.
- Seasonal migration of maximum insolation.
- Polar day/night where axial tilt and latitude permit it.
- Eccentricity and precession only if long-timescale orbital climate is a gameplay objective.

The solar geometry should be deterministic and shared with the radiation system. Do not let weather, vegetation and cryosphere independently compute inconsistent seasons or solar forcing.

### 3.2 Surface energy contrast

Land generally responds more rapidly to seasonal heating than ocean because ocean heat capacity and vertical mixing distribute energy over depth. Soil moisture, vegetation, snow, ice and cloud cover alter surface energy partitioning. These contrasts drive monsoon circulations, coastal breezes, land–sea thermal gradients and regional pressure systems.

### 3.3 Planetary climate state

A reduced planetary state can include:
- Global mean and latitude-band temperature.
- Surface energy imbalance.
- Seasonal insolation anomaly.
- Land/ocean/ice area fractions by latitude band.
- Broad pressure belt positions.
- Ocean heat transport index.
- Atmospheric water vapor burden.
- Greenhouse-gas and aerosol forcing diagnostics.
- Climate regime and variability phase.

This state should evolve more slowly than local weather. It supplies boundary conditions to regional circulation, not direct per-frame wind commands.

## 4. Rotating planetary fluid dynamics

Planetary rotation organizes atmospheric motion through the Coriolis effect. The Coriolis parameter varies with latitude and approaches zero at the equator. This changes how pressure gradients, winds and large-scale vortices behave.

### 4.1 Pressure-gradient and Coriolis balance

At large scales away from the equator, geostrophic balance approximates the relationship between horizontal pressure gradients and Coriolis acceleration. Real flows also include friction, curvature, acceleration, convection and ageostrophic components. A game model can use a geostrophic-like background wind derived from a smoothed pressure field, with regional corrections for friction, terrain, convection and storm dynamics.

Do not apply a simple constant sideways wind offset globally. Coriolis direction depends on hemisphere, and the effect weakens toward the equator.

### 4.2 Gradient-wind and curvature effects

Flow around highs and lows is curved. Gradient-wind balance adds curvature to the pressure-gradient/Coriolis relationship. A reduced circulation model can approximate cyclonic and anticyclonic rotation around pressure centers using hemisphere-aware vector fields and a bounded radial profile.

### 4.3 Friction and boundary layer

Near the surface, friction slows wind and turns it across isobars toward lower pressure. Surface roughness differs between ocean, forest, grassland, urbanized terrain, ice and bare ground. A boundary-layer drag coefficient should depend on surface class, stability and wind speed, with bounded values to prevent numerical instability.

### 4.4 Equatorial dynamics

Near the equator, geostrophic balance is weak and equatorial wave dynamics, trade-wind convergence, convection and planetary-scale oscillations become important. Use a separate low-latitude circulation closure rather than dividing by a near-zero Coriolis parameter.

## 5. Global circulation cells and pressure belts

The idealized Hadley, Ferrel and Polar cells provide a useful conceptual structure, but real circulation is seasonal, asymmetric and strongly influenced by continents, mountains, ocean temperatures and transient eddies.

### 5.1 Hadley circulation

Warm air rises in tropical convergence zones, moves poleward aloft, and descends in subtropical regions. Surface return flow contributes to trade winds. The Intertropical Convergence Zone (ITCZ) is a migrating band of low-level convergence and convection, not a fixed equatorial line.

A Seedrift model should represent:
- Seasonal ITCZ latitude and width.
- Tropical convergence and convective moisture supply.
- Subtropical subsidence and dry zones.
- Trade-wind direction and strength.
- Cross-equatorial flow where seasonal heating drives it.

### 5.2 Ferrel-zone eddy transport

Midlatitude circulation is strongly influenced by transient weather systems and eddy momentum/heat transport. A simple deterministic Ferrel cell can be a diagnostic mean flow, but storm tracks and Rossby waves should carry much of the regional variability.

### 5.3 Polar circulation

Polar cells and polar-front regions depend on strong temperature gradients, sea ice, land distribution and stratospheric processes. The polar jet and storm tracks can shift seasonally and interact with blocking.

### 5.4 Pressure belts

Represent broad subtropical highs, subpolar lows and polar highs as smooth, seasonally varying pressure anomalies. These should be diagnostic components of the pressure field rather than rigid bands that override local weather.

## 6. Jet streams and upper-level circulation

Jet streams are narrow bands of strong upper-level winds associated with horizontal temperature gradients and thermal-wind balance. The polar-front jet and subtropical jet vary by season and region; they can split, merge, meander and interact with topography and tropical forcing.

### 6.1 Thermal-wind relationship

Vertical wind shear is related to horizontal temperature gradients. A reduced model can estimate upper-level jet strength from meridional temperature contrast and vertical layer separation. It should preserve hemisphere and seasonal structure.

### 6.2 Jet structure and variability

Useful jet descriptors:
- Core latitude and altitude band.
- Maximum wind speed.
- Width and vertical shear.
- Wave amplitude and curvature.
- Split-jet state.
- Entrance/exit regions and divergence proxies.
- Seasonal displacement.

Do not represent a jet as a fixed circular band. Its meanders and wave activity influence storm development and regional weather.

### 6.3 Subtropical jet

The subtropical jet is associated with upper-level angular momentum transport and the Hadley circulation. It can steer subtropical disturbances and influence monsoon outflow. It is not simply the same feature as the polar-front jet.

### 6.4 Stratospheric polar vortex

The winter polar vortex is a stratospheric circulation feature. Sudden stratospheric warming events can disturb it and sometimes influence tropospheric circulation weeks later, but the coupling is variable. If modeled, it should be a slow high-altitude regime index with probabilistic downward coupling, not an immediate guaranteed surface cold wave.

## 7. Planetary waves, Rossby waves and wave breaking

Rossby waves arise from the variation of planetary vorticity with latitude and are central to large-scale atmospheric meanders. They transport heat and momentum, influence storm tracks and can contribute to blocking.

### 7.1 Reduced wave representation

A game-scale circulation field can represent a few zonal wavenumbers with deterministic phase, amplitude and propagation speed. Wave state should respond to:
- Mean jet strength and latitude.
- Meridional temperature gradient.
- Topographic forcing.
- Land–sea thermal contrast.
- Tropical convection and teleconnections.
- Synoptic eddy feedback.

### 7.2 Wave breaking

Rossby-wave breaking involves overturning of potential-vorticity contours and can reorganize the jet and create persistent circulation anomalies. A reduced event detector can identify strong wave amplitude and gradient reversal, then create a wave-breaking event that alters storm-track steering and blocking probability.

### 7.3 Topographic stationary waves

Large mountain ranges and continental geometry can force stationary waves. Seedrift terrain can therefore influence planetary circulation, but the response should depend on mountain height, width, latitude and prevailing flow. Avoid a simplistic rule that every mountain locally blocks wind at all scales.

### 7.4 Tropical-extratropical interaction

Tropical convection can launch or modify upper-level wave trains that affect midlatitude circulation. This is a pathway through which ENSO and monsoon variability can influence distant weather regimes.

## 8. Storm tracks, fronts and extratropical cyclones

Midlatitude storm tracks are corridors where extratropical cyclones and fronts frequently develop and travel. They are influenced by baroclinicity, jet structure, ocean temperature gradients, land–sea contrasts and planetary waves.

### 8.1 Baroclinic instability

Horizontal temperature gradients store available potential energy. Disturbances can grow by converting that energy into kinetic energy. A reduced model can estimate storm development potential from temperature gradient, vertical shear, humidity and jet support.

### 8.2 Cyclone lifecycle

A simplified extratropical cyclone lifecycle can include:
1. Frontal or wave disturbance develops along a baroclinic zone.
2. Surface pressure falls and cyclonic circulation strengthens.
3. Warm and cold fronts organize moisture and temperature gradients.
4. The cyclone deepens and transports heat/moisture poleward.
5. Occlusion and loss of baroclinic support weaken the system.
6. The storm decays or transitions into another regime.

This lifecycle is more coherent than spawning isolated rain cells with no parent synoptic system.

### 8.3 Fronts

Cold fronts, warm fronts, stationary fronts and occluded fronts are boundaries with temperature, moisture and wind changes. A front object can carry:
- Position/polyline.
- Motion vector.
- Thermal contrast.
- Moisture contrast.
- Convergence strength.
- Precipitation band.
- Associated parent cyclone.
- Lifecycle state.

Fronts should influence weather transitions and precipitation placement, not merely render a line.

### 8.4 Storm-track migration

Storm tracks shift seasonally with jets and temperature gradients. A planetary model should update their preferred corridors through latitude and longitude fields, then spawn event cyclones where local instability and moisture conditions support development.

## 9. Monsoon systems and seasonal wind reversal

A monsoon is a seasonal reversal or major reorganization of winds accompanied by a pronounced seasonal precipitation cycle. It is not simply “rainy season” or a local weather label. Monsoon systems involve land–sea thermal contrast, moisture transport, cross-equatorial flow, topography, ocean state, tropical convergence and intraseasonal variability.

### 9.1 Monsoon onset and withdrawal

Onset can involve sustained wind reversal, increased moisture transport, convection and rainfall over a region. Withdrawal involves retreat of convergence and seasonal changes in circulation. A single rainfall threshold is insufficient to define onset.

### 9.2 Regional monsoon diversity

Different monsoon systems have distinct geography and mechanisms:
- South Asian monsoon.
- East Asian monsoon.
- West African monsoon.
- Australian–Indonesian monsoon.
- North American monsoon.
- South American monsoon.
- Other regional seasonal circulation systems.

Seedrift should use generalized regional monsoon archetypes parameterized by continent geometry, ocean basin, latitude, topography and seasonal insolation, not hardcoded Earth-only calendars.

### 9.3 Maritime Continent and archipelago dynamics

Fragmented islands and warm seas create complex land–sea breezes, diurnal convection, mountain-valley circulations and cross-island moisture transport. The Maritime Continent is a critical example of how archipelagic geography affects monsoon behavior. For Seedrift's procedural planets, coastline density, island spacing, bathymetry and terrain height should influence local convective organization.

### 9.4 Monsoon intraseasonal variability

Monsoon rainfall varies on intraseasonal timescales. The Madden–Julian Oscillation (MJO) is a large-scale eastward-propagating tropical convective envelope with associated wind and moisture anomalies. It can modulate rainfall, tropical cyclone formation and monsoon active/break phases. A 2026 global monsoon analysis estimates MJO-related precipitation accounts for roughly 30–65% of intraseasonal precipitation variability across submonsoon regions, illustrating the importance of this mode. [2]

### 9.5 Active and break phases

Represent monsoon active/break periods through a regional moisture-convergence and convective-envelope state. Do not make active/break a purely random switch; condition it on planetary wave state, tropical oscillation phase, sea-surface temperature pattern and moisture availability.

## 10. Tropical convergence, ENSO and ocean-atmosphere modes

Ocean-atmosphere variability changes the location and intensity of tropical convection and can reorganize circulation far from the tropics.

### 10.1 ENSO

El Niño and La Niña involve coupled changes in tropical Pacific sea-surface temperatures, trade winds, thermocline structure and convection. A game model can represent an ENSO-like coupled oscillator with:
- Warm/cold central/eastern equatorial ocean anomaly.
- Trade-wind anomaly.
- Thermocline/upper-ocean heat-content proxy.
- Tropical convection displacement.
- Teleconnection pattern index.
- Multi-season lifecycle and irregular phase duration.

ENSO should not be a global temperature toggle. Its effects are geographically dependent and mediated through atmospheric circulation.

### 10.2 Indian Ocean Dipole and other modes

The Indian Ocean Dipole, Atlantic variability and regional ocean-atmosphere modes can modulate monsoons and tropical cyclone environments. Do not attempt to simulate every named Earth climate index. Build a small set of generic coupled basin modes when the procedural planet's geography supports them.

### 10.3 Madden–Julian Oscillation

MJO-like activity is intraseasonal, propagating and coupled to tropical convection and moisture. It can influence monsoon active/break phases and cyclone genesis windows. Use a phase/amplitude envelope that evolves deterministically with a bounded stochastic perturbation if desired.

### 10.4 Teleconnections

Teleconnections are remote statistical/dynamical relationships mediated by wave propagation, tropical heating, ocean circulation and atmospheric background state. A teleconnection should be implemented as a physically motivated pathway through wave and circulation fields, not as a direct scripted weather effect between distant coordinates.

## 11. Tropical cyclones: genesis, intensification, structure and decay

Tropical cyclones are warm-core rotating storms fueled by ocean heat and moisture, organized convection and favorable environmental conditions. Their development depends on sea-surface temperature and upper-ocean heat content, atmospheric humidity, vertical wind shear, Coriolis effects, pre-existing vorticity and atmospheric stability.

### 11.1 Genesis environment

A reduced genesis potential can combine:
- Warm ocean surface and sufficient ocean heat content.
- Adequate mid-level humidity.
- Weak-to-moderate vertical wind shear.
- Low-level cyclonic vorticity.
- Sufficient distance from the equator for planetary rotation to support organized spin.
- A pre-existing disturbance or convective cluster.

No single SST threshold is a complete cyclone genesis criterion.

### 11.2 Intensification

Storm intensity depends on ocean-atmosphere energy exchange and ventilation by dry air and vertical shear. Ocean eddies and warm upper-ocean layers can support intensification by limiting storm-induced cooling. A 2026 study found tropical cyclones crossing cyclonic ocean eddies often intensified under favorable combinations of warm SST, high upper-ocean heat content, weak shear and moist midlevels. [3] Another 2025 study found storm-local SST trends and cyclone-induced cooling differ from some previous estimates, highlighting the importance of resolving ocean feedback rather than assuming the surface cools by a fixed amount. [4]

### 11.3 Potential intensity versus realized intensity

Thermodynamic potential intensity describes an environmental upper bound, not a guaranteed storm strength. Realized intensity depends on storm structure, ocean coupling, shear, dry-air intrusion, land interaction, eyewall processes and internal variability. Avoid direct category assignment from SST alone.

### 11.4 Structure

A tropical cyclone can be represented by:
- Center position and motion.
- Central pressure anomaly.
- Maximum sustained wind proxy.
- Radius of maximum wind.
- Wind radii by threshold.
- Eye/eyewall and convective-band state.
- Rainfall field and storm surge forcing.
- Upper-ocean heat-content interaction.
- Vertical wind shear and environmental humidity.

Detailed eyewall replacement cycles and vortex dynamics may be event-tier refinements, not global simulation requirements.

### 11.5 Track and steering

Storm tracks are steered by environmental flow, beta drift and interaction with surrounding pressure systems. A cyclone object should move through the planetary circulation field, not follow an arbitrary spline. Landfall, extratropical transition and weakening should emerge from changing environment and surface fluxes.

### 11.6 Land interaction and decay

Landfall reduces ocean energy supply and increases surface friction, but rainfall and wind hazards can remain severe inland. Mountains can enhance rainfall and alter storm structure. Some cyclones transition into extratropical systems and continue producing strong winds and precipitation.

### 11.7 Storm surge

Surge depends on wind stress, pressure, bathymetry, coastline geometry, shelf width, tides and wave setup. The existing marine/coastal research should own water-level response; cyclone objects provide wind/pressure forcing rather than independently adding floodwater.

## 12. Atmospheric rivers and long-range moisture transport

Atmospheric rivers are elongated corridors of strong horizontal water-vapor transport. They can deliver large precipitation totals when they make landfall against mountains or interact with fronts and other weather systems.

### 12.1 Moisture transport state

Track vertically integrated moisture transport (or a reduced column moisture flux) using humidity and wind fields. An atmospheric-river event can be detected from:
- Strong elongated moisture flux.
- Coherent direction and spatial continuity.
- Sufficient event length and width.
- Persistent transport into a receiving region.
- A moisture source and pathway.

### 12.2 Orographic enhancement

When moist flow encounters terrain, uplift and cooling can enhance precipitation. Rain-shadow effects can reduce precipitation leeward. The model should use terrain orientation and wind direction, not simply elevation.

### 12.3 Flood and snow impacts

Atmospheric rivers can produce heavy rainfall, rain-on-snow, rapid snowmelt and flooding. Their effects depend on freezing level, snowpack state, soil saturation and watershed routing. Atmosphere supplies precipitation and heat; hydrology/cryosphere own water storage and runoff.

### 12.4 Global significance and uncertainty

A 2026 global analysis reports atmospheric rivers can account for a large share of interannual precipitation variability in some midlatitude regions, with strong regional differences and uncertainty across detection algorithms. [5] The game model should therefore represent ARs as moisture-transport events, not a universal global storm type.

## 13. Atmospheric blocking and persistent weather regimes

Blocking is a persistent large-scale circulation pattern that disrupts the normal progression of westerly flow. Blocking highs and associated lows can produce prolonged heat, drought, cold spells, wildfire weather and flood episodes.

### 13.1 Formation and maintenance

Blocking can involve Rossby-wave amplification, wave breaking, eddy feedback, diabatic heating, topography and background jet structure. The exact relative importance varies by region and event. Recent research highlights unresolved questions and persistent model biases in blocking frequency, duration and location. [1]

### 13.2 Regime representation

A reduced model can track:
- Blocking center and spatial extent.
- Pressure anomaly and persistence.
- Jet displacement or split state.
- Wave amplitude and breaking indicator.
- Moisture transport anomaly.
- Associated temperature and precipitation persistence.
- Regime onset, maintenance and decay.

### 13.3 Impacts

A blocking event can redirect storm tracks, suppress rainfall in one region and intensify it in another. It can create persistent heat domes, cold outbreaks or drought conditions. The model should express spatially contrasting impacts rather than a uniform region-wide temperature modifier.

## 14. Severe convection, squall lines, supercells and mesoscale systems

Severe convective storms are driven by instability, moisture, lift and vertical wind shear. Their organization depends on storm-relative flow, cold pools, terrain and environmental thermodynamics.

### 14.1 Convective environment

Useful diagnostics:
- Convective available potential energy (CAPE) proxy.
- Convective inhibition (CIN) proxy.
- Low-level moisture and convergence.
- Lapse rate and vertical temperature profile.
- Deep-layer and low-level wind shear.
- Lift/front/orographic trigger.
- Precipitable water.
- Freezing-level height.

A simplified stability diagnostic should be based on vertical thermodynamic structure rather than surface temperature alone.

### 14.2 Storm modes

- Ordinary pulse cells.
- Multicell clusters.
- Squall lines and bowing segments.
- Supercells with rotating updrafts.
- Tropical convective bands.
- Orographic convection.

Represent these as event archetypes selected by environmental shear, instability, moisture and forcing. Do not spawn all modes with equal probability.

### 14.3 Hazards

Severe storm event objects can expose:
- Hail size class.
- Damaging wind gust potential.
- Tornado potential where suitable storm structure exists.
- Flash-flood rainfall.
- Lightning rate.
- Downburst/microburst potential.

Tornadoes should be rare, conditional high-fidelity events, not generic storm visuals. A simplified risk proxy is not a forecast.

## 15. Compound and cascading extremes

High-impact weather often emerges from combinations of hazards across space and time. A 2026 review of 2025 events emphasizes spatial, temporal and multivariate compounding, including flood and wildfire events following unusual wet/dry sequences and heat combined with ecosystem stress. [6]

### 15.1 Compound event classes

- Heatwave plus drought.
- Extreme rainfall after prolonged wet or dry antecedent conditions.
- Tropical cyclone plus storm surge and river flooding.
- Atmospheric river plus snowpack melt or rain-on-snow.
- Blocking plus heat, drought and wildfire.
- Cold outbreak plus snowstorm and coastal storm.
- Marine heatwave plus humid heat and ecosystem stress.
- Dust storm plus heat and low soil moisture.
- Wildfire smoke plus stagnation and heat.
- Successive storms with insufficient watershed recovery.

### 15.2 Antecedent state

Events must depend on memory:
- Soil moisture and groundwater storage.
- Snowpack and glacier melt state.
- Ocean heat content and SST.
- Vegetation/fuel moisture.
- Reservoir and river levels.
- Atmospheric humidity and circulation regime.
- Previous precipitation and heat exposure.

A hazard generator without antecedent state cannot produce meaningful compound events.

### 15.3 Event graph

Represent compound hazards as a causal event graph. For example:
blocking -> persistent subsidence -> heatwave -> soil drying -> vegetation stress/fire risk; or atmospheric river -> extreme rainfall -> saturated soil -> landslide/flood -> sediment and nutrient pulses. Each link should be conditional and transfer a defined forcing to the responsible subsystem.

## 16. Climate variability, trends and extremes

Climate is the distribution of weather across time, not the average of one weather state. The system should distinguish:
- Diurnal cycle.
- Synoptic weather (days).
- Intraseasonal variability (weeks).
- Seasonal cycle.
- Interannual variability (years).
- Decadal ocean-atmosphere variability.
- Long-term climate forcing and planetary transitions.

A reduced climate model can use multiple coupled oscillators and slowly varying boundary conditions. Avoid treating these timescales as independent random noise; interactions and nonlinear rectification can make short-timescale variability influence seasonal outcomes.

### 16.1 Climate normals and anomalies

Define a regional climatological baseline from latitude, season, elevation, land/ocean class and planetary climate state. Weather events are anomalies relative to this baseline. This allows a cold outbreak to be unusual in a warm climate without requiring an absolute temperature threshold that works everywhere.

### 16.2 Extremes and tail behavior

Extreme events are rare relative to local climatology. A game model can use event thresholds based on percentiles and persistence, with physically conditioned generation. Avoid a universal fixed threshold for heatwaves, storms or droughts across all planetary climates.

### 16.3 Climate change and regime shifts

Long-term forcing changes background temperatures, moisture capacity, ice cover, ocean heat and circulation gradients. Regional responses are not uniform. Keep the planetary energy budget and regional circulation anomalies coupled, but avoid asserting that every circulation index shifts in a simple monotonic direction.

## 17. Quantitative model families

### 17.1 Planetary circulation

- Primitive equations and general circulation models as scientific reference.
- Shallow-water and barotropic vorticity models for wave/circulation concepts.
- Geostrophic and gradient-wind approximations for large-scale flow.
- Thermal-wind relation for vertical shear and jet strength.
- Potential vorticity for wave dynamics and blocking.
- Energy and angular momentum budgets for global circulation.

### 17.2 Monsoon and tropical variability

- Seasonal insolation and land–sea thermal contrast indices.
- Moisture convergence and vertically integrated moisture transport.
- MJO phase/amplitude envelopes.
- ENSO-like coupled ocean-atmosphere oscillator.
- Monsoon onset/withdrawal diagnostics.
- Regional convective envelope and active/break states.

### 17.3 Storm systems

- Baroclinic growth index and cyclone lifecycle models.
- Frontogenesis and thermal/moisture boundary diagnostics.
- Tropical cyclone potential intensity and environmental favorability.
- Moisture flux and atmospheric-river detection.
- Convective instability and wind-shear diagnostics.
- Blocking persistence and Rossby-wave breaking indicators.

### 17.4 Reduced-order game model

Recommended first-order fields:
- Latitude/season temperature gradient.
- Pressure anomaly field.
- Prevailing wind vector field.
- Jet axis and strength.
- Tropical convergence/ITCZ position.
- Storm-track probability corridors.
- Moisture transport field.
- Regional circulation regime.
- Climate variability mode indices.

Event objects then add high-impact structure without requiring full-grid high-frequency integration.

## 18. Proposed Seedrift architecture and ownership

Proposed conceptual modules:
- **PlanetaryClimateState:** orbital forcing, climate baseline, latitude-band energy and slow climate modes.
- **GlobalCirculationField:** broad pressure and wind patterns, circulation cells, jets and prevailing flow.
- **PlanetaryWaveSystem:** Rossby-wave modes, stationary waves, wave breaking and blocking candidates.
- **MonsoonSystem:** regional seasonal wind reversal, onset/withdrawal, active/break phases and moisture transport.
- **StormTrackSystem:** baroclinic corridors, extratropical cyclone and front events.
- **TropicalCycloneSystem:** genesis, intensification, steering, landfall, transition and decay.
- **MoistureTransportSystem:** integrated moisture flux and atmospheric-river events.
- **SevereConvectionSystem:** storm mode, instability, shear and convective hazard events.
- **ClimateRegimeSystem:** teleconnections, ocean-atmosphere modes and compound climate anomalies.
- **WeatherForcingBridge:** translates circulation and event fields into regional AtmosphereController/WeatherController boundary conditions.

These are proposed ownership boundaries, not assertions that corresponding scripts currently exist. A modular service can initially remain within existing autoloads if separate files would add overhead. Do not create duplicate wind authorities.

### 18.1 Authority rules

- Planetary climate owns slow climate boundary state and seasonal forcing.
- Global circulation owns broad pressure and prevailing wind fields.
- Regional atmosphere owns local gas/aerosol/moisture state and local transport.
- Weather/event systems own storm lifecycle and local forcing envelopes.
- Ocean owns SST, upper-ocean heat content, currents and marine heat anomalies.
- Hydrology owns surface runoff, river discharge and terrestrial water storage.
- Cryosphere owns snow, glacier and ice-sheet reservoirs.
- Radiation system owns energy flux calculations and shares forcing with climate state.
- Terrain supplies elevation, roughness, coastlines and orographic geometry.
- Ecosystems consume temperature, moisture, wind, disturbance and deposition; they do not independently generate atmospheric climate.

## 19. Data contracts and conservation

A circulation field should publish:
- Spatial coordinate system and planetary radius.
- Time/tick and reference frame.
- Wind vector and vertical layer.
- Pressure anomaly and temperature baseline.
- Moisture transport vector or flux.
- Regime identifiers and confidence/strength.
- Source event identifiers.
- Validity interval and deterministic seed.

A storm event should publish:
- Stable event ID and parent regime.
- Center/path geometry and motion.
- Wind/pressure/temperature/moisture forcing.
- Precipitation phase and intensity envelope.
- Start, peak, decay and termination state.
- Interaction with ocean/land/terrain.
- Event energy or intensity budget where appropriate.

### 19.1 Mass and moisture

Large-scale circulation redistributes atmospheric water; it does not create it. Moisture convergence can increase regional vapor and precipitation only by drawing from upstream atmospheric/oceanic/land sources and boundary fluxes. Precipitation transfers water to hydrology or cryosphere. Evaporation and transpiration return it.

### 19.2 Energy

Circulation transports sensible and latent heat. The energy budget must account for solar input, longwave exchange, surface fluxes, latent heating, ocean heat exchange and precipitation enthalpy. Do not create temperature anomalies from a regime label without an energy/forcing explanation.

### 19.3 Momentum and pressure

A reduced model may not conserve full three-dimensional momentum, but it should avoid arbitrary wind impulses. Pressure anomalies and circulation should evolve smoothly, respect hemisphere rotation conventions and remain bounded. If event forcing adds a local wind anomaly, it must decay or transfer through a defined dynamical closure.

## 20. Determinism, update cadence and streaming

The current regional simulation uses fixed-step deterministic scheduling and bounded work. Planetary circulation should use a slower multi-rate schedule:
- Orbital/seasonal solar geometry: analytic or slow update.
- Planetary climate state: slow cadence.
- Global circulation and wave modes: coarse fixed cadence.
- Regional weather regimes: intermediate cadence.
- Synoptic storm objects: event cadence.
- Local severe weather: high cadence only near active regions/player.

Use stable event IDs and seeded event generation. All regional updates should read a consistent circulation snapshot for the current tick. Avoid order-dependent in-place neighbor updates.

### 20.1 Spatial LOD

- Distant planet: latitude-band and basin-level circulation descriptors.
- Regional: vector field and storm-track corridors.
- Active region: pressure systems, fronts and moisture transport.
- Local event: detailed cyclone or convective storm object.

Promotion and demotion must preserve event lifecycle, moisture forcing and accumulated precipitation. A storm cannot disappear when a region streams out; it should continue analytically at coarse fidelity.

### 20.2 Persistence

Persist slow climate modes, seasonal phase, active long-lived regime state and storm events only where continuity matters. Derived pressure and wind fields can be recomputed deterministically. Include schema versions and preserve old saves. Avoid saving every transient weather particle or visual effect.

### 20.3 Performance

- Use compact analytic fields and low-order harmonics.
- Cache circulation snapshots.
- Bound active storm counts.
- Avoid global high-resolution grids.
- Use event-driven detail.
- Limit per-frame work and catch-up.
- Profile before parallelization; deterministic reduction order matters.

## 21. Calibration and scientific reference data

Potential data sources:
- ERA5 reanalysis for atmospheric circulation, pressure, wind, temperature and moisture fields.
- NOAA IBTrACS for tropical cyclone tracks and intensity.
- NOAA and national meteorological agency radiosonde and upper-air observations.
- GPM precipitation and satellite rainfall products.
- Atmospheric river catalogs and integrated vapor transport datasets.
- MJO indices and tropical convection observations.
- ENSO and ocean heat-content indices from NOAA and ocean observing programs.
- Blocking and Rossby-wave diagnostics from reanalysis.
- Global monsoon precipitation and circulation datasets.
- Satellite cloud/radiation products for energy feedback calibration.

Calibration goals:
- Seasonal migration of tropical convergence.
- Correct hemisphere-dependent trade winds and cyclone rotation.
- Plausible jet latitude/strength seasonality.
- Monsoon onset/withdrawal with sustained wind and moisture changes.
- Storm tracks aligned with temperature gradients and prevailing flow.
- Tropical cyclone genesis restricted to suitable environmental conditions.
- Storm steering consistent with background circulation.
- Atmospheric-river events coherent in moisture flux and orographic precipitation.
- Blocking persistence with spatially contrasting impacts.
- Compound extremes conditioned on antecedent hydrology, soil, ocean and vegetation state.
- Deterministic replay for identical initial state, seed and event sequence.

Do not claim numerical forecast skill from visually convincing wind or storm patterns. Distinguish physical consistency, climate-statistical resemblance and gameplay tuning.

## 22. Common failure modes

1. Treating global circulation as a latitude-only wind texture.
2. Applying the same Coriolis deflection in both hemispheres.
3. Dividing by near-zero Coriolis parameter at the equator.
4. Treating the ITCZ as fixed at the equator.
5. Treating monsoon as a binary rainy-season switch.
6. Spawning tropical cyclones from warm SST alone.
7. Ignoring upper-ocean heat content and storm-induced cooling.
8. Moving cyclones along arbitrary paths instead of background steering flow.
9. Treating all storms as local rain events without synoptic parent systems.
10. Treating atmospheric rivers as ordinary high-humidity cells.
11. Creating blocking from a static high-pressure visual with no persistence or wave dynamics.
12. Applying a global temperature bonus for ENSO without regional teleconnection structure.
13. Treating a climate index as a direct local weather command.
14. Ignoring antecedent soil moisture, snowpack and ocean state in compound extremes.
15. Updating regions against inconsistent snapshots and producing nondeterministic propagation.
16. Simulating full global 3D dynamics when a reduced-order field and event model meets the gameplay objective.
17. Confusing model plausibility with predictive skill.
18. Duplicating wind, pressure or precipitation ownership across AtmosphereController, WeatherController and new systems.

## 23. Integrated process scenarios

### 23.1 Seasonal monsoon transition over an archipelago

Seasonal insolation shifts the land–sea thermal gradient. A regional pressure anomaly develops; cross-equatorial flow and prevailing winds reorganize. Moisture transport increases across warm ocean surfaces. Island topography and diurnal heating organize convection. An MJO-like envelope modulates active and break periods. Precipitation enters hydrology; cloud and wind conditions alter marine surface exchange and vegetation water stress.

### 23.2 Tropical cyclone intensification and landfall

A pre-existing disturbance enters a region with warm SST, high upper-ocean heat content, moist midlevels and weak shear. A cyclone event develops and intensifies according to environmental favorability. The background circulation steers its track. As it approaches land, surface fluxes, friction, coastline geometry and terrain modify the storm. Wind and pressure force storm surge; precipitation enters rivers and floodplains; saturated slopes may fail; vegetation experiences wind damage and saltwater exposure.

### 23.3 Atmospheric river and mountain precipitation

A jet/trough configuration organizes a long moisture corridor. Moisture flux reaches a mountain range, producing uplift and cooling. Precipitation phase depends on the vertical temperature profile. Rainfall and snow accumulation enter distinct water ledgers. Antecedent snowpack and soil saturation determine flood or rain-on-snow response. Leeward regions experience rain shadow and possible drought.

### 23.4 Blocking-driven heat, drought and wildfire

A persistent blocking regime displaces the jet and storm track. Subsidence and clear skies increase surface heating; precipitation is suppressed. Soil moisture and vegetation fuel moisture decline. Heat stress and fire susceptibility rise. If ignition occurs, smoke aerosols modify radiation and air quality; later precipitation scavenges particles and transfers material to soil and water.

### 23.5 ENSO-like basin anomaly and remote weather

A coupled tropical ocean-atmosphere mode changes SST and trade winds. Convection shifts, modifying upper-level wave sources. Planetary waves alter distant jet and storm-track patterns. Regional impacts vary by geography and season; some areas become wetter, others drier. The model should express this through circulation pathways, not a uniform global weather toggle.

## 24. Recommended research-to-implementation sequence

1. Formalize one planetary coordinate and season/solar geometry authority.
2. Define global climate baseline and latitude-band thermal gradients.
3. Build a deterministic coarse pressure and prevailing-wind field.
4. Add hemisphere-aware rotational effects with an equatorial treatment.
5. Add jet axes and storm-track corridors from temperature gradients.
6. Add regional tropical convergence and monsoon seasonal migration.
7. Add moisture transport and atmospheric-river detection.
8. Add synoptic cyclone/front event objects.
9. Add tropical cyclone environmental genesis and steering.
10. Add planetary-wave and blocking regimes.
11. Add MJO/ENSO-like coupled variability modes.
12. Add severe convection event archetypes.
13. Connect event forcing to existing atmosphere, cloud chemistry, hydrology, cryosphere and marine systems.
14. Calibrate climate statistics and deterministic replay before claiming fidelity.

This sequence is a research recommendation, not an instruction to modify runtime code now.

## 25. Research conclusions

Seedrift's regional atmosphere should ultimately be embedded in a coherent planetary circulation hierarchy. Large-scale pressure and wind fields organize regional weather; planetary waves and jets steer storm tracks; monsoons and tropical oscillations modulate moisture; ocean heat content influences tropical cyclone intensity; blocking creates persistent extremes; and antecedent land/ocean/ice conditions determine whether weather becomes a compound disaster.

A deterministic reduced-order circulation model is the strongest practical fit. It can represent seasonal solar forcing, pressure belts, jets, tropical convergence, storm tracks and climate modes with compact fields, then use event objects for cyclones, fronts, atmospheric rivers, blocking and severe convection. This preserves a plausible causal structure without the cost and complexity of a global high-resolution fluid solver.

The central architectural rule is **one planetary circulation authority, one regional atmospheric state authority, and explicit event-to-system forcing contracts**. The existing WeatherController should not remain an independent competing source of weather if a circulation hierarchy is introduced. It should become a presentation/state bridge or consume physically conditioned regime outputs. This avoids contradictory winds, duplicated precipitation and disconnected climate behavior.

---

## Selected scientific sources

1. Wang, L. et al. (2026). “Gaps and ways forward in atmospheric blocking and extreme weather research.” *Nature Communications*, 17, 2873. https://doi.org/10.1038/s41467-026-70487-z
2. “Multi-Time-Scale Variabilities and Interactions in the Global Monsoon.” *Journal of Climate* (2026). https://journals.ametsoc.org/view/journals/clim/39/20/JCLI-D-26-0197.1.xml
3. “Why Tropical Cyclones Over Oceanic Cyclonic Eddies Can Be Intensified in Global Basins.” *International Journal of Climatology* (2026). https://doi.org/10.1002/joc.70264
4. “Weak self-induced cooling of tropical cyclones amid fast sea surface warming.” *Nature Geoscience* (2025). https://www.nature.com/articles/s41561-025-01879-x
5. Pradhan, S., Wasko, C. & Peel, M.C. (2026). “Global trends in atmospheric river-induced precipitation.” *npj Natural Hazards*, 3, 68. https://www.nature.com/articles/s44304-026-00231-6
6. Raymond, C. et al. (2026). “Compound weather and climate events in 2025.” *Nature Reviews Earth & Environment*, 7, 340–342. https://www.nature.com/articles/s43017-026-00797-9
7. Zhang, W. et al. (2026). “Weather and Climate Extremes in Populated Global Monsoon Regions in 2025.” *Advances in Atmospheric Sciences*. https://doi.org/10.1007/s00376-026-5905-z
8. “Global monsoon variability in a 1.5 °C warming climate: Observational changes and end-century projections.” *Atmospheric Research* (2026). https://doi.org/10.1016/j.atmosres.2026.108765
9. “On Storm Tracks, Weather Regimes, and a Wave Breaking Recipe.” *AGU Advances* (2026). https://doi.org/10.1029/2025AV002049
10. “The 2025–2026 Iberian Atmospheric Rivers Exhibited Moisture Transport Resembling the Early SSP5-8.5 Climate Response.” *Geophysical Research Letters* (2026). https://doi.org/10.1029/2026GL123799
11. “Enhanced Efficacy Contributes to Tropical Cyclone Intensification in Warmer Climates via Stronger Storm-Scale Radiative Feedbacks.” *Journal of Climate* (2026).
12. “Anthropogenic Warming and Ocean Variability Exacerbated Spring 2024 Compound Floods in Central Asia.” *Journal of Geophysical Research: Atmospheres* (2026). https://doi.org/10.1029/2025JD045602
13. “Tropical Cyclones Increasingly Reach Peak Intensity Near Continental Landfall.” *Geophysical Research Letters* (2026). https://doi.org/10.1029/2026GL127323
14. NOAA IBTrACS tropical cyclone best-track archive: https://www.ncei.noaa.gov/products/international-best-track-archive
15. ECMWF ERA5 reanalysis: https://www.ecmwf.int/en/forecasts/dataset/ecmwf-reanalysis-v5
16. NASA Global Precipitation Measurement: https://gpm.nasa.gov/
17. NOAA Climate Prediction Center ENSO resources: https://www.cpc.ncep.noaa.gov/products/analysis_monitoring/enso_advisory/
18. NOAA MJO resources: https://www.cpc.ncep.noaa.gov/products/precip/CWlink/MJO/

*This document is research and architecture guidance. It does not assert that the proposed circulation, monsoon, cyclone, atmospheric-river or blocking mechanisms have been implemented, tested or calibrated in the Seedrift runtime.*
