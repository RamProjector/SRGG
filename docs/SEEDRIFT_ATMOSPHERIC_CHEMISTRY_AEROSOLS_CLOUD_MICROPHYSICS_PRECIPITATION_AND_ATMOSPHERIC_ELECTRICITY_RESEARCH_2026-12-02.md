# Seedrift Atmospheric Chemistry, Aerosols, Cloud Microphysics, Precipitation and Atmospheric Electricity Research

**Date:** 2026-12-02  
**Project:** Seedrift (SRGG)  
**Repository:** `RamProjector/SRGG`  
**Research status:** Architecture and scientific research; not an implementation claim  
**Scope:** Atmospheric composition and transformation, aerosols, cloud formation and lifecycle, precipitation microphysics, radiation, electrical processes, deposition, and coupling to the planetary biosphere, hydrosphere, cryosphere and geology.

---

## 1. Executive synthesis

Seedrift already has a regional atmospheric foundation: seeded gas composition, regional wind, horizontal diffusion and advection, simplified gas reactions, biomass/fungal fluxes, local emitters, altitude-dependent profiles, cloud-water behavior, precipitation accumulation and hydrology coupling. These are useful foundations, but they are not a comprehensive atmospheric chemistry or cloud-resolving model. The distinction matters. A gas concentration field, a cloud-water reservoir and a weather-state label cannot independently represent aerosol size distributions, chemical aging, cloud condensation nuclei, ice nucleation, mixed-phase conversion, precipitation particle spectra, lightning charge separation or radiative transfer.

The next architectural step should not be a single expensive high-resolution simulation. It should be a deterministic, conservative, multiscale process network. Regional cells own slowly evolving atmospheric composition and aerosol burdens. Cloud parcels or event objects represent short-lived condensation and precipitation processes when local conditions justify them. A small set of prognostic moments and chemically meaningful pools captures the dominant feedbacks. High-detail local weather can be activated near the player or during exceptional events, while distant regions use reduced-order closures.

The atmosphere should be treated as a reactive transport system with phase changes:
- Gas species are advected, mixed, emitted, deposited and chemically transformed.
- Aerosols are emitted as particles, grow or age, coagulate, activate into cloud droplets, become incorporated into ice, and are removed by dry or wet deposition.
- Cloud liquid and ice form from vapor, exchange mass and latent heat, radiate, precipitate, and evaporate or sublimate.
- Rain, snow, graupel and hail transport water, energy and dissolved/attached material to the surface.
- Electrical charge separates within selected storm cloud states; lightning is a bounded discharge event with energy, chemistry and ecological consequences.
- Surface deposition returns atmospheric material to soils, waters, vegetation, snow and ocean ecosystems.

The highest-value design principle is **one authoritative ledger for each conserved quantity, with explicit transfers between owners**. Water must not be created independently in the cloud and hydrology systems. Sulfur, nitrogen, carbon, iron and other tracked elements must not disappear when a gas becomes aerosol, when aerosol activates into cloud water, or when precipitation deposits it. Energy changes must account for latent heat and radiative exchange. Charge may be represented approximately, but electrical events must have bounded and explainable energy sources.

## 2. Existing Seedrift foundation and confidence boundaries

The current project context identifies these implemented or existing foundations:
- `AtmosphereController` is an autoloaded regional atmosphere system.
- Regional gas composition is seeded from planetary sampling and modified by biome profiles and tectonic offsets.
- Tracked gases include nitrogen, oxygen, carbon dioxide, methane, ammonia, hydrogen sulfide, sulfur dioxide, water vapor and spores.
- Regional wind is seeded by planetary seed and region; storm state can increase wind.
- Regional transport includes neighbor diffusion and first-order upwind advection.
- Biomass and fungal biomass contribute simplified CO2, O2 and spore fluxes.
- Simplified methane oxidation and sulfur deposition are present.
- Local emitters support source identity, position, radius, emissions and lifetime, with bounded emitter count and radius.
- Atmospheric sampling exposes gas composition, oxygen fraction/partial pressure, pressure, temperature, wind, toxicity, breathability and hazard level.
- Regional state is bounded and snapshots/restores are JSON-safe.
- Surface, boundary and upper atmospheric profiles are represented with altitude interpolation and vertical exchange.
- Terrain-influenced wind, pressure and thermal gradients contribute to regional wind.
- Volcanic regions can register SO2/CO2/H2O sources.
- A simplified cloud-water cycle includes humidity/temperature condensation, evaporation, cloud fraction and precipitation; hydrology consumes accumulated precipitation.
- Fungal colonies can register spore/CO2 sources.

These are not evidence that Seedrift currently implements a physically calibrated chemical mechanism, aerosol microphysics, explicit cloud droplet or ice populations, a full radiative-transfer solver, lightning, or a three-dimensional weather model. Those are research proposals unless independently implemented and verified later.

### 2.1 What the existing model is good for

The current architecture can support:
1. Long-lived regional atmospheric composition and hazards.
2. Deterministic transport between neighboring regions.
3. Bounded local emission sources.
4. Coarse coupling to biome productivity, tectonic activity and hydrology.
5. Persistent regional environmental memory.
6. Gameplay-relevant atmospheric sampling.

### 2.2 What it cannot yet claim

Do not describe the current system as:
- A full Navier–Stokes atmosphere or global circulation model.
- A resolved cloud microphysics or aerosol-cloud interaction model.
- A calibrated photochemical mechanism.
- A complete sulfur, nitrogen, carbon or oxidant chemical mechanism.
- A lightning-resolving electrical storm simulator.
- A quantitatively predictive rainfall or climate model.

The appropriate development language is “regional approximation”, “reduced-order process”, “proposed extension” and “calibration target” until the implementation and evidence justify stronger terms.

## 3. Atmospheric composition: from gas list to chemical state

A chemically meaningful atmosphere needs more than a list of independent gas scalars. Each species should have a defined unit, phase, elemental composition, transport behavior, chemical lifetime, source/sink pathways and sampling interpretation.

### 3.1 Species metadata

A species registry should define:
- Stable identifier and display name.
- Molecular mass and elemental formula.
- Gas, particle, aqueous or surface-associated phase.
- Mixing ratio or mass concentration unit.
- Valid temperature and pressure range.
- Whether the species is conserved, reactive, diagnostic or gameplay-only.
- Emission and deposition pathways.
- Chemical reactions and reaction products.
- Toxicity or biological relevance, kept separate from the physical concentration itself.

A species should not be represented by arbitrary normalized units if it participates in pressure, reaction rates or mass conservation. A mixing ratio can be convenient for transport, while mass per volume is useful for deposition and inventory accounting. Conversion must use local pressure and temperature consistently.

### 3.2 Chemical families and reservoirs

Useful atmospheric families include:
- Long-lived background gases: N2, O2, Ar, CO2 and other planetary background constituents.
- Water: vapor, cloud liquid, cloud ice, rain, snow and surface reservoirs.
- Reduced carbon: CH4, CO and selected volatile organic compounds (VOCs).
- Oxidized carbon: CO2 and organic/inorganic aerosol carbon.
- Reactive nitrogen: NO, NO2, nitric acid, ammonia, ammonium and nitrate.
- Reactive sulfur: SO2, sulfuric acid, sulfate and reduced sulfur species.
- Oxidants: OH, HO2, ozone and nitrate radical, potentially represented as diagnostic or reduced chemistry variables.
- Aerosol constituents: sulfate, nitrate, ammonium, organic matter, black carbon, mineral dust, sea salt, volcanic ash, biological particles and spores.
- Trace elements: iron, phosphorus and selected metals carried by particles and deposited to ecosystems.

The full list is not a recommendation to simulate every species everywhere. Start with families and a small set of representative tracers. Expand only when the associated gameplay or planetary process needs the added fidelity.

## 4. Atmospheric oxidation and photochemistry

Atmospheric chemistry is driven by sunlight, temperature, humidity, pressure, emissions and the availability of oxidants. The hydroxyl radical (OH) is a central daytime oxidant for many gases; ozone and nitrate radical chemistry also matter in different atmospheric conditions. A realistic chemical mechanism can contain hundreds or thousands of reactions, which is inappropriate for every distant region in a game.

### 4.1 Reduced oxidation mechanism

A practical reduced model can represent:
- A photochemical activity factor derived from solar zenith angle, cloud optical depth and atmospheric composition.
- An OH-like oxidizing capacity diagnostic.
- First-order or pseudo-first-order oxidation for selected long-lived gases.
- Conversion of SO2 to sulfate precursor pools.
- Oxidation of selected VOC pools into secondary organic aerosol precursor mass.
- Methane lifetime as a slow climate-relevant reservoir rather than a frame-by-frame reaction.
- Ozone production/destruction as a bounded diagnostic only if the precursor chemistry is sufficiently represented.

The reduced mechanism must not imply that OH, ozone and nitrate radical are interchangeable. They have different formation conditions, reaction selectivity and diurnal behavior. If a single “oxidation strength” scalar is used for performance, it should be explicitly documented as a closure variable rather than a physical radical concentration.

### 4.2 Photolysis and sunlight

Photolysis rates depend on the actinic radiation field, not simply on whether the sun is above the horizon. Clouds, aerosols, surface albedo, altitude, solar angle and atmospheric absorption alter available photons. A gameplay-scale approximation can use lookup tables or fitted functions indexed by solar angle, cloud optical depth, aerosol optical depth and altitude band.

Avoid direct per-frame evaluation of a large photochemical reaction network. Compute regional photolysis multipliers at a coarser cadence and cache them until relevant conditions change.

### 4.3 Temperature dependence and numerical stability

Reaction rates often vary strongly with temperature. Use bounded Arrhenius-like parameterizations only over documented temperature ranges. A reaction update must not consume more reactant than is available. For fast reactions, use analytic first-order updates or stable substeps rather than unconstrained explicit Euler updates. For multi-reactant reactions, limit reaction extent by the smallest available stoichiometric supply.

### 4.4 Chemical accounting

Every reaction should declare stoichiometry. For example, oxidation of a sulfur precursor into sulfate transfers sulfur from a gas pool to an oxidized sulfur pool; it does not remove sulfur from the atmosphere. Chemical mass can change between species, but elemental totals should balance except for explicit boundary transfers, deposition, emission or unresolved residuals.

## 5. Aerosol sources, composition and size

Atmospheric aerosol is a population of suspended solid or liquid particles. Particles differ in size, composition, shape, hygroscopicity, optical behavior, settling speed and biological activity. A single aerosol concentration scalar cannot represent all important effects.

### 5.1 Primary sources

Seedrift-relevant primary aerosol sources include:
- Mineral dust from dry soils, exposed sediment, glacial deposits and disturbed ground.
- Sea salt from wave breaking and sea spray.
- Volcanic ash and sulfate precursor gases.
- Wildfire smoke, black carbon and organic particles.
- Biogenic pollen, spores, microbial fragments and plant-derived particles.
- Biological aerosol from ocean spray and decomposing organic matter.
- Combustion and industrial particles where those systems exist.
- Impact ejecta and large geological disturbance events.

Source rates should depend on physical drivers: wind stress, surface moisture, vegetation cover, wave state, fire intensity, eruption intensity and material availability. Do not emit unlimited dust merely because a region is classified as desert.

### 5.2 Size representation

A full particle size distribution is expensive. Recommended levels:
- **Tier 0:** total burden by broad family, suitable for distant regions.
- **Tier 1:** two or three size modes (coarse, accumulation, fine/ultrafine) with mass and number moments.
- **Tier 2:** selected local event distribution for dust storms, volcanic plumes, smoke and intense cloud events.

Mass-only representation cannot reliably estimate particle number or cloud activation. A practical compromise is mass plus number for each broad mode. Number and mass moments should be bounded and internally consistent with plausible particle sizes and densities.

### 5.3 Composition and mixing state

Particles may be internally mixed or externally mixed. Internal mixing means several substances occupy the same particle; external mixing means separate particle populations coexist. Full mixing-state simulation is costly. Seedrift can use a few composition classes with effective hygroscopicity and optical properties. Keep mineral dust, sea salt, smoke/black carbon, sulfate/nitrate and biological particles distinct where their ecological or gameplay behavior differs.

## 6. Aerosol transport, aging and removal

Aerosols are transported by wind, turbulent mixing, convection and gravitational settling. They are also chemically aged, coated by condensates, coagulated, activated into cloud droplets and removed by precipitation.

### 6.1 Transport

Reuse the atmospheric transport framework where appropriate, but do not assume all aerosol modes have identical mobility. Coarse dust settles faster than fine sulfate; sea salt is hygroscopic; smoke may be lofted by convection. Add size-class-dependent settling and deposition velocities.

### 6.2 Coagulation and condensation

Coagulation reduces particle number while approximately conserving particle mass. Condensation of low-volatility vapors increases particle mass and size. These processes can be represented by bounded rates that transfer material between size modes. If the model moves mass from fine to coarse modes, it must update number moments consistently.

### 6.3 Hygroscopic growth

Relative humidity changes particle water uptake. A hygroscopicity parameter such as kappa can support a reduced equilibrium growth approximation. This matters because wet particle size affects light scattering, cloud activation and deposition. Avoid treating humidity-driven water uptake as permanent aerosol mass: aerosol water should return to the vapor or cloud-water ledger when conditions change.

### 6.4 Dry deposition

Dry deposition includes gravitational settling, turbulent transfer, impaction and surface uptake. Deposition depends on particle size, surface roughness, vegetation, snow, water and atmospheric stability. A game model can combine size-class settling with surface-specific deposition multipliers. Deposited material must enter a surface inventory or an explicit unresolved sink ledger.

### 6.5 Wet scavenging

Cloud droplets and precipitation collect aerosols through in-cloud nucleation/activation and below-cloud collision. Rain and snow can remove particles efficiently, but removal depends on size, solubility, cloud structure and precipitation intensity. Wet scavenging should move aerosol mass into cloud water or precipitation, then into soil, surface water, snow or ocean when the precipitation reaches the surface.

## 7. Cloud condensation nuclei and cloud activation

Cloud condensation nuclei (CCN) are aerosol particles that can activate into cloud droplets when supersaturation is sufficient. Activation depends on particle size, composition, hygroscopicity and the local supersaturation history. Aerosol concentration alone is not enough.

### 7.1 Reduced activation model

A tiered implementation can use:
- Aerosol number in a few modes.
- Effective hygroscopicity by mode.
- A diagnosed supersaturation proxy from cooling, uplift and moisture supply.
- An activation fraction or lookup table.
- A droplet number concentration estimate.

Do not simply map “high aerosol” to “high cloud density”. Cloud formation requires water vapor, cooling or uplift, and a suitable thermodynamic state. Aerosols modulate droplet populations after those conditions occur.

### 7.2 Cloud droplet size and optical behavior

For a given liquid water content, more droplets generally imply smaller mean droplet radius. This changes cloud optical depth and shortwave reflectivity. However, cloud thickness, liquid water path, entrainment, precipitation and dynamics also matter. Use a diagnostic effective radius and optical-depth closure, not an unsupported direct mapping from aerosol load to global temperature.

### 7.3 Aerosol-cloud interaction uncertainty

Recent reviews emphasize that aerosol-cloud interactions remain a major uncertainty in climate forcing and precipitation response. Different cloud regimes can respond differently, and aerosol radiative and microphysical pathways interact. Seedrift should expose model parameters as uncertain calibration controls and avoid presenting one universal aerosol-to-rainfall rule.

## 8. Cloud thermodynamics and formation

Clouds form when moist air cools to saturation, often through uplift, convergence, frontal lifting, convection, or radiative cooling. Condensation releases latent heat, which modifies buoyancy and cloud evolution. A cloud model must couple moisture and energy rather than merely increasing a cloud fraction field.

### 8.1 State variables

A practical regional cloud state can include:
- Water vapor mixing ratio.
- Cloud liquid water content.
- Cloud ice water content.
- Cloud fraction or subgrid cloud occupancy.
- Temperature and pressure.
- Vertical motion or a proxy for uplift.
- Droplet and ice crystal number proxies.
- Precipitation water equivalent and phase.
- Cloud optical depth or a diagnostic radiative property.

### 8.2 Saturation and condensation

Use saturation vapor pressure over liquid water or ice according to temperature and phase. Condensation occurs when vapor exceeds saturation; evaporation occurs when cloud liquid is subsaturated. Condensation releases latent heat; evaporation consumes it. Ensure saturation calculations are numerically stable at extreme temperatures and pressure ranges.

### 8.3 Entrainment and mixing

Cloud edges exchange air with the environment. Entrainment can dilute cloud water, alter buoyancy and cause evaporation. A simple cloud lifetime or cloud fraction decay model can approximate unresolved mixing, but it should depend on humidity contrast and cloud regime rather than a single arbitrary timer.

### 8.4 Cloud types and regimes

Different cloud regimes have distinct physical structures:
- Shallow cumulus: boundary-layer thermals, entrainment and intermittent precipitation.
- Deep convection: strong vertical transport, mixed-phase processes, heavy rainfall and lightning potential.
- Stratiform cloud: broad uplift, persistent cloud water/ice and organized precipitation.
- Orographic cloud: terrain-driven uplift and windward/leeward asymmetry.
- Fog and low stratus: near-surface saturation, visibility reduction and surface energy effects.
- Polar mixed-phase cloud: coexistence of supercooled liquid and ice, often persistent and sensitive to ice nucleation.
- High cirrus: ice crystals, upper-level radiation and slow sedimentation.

A regime classifier can select appropriate reduced parameterizations. Do not create a separate bespoke solver for every visual cloud type.

## 9. Warm-cloud microphysics

Warm clouds contain liquid droplets above freezing. Droplets form by activation, grow by vapor diffusion, collide and coalesce, and eventually become drizzle or rain.

### 9.1 Condensation growth

Small droplets grow as water vapor diffuses toward them. Growth depends on supersaturation, temperature, pressure, curvature and solute effects. For a reduced game model, droplet growth can be folded into a relaxation toward a diagnosed cloud water content rather than individually simulating droplets.

### 9.2 Collision-coalescence

Larger droplets fall faster and collide with smaller droplets. Successful coalescence produces larger drops, eventually creating drizzle and rain. A bulk scheme can represent autoconversion from cloud water to rain and accretion of cloud droplets by existing rain.

### 9.3 Rain evaporation and virga

Precipitation may evaporate before reaching the surface if the sub-cloud layer is dry. This cools and moistens the air, can create downdrafts and may produce virga. A regional model can estimate evaporation from precipitation flux, humidity deficit, temperature and fall distance. Rain reaching the ground must be the residual after evaporation, not the full cloud precipitation amount.

### 9.4 Rainfall intensity and extremes

Rainfall should emerge from moisture supply, uplift, cloud water/ice conversion and precipitation efficiency. Extreme rainfall requires event organization and moisture convergence; it should not be a random high-value precipitation roll independent of atmospheric state.

## 10. Ice microphysics and mixed-phase clouds

Cold clouds contain ice crystals; mixed-phase clouds contain both ice and supercooled liquid water. The partition between liquid and ice strongly affects cloud lifetime, radiation and precipitation.

### 10.1 Ice nucleation

Ice can form through homogeneous freezing at sufficiently low temperatures or heterogeneous nucleation on ice-nucleating particles (INPs). INPs include mineral dust and certain biological particles. Nucleation depends on temperature, particle properties and supersaturation.

### 10.2 Vapor deposition, aggregation and riming

Ice crystals grow by vapor deposition, aggregate through collisions, and collect supercooled droplets through riming. Rimed particles can become graupel; larger hail growth may occur in strong convective updrafts. These pathways affect precipitation phase, fall speed and latent heat release.

### 10.3 Wegener–Bergeron–Findeisen process

In mixed-phase conditions, vapor pressure over ice is lower than over liquid water. Ice crystals can grow at the expense of liquid droplets, changing the liquid fraction and precipitation development. The process is not a universal fixed-rate conversion; it depends on temperature, supersaturation, crystal number and transport.

### 10.4 Secondary ice production

Collisions and fragmentation can create additional ice crystals. Recent modeling work indicates substantial uncertainty in the relative importance of primary nucleation, secondary ice production, sedimentation and transport across mixed-phase cloud regimes. Use a bounded optional parameterization and keep uncertainty visible.

### 10.5 Snow and graupel

Precipitation phase at the surface depends on the vertical temperature and humidity profile, not only surface temperature. Snow can melt into rain below a warm layer; rain can freeze into ice pellets or freezing rain in subfreezing layers. A simple vertical-column diagnostic can estimate phase transitions without a full atmospheric column solver.

## 11. Precipitation particle transport and surface delivery

Precipitation is both a water flux and a transport pathway for energy, aerosols, dissolved gases and nutrients.

### 11.1 Hydrometeor classes

Recommended minimum classes:
- Cloud liquid.
- Cloud ice.
- Rain.
- Snow.
- Optional graupel/hail for intense convection.

Each class needs a mass inventory, conversion pathways, fall-speed approximation and surface deposition destination. Number concentration is optional at lower fidelity.

### 11.2 Fall speed and sedimentation

Fall speed depends on particle size, density, shape and air properties. Bulk schemes can use effective terminal velocities. Sedimentation moves water downward and can change the vertical distribution of latent heating. A regional game model can approximate vertical travel time and precipitation flux.

### 11.3 Surface phase and snowpack transfer

Rain enters surface hydrology; snow enters a snowpack/cryosphere inventory. Freezing rain deposits glaze ice. Hail can affect vegetation and surface materials. Snowmelt returns liquid water to hydrology, while sublimation returns vapor to the atmosphere.

### 11.4 Hydrology contract

Atmosphere should publish precipitation by phase and location/time interval. Hydrology owns the receiving surface water ledger. Snow/cryosphere owns snow accumulation and melt. The atmosphere must subtract exactly the water transferred. Avoid double-counting precipitation both as an atmosphere sink and as a hydrology-created source.

## 12. Cloud and aerosol radiative effects

Clouds and aerosols alter the planetary energy budget by scattering, absorbing and emitting radiation. A simplified model should distinguish shortwave solar effects from longwave thermal effects.

### 12.1 Shortwave radiation

Clouds often reflect incoming sunlight, cooling the surface, but the magnitude depends on optical depth, droplet size, cloud fraction, solar angle and surface albedo. Aerosols scatter or absorb sunlight directly; their effects depend on composition and size.

### 12.2 Longwave radiation

Clouds absorb and emit infrared radiation. Low, warm clouds and high, cold clouds can have different net radiative effects. Greenhouse gases also absorb infrared radiation across spectral bands. A single “cloud temperature bonus” is not a physically robust substitute.

### 12.3 Reduced radiative model

A practical game implementation:
- Compute top-of-atmosphere and surface incoming solar energy from sun angle and planetary parameters.
- Estimate cloud shortwave transmissivity/reflectivity from cloud fraction and optical depth.
- Estimate aerosol optical depth from mass, size and composition classes.
- Include simplified longwave greenhouse and cloud emissivity terms.
- Apply surface albedo from snow, ice, water, soil and vegetation.
- Track net energy flux into surface and atmospheric thermal reservoirs.

Use energy-conserving transfers between radiation, atmosphere and surface. Calibration can begin with stable seasonal and day/night behavior rather than global climate prediction.

### 12.4 Cloud feedback caution

Cloud feedbacks vary by altitude, latitude, cloud regime and circulation. Avoid hardcoding all cloud cover as cooling or all cloud cover as warming. Separate shortwave reflection and longwave trapping, then combine them through a net energy budget.

## 13. Atmospheric electricity and lightning

Thunderstorm electrification arises from charge separation in mixed-phase clouds, especially interactions involving ice crystals, graupel and supercooled liquid water. Updrafts and collisions transport charge vertically. When electric fields exceed local breakdown thresholds, lightning discharges occur.

### 13.1 Reduced storm charge model

A game-scale storm object can track:
- Convective intensity/updraft proxy.
- Mixed-phase water/ice availability.
- Graupel/ice collision activity.
- Positive and negative charge reservoirs by cloud layer.
- Electric potential or field-strength proxy.
- Discharge readiness and cooldown.

Charge separation should only develop when the storm has appropriate mixed-phase conditions and sustained vertical motion. Lightning frequency should not be a random property of the “storm” weather label alone.

### 13.2 Lightning event

A discharge can be represented as a bounded event with:
- Origin and path endpoints or simplified strike geometry.
- Energy class and flash duration.
- Thunder/acoustic event.
- Local heating and possible ignition.
- Nitrogen oxide production as a chemical source.
- Temporary electromagnetic/radio disturbance if gameplay needs it.
- Strike damage or hazard probability based on exposure and shelter.

Do not simulate plasma channels or full electromagnetic fields at gameplay scale. The event model can still connect atmospheric electricity to fire, chemistry, sound and ecology.

### 13.3 Thunder propagation

Thunder is a pressure wave. Seedrift's existing bounded acoustic system may support event playback and propagation, but a lightning thunder source should use an appropriate energy/distance model and not claim realistic shockwave simulation. Weather, terrain and obstruction can modify audible range.

### 13.4 Electrical safety and biological impacts

Lightning can ignite vegetation, alter local nitrogen chemistry, damage organisms and create ecological succession patches. Fire ignition probability should depend on strike energy, fuel moisture, fuel load and precipitation. A strike in wet ground should not behave identically to one in dry litter.

## 14. Atmospheric deposition and ecosystem coupling

Atmospheric deposition connects geology, vegetation, soil, freshwater and marine ecosystems. Windblown dust can supply iron and phosphorus to remote ocean regions; aerosols also carry nitrogen, sulfur, trace metals, organic matter and pollutants.

### 14.1 Deposition pathways

Track:
- Dry deposition of gases and particles.
- Wet deposition in rain and snow.
- Fog/cloud-water deposition to vegetation and terrain.
- Snow accumulation and later release during melt.
- Marine deposition to ocean surface and sea ice.
- Volcanic ash deposition and burial.

### 14.2 Soil and vegetation

Deposited nitrogen and sulfur can fertilize or acidify soils depending on chemical form and loading. Dust can alter soil mineral composition. Pollen/spores and microbial particles can contribute to dispersal. Deposition should update soil chemistry and nutrient pools, not directly add an arbitrary plant growth bonus.

### 14.3 Freshwater and wetlands

Wet deposition can change lake and wetland nutrient and acidity budgets. Runoff transfers deposited material into streams and estuaries. Hydrology should carry dissolved and particulate material using the same transport accounting as other sediment/nutrient loads.

### 14.4 Ocean fertilization

Dust and aerosol iron deposition can influence marine productivity, but the biological response depends on iron solubility, nutrient limitation, light, mixing and community composition. Do not translate total dust mass into a universal phytoplankton growth multiplier. Track a soluble bioavailable fraction and route it into the marine nutrient ledger.

### 14.5 Cryosphere deposition

Black carbon and mineral dust deposited on snow or ice can darken the surface and reduce albedo. The effect depends on particle concentration, snow grain size, melt state and burial. Deposition can therefore create a cross-system feedback between fire/dust, snow energy balance and melt.

## 15. Extreme events and atmospheric regimes

Atmospheric hazards should arise from interacting state variables and event histories:
- Dust storms: strong surface wind, dry erodible material, low vegetation cover and source availability.
- Smoke episodes: fire emissions, atmospheric stability, wind and precipitation scavenging.
- Volcanic plumes: eruption intensity, plume height, gas/ash composition, wind and wet removal.
- Severe convection: moisture convergence, instability, uplift and vertical wind structure.
- Hail: strong updrafts and mixed-phase hydrometeor growth.
- Lightning outbreaks: sustained electrified convection.
- Freezing rain: warm-layer melting aloft and a subfreezing near-surface layer.
- Fog: near-surface saturation, cooling or moisture advection.
- Acid deposition: sulfur/nitrogen precursor oxidation, cloud processing and precipitation.
- Toxic gas episodes: source flux, atmospheric stability, wind transport and chemical lifetime.

Compound events are especially important. A wildfire plume can alter cloud condensation and radiation; rain can remove aerosols but also deposit pollutants; dust can fertilize an ocean while reducing snow albedo; a volcanic eruption can inject ash and sulfur gases with different atmospheric lifetimes.

## 16. Quantitative model families and recommended fidelity

### 16.1 Transport and chemistry
- Advection-diffusion-reaction equations for regional gases and aerosol burdens.
- Conservative finite-volume or graph-edge fluxes between region cells.
- First-order and reduced nonlinear reaction kinetics.
- Photolysis lookup tables indexed by solar geometry and optical state.
- Elemental stoichiometry ledgers.

### 16.2 Aerosols
- Modal aerosol schemes with mass and number moments.
- Hygroscopic growth parameterizations.
- Dry deposition velocity and gravitational settling.
- Wet scavenging coefficients linked to cloud/precipitation state.
- CCN/INP activation lookup tables.

### 16.3 Clouds and precipitation
- Bulk single-moment or double-moment microphysics.
- Saturation adjustment for condensation/evaporation.
- Warm-rain autoconversion/accretion closures.
- Mixed-phase nucleation, deposition, aggregation and riming closures.
- Precipitation sedimentation and evaporation.
- Vertical-column thermodynamic phase diagnosis.

### 16.4 Radiation and electricity
- Two-stream or reduced broadband radiative transfer.
- Effective cloud optical depth and aerosol optical depth.
- Surface-atmosphere energy exchange.
- Convective electrification proxy and event-based discharge.
- Lightning-generated NOx and fire ignition coupling.

### 16.5 Fidelity tiers

**Tier A — Global/regional background**
- Few gas families.
- Aerosol mass by broad class.
- Cloud fraction and liquid/ice water reservoirs.
- Coarse radiation and precipitation closure.
- Slow update cadence and persistent state.

**Tier B — Active regional weather**
- Aerosol number and mass modes.
- CCN/INP activation.
- Separate warm and mixed-phase cloud processes.
- Rain/snow phase and wet scavenging.
- Better vertical-column diagnosis and event history.

**Tier C — Local high-fidelity event**
- Storm object with updraft, mixed-phase water and charge.
- Dust/smoke/volcanic plume event.
- Local precipitation particle classes.
- Lightning strikes, thunder and fire interactions.
- Higher update frequency only near player or major event.

Tier transitions must conserve state. When a region is promoted, initialize detailed variables from coarse reservoirs; when demoted, aggregate detailed state back into coarse pools without creating or losing material.

## 17. Proposed Seedrift architecture and ownership

Recommended conceptual modules:
- **AtmosphericSpeciesRegistry:** definitions, units, phase, stoichiometry and process metadata.
- **AtmosphericTransport:** conservative gas and aerosol movement between regions.
- **AtmosphericChemistry:** reduced oxidation and phase conversion.
- **AerosolSystem:** sources, size modes, aging, activation and deposition.
- **CloudMicrophysics:** condensation, evaporation, warm rain and ice processes.
- **RadiationBudget:** solar and longwave energy transfer.
- **StormElectrification:** charge-separation state and lightning events.
- **PrecipitationRouter:** transfers rain/snow and dissolved/particulate loads to surface owners.
- **AtmosphericDiagnostics:** hazard, visibility, air quality, cloud optical properties and weather descriptors.

These are proposed boundaries, not assertions that these scripts currently exist. They can initially be implemented as components within the current controller if splitting files would add needless complexity. Ownership boundaries matter more than file count.

### 17.1 Authority rules

- Atmosphere owns gas, aerosol and cloud reservoirs while airborne.
- Cloud microphysics transforms water between vapor, cloud liquid, cloud ice and precipitation.
- Hydrology owns liquid surface water after delivery.
- Cryosphere owns snow and ice after deposition.
- Soil owns deposited soil nutrients and contaminants after surface transfer.
- Marine systems own material deposited into ocean water and sea ice.
- Vegetation owns plant biomass and canopy interception; intercepted water is transferred, not duplicated.
- Fire system owns active combustion fuel and fire energy; lightning can trigger it but does not own it.
- Radiation budget owns energy flux calculations; atmospheric and surface reservoirs receive the resulting energy transfers.

## 18. State contracts and conservation ledgers

Every process interface should state units, owner, update cadence, spatial support, validity range, and whether the value is prognostic or diagnostic.

### 18.1 Suggested regional atmospheric state

- `gas_mass_by_species`
- `aerosol_mass_by_mode_and_family`
- `aerosol_number_by_mode`
- `water_vapor_mass`
- `cloud_liquid_mass`
- `cloud_ice_mass`
- `rain_mass`
- `snow_mass`
- `cloud_fraction`
- `temperature`
- `pressure`
- `wind_vector`
- `vertical_motion_proxy`
- `cloud_optical_depth`
- `aerosol_optical_depth`
- `photochemical_activity`
- `last_update_tick`
- `deterministic_seed`

### 18.2 Water ledger

Water transfers:
- Surface/plant evaporation to vapor.
- Transpiration to vapor.
- Vapor condensation to cloud liquid or ice.
- Cloud evaporation/sublimation to vapor.
- Cloud conversion to precipitation.
- Precipitation evaporation to vapor.
- Rain delivery to hydrology.
- Snow delivery to cryosphere.
- Cloud interception to canopy/surface.
- Sublimation and melt return flows.

At every update, total water before and after should differ only by explicit external boundary fluxes and documented numerical residuals.

### 18.3 Elemental ledgers

Maintain selected elemental totals across gas, aerosol, cloud water and deposited pools:
- Carbon.
- Nitrogen.
- Sulfur.
- Phosphorus.
- Iron and selected trace elements where modeled.

Aerosol activation must transfer particle material to cloud droplets; it must not erase it. Wet deposition must transfer dissolved/particulate material into surface owners. Chemical reactions must conserve atoms under declared stoichiometry.

### 18.4 Energy ledger

Account for:
- Shortwave absorption/reflection.
- Longwave absorption/emission.
- Sensible heat exchange.
- Latent heat of condensation, freezing, melting, evaporation and sublimation.
- Precipitation enthalpy transfer.
- Volcanic/combustion heat sources where relevant.

A reduced model may use diagnostic radiation and approximate energy pools, but should avoid unexplained temperature jumps.

### 18.5 Charge and event ledger

Charge can be simplified as storm-layer positive/negative reservoirs. Charge separation and discharge should be bounded. Lightning energy must be drawn from the storm's modeled electrical reservoir or event budget. If exact conservation is outside scope, label the approximation and ensure the event cannot generate unlimited energy or repeated strikes without recharge.

## 19. Determinism, scheduling, persistence and performance

Seedrift's current regional simulation already uses deterministic fixed-step scheduling and bounded work. Atmospheric extensions should preserve those principles.

### 19.1 Deterministic update order

A stable regional step should use an explicit sequence:
1. Collect emissions and boundary inputs.
2. Compute transport fluxes from a snapshot of pre-step state.
3. Apply conservative transport.
4. Apply chemistry with bounded reaction extents.
5. Update aerosol aging and activation.
6. Update cloud phase and precipitation.
7. Apply radiative/latent energy transfers.
8. Route completed precipitation and deposition to receiving owners.
9. Update diagnostics and event candidates.
10. Commit state and persistence snapshot.

Avoid order-dependent neighbor updates where one region reads another region's already-mutated state in the same step. Use double buffering or immutable step inputs.

### 19.2 Fixed-step and catch-up

Use bounded fixed-step updates, with accumulated time debt limits and maximum work per frame. Atmospheric chemistry may run less frequently than weather diagnostics. Cloud events can use event-local substeps only while active. Never allow a backlog to cause unbounded frame spikes.

### 19.3 Spatial LOD

- Distant regions: aggregate gas/aerosol/cloud reservoirs.
- Nearby regions: richer vertical profiles and aerosol modes.
- Active storm region: event-local cloud microphysics and electrification.
- Dormant regions: analytical decay, coarse chemistry and integrated deposition.

Promotion/demotion must preserve total mass, elemental composition and energy state.

### 19.4 Persistence

Persist authoritative reservoirs and deterministic event state, not transient derived diagnostics that can be recomputed. Save schema versions and migration defaults. Store active plume/storm identity, seed and lifecycle state only when persistence across saves is required. Ensure old saves remain loadable.

### 19.5 Performance controls

- Cap regional species and aerosol modes.
- Use sparse active reaction lists.
- Cache temperature/photolysis-dependent rate multipliers.
- Skip near-zero pools with safe thresholds and ledgered residuals.
- Use lookup tables for expensive nonlinear closures.
- Bound storm and plume event counts.
- Avoid per-particle nodes; use aggregate fields and event objects.
- Profile before adding parallelism; deterministic reduction order is essential if parallel work is introduced.

## 20. Calibration, datasets and scientific validation targets

Potential authoritative data families include:
- NASA EarthCARE observations for cloud, aerosol and radiation profiling.
- MODIS and VIIRS aerosol optical depth, cloud properties and fire observations.
- CALIPSO lidar aerosol/cloud vertical structure.
- CloudSat precipitation and cloud vertical structure.
- NOAA and national weather-service precipitation, radar, lightning and sounding observations.
- AERONET aerosol optical properties and column aerosol measurements.
- EMEP/ACTRIS and other atmospheric composition networks.
- Global atmospheric chemistry and aerosol reanalysis products.
- Field measurements of wet/dry deposition, cloud water chemistry and aerosol composition.

Use these sources to establish plausible ranges and test qualitative responses. A game-scale model should be evaluated on:
- Stable day/night and seasonal radiative cycles.
- Correct sign and bounded magnitude of humidity/temperature cloud formation responses.
- Mass-conserving aerosol and hydrometeor transfers.
- Plausible rain/snow phase transitions.
- Aerosol wet-scavenging response to precipitation.
- Plausible plume transport and decay.
- Cloud optical response to liquid water and effective droplet size.
- Lightning restricted to suitable electrified storm conditions.
- Deposition effects that propagate through soil, freshwater and marine ledgers.
- Deterministic replay under identical seed, initial state and event sequence.

Do not claim quantitative forecast skill from visual plausibility alone. Separate scientific plausibility, gameplay tuning and predictive accuracy.

## 21. Common modeling failures to avoid

1. Treating aerosol concentration as a direct universal rainfall multiplier.
2. Creating clouds from humidity alone without cooling/saturation or uplift.
3. Treating cloud fraction as equivalent to cloud water mass.
4. Omitting latent heat during phase changes.
5. Creating precipitation without subtracting cloud water.
6. Depositing all aerosols at the same rate regardless of size or surface.
7. Losing aerosol mass when it activates into droplets.
8. Converting all dust into bioavailable iron or phosphorus.
9. Using a single oxidation scalar as if it were a measured OH concentration.
10. Simulating lightning as a random storm visual with no charge/energy state.
11. Applying the same radiation effect to every cloud type.
12. Double-counting precipitation in atmosphere and hydrology.
13. Letting cloud, snow and surface water systems each own duplicate water.
14. Updating neighboring regions in-place and creating order-dependent outcomes.
15. Adding hundreds of chemical species before gameplay needs them.
16. Using a high-resolution solver globally when event-driven local detail would suffice.
17. Treating uncertain aerosol-cloud relationships as settled deterministic laws.
18. Persisting derived state that can be recomputed and then allowing it to drift from authoritative reservoirs.

## 22. Integrated Seedrift process scenarios

### 22.1 Dust storm to marine productivity

Dry exposed soil and strong wind mobilize mineral dust. The atmosphere transports coarse and fine modes at different rates. Some particles settle locally; others travel over the ocean. Cloud processing changes solubility, and wet/dry deposition delivers a fraction of iron and phosphorus to surface waters. Marine productivity responds only if the deposited nutrient is bioavailable and limiting nutrients/light/mixing permit growth. The same plume may darken snow if it crosses a cryosphere region.

### 22.2 Volcanic eruption to atmospheric and ecological response

An eruption injects ash and gases at a plume height determined by eruption energy. Ash settles and scavenges; SO2 oxidizes to sulfate aerosol over time. Aerosol alters optical depth and cloud activation. Deposition changes soil/water chemistry. The model should keep ash and sulfate distinct because their lifetimes, size and radiative effects differ.

### 22.3 Wildfire smoke and cloud interactions

Fire emits black carbon, organic aerosol and gaseous precursors. Smoke transport depends on wind and stability. Aerosol aging changes optical and hygroscopic properties. Cloud activation and precipitation scavenging depend on cloud regime. Smoke deposition changes snow/ice albedo and soil chemistry. Fire effects therefore persist beyond the flame front.

### 22.4 Deep convection and lightning

Moisture convergence and instability create an updraft. Cloud water and ice coexist; riming and collisions produce charge separation. When a bounded electric-field proxy exceeds threshold, a lightning event discharges. The strike creates thunder, local heating, possible ignition and NOx. Rain and downdrafts modify the near-surface atmosphere and hydrology.

### 22.5 Polar mixed-phase cloud and snow feedback

A cold region contains supercooled liquid and ice. Ice nucleating particles influence ice formation; vapor deposition and precipitation change the liquid fraction. Cloud radiation changes surface energy. Snowfall adds to the cryosphere ledger; deposited dust/black carbon changes snow albedo. These processes feed back on melt and local atmospheric stability.

## 23. Recommended implementation sequence (research recommendation only)

1. **Formalize species and units.** Add a registry and explicit phase/element metadata before expanding chemistry.
2. **Add conservation accounting.** Establish water, carbon, nitrogen, sulfur and aerosol transfer ledgers around current atmosphere-hydrology interfaces.
3. **Separate aerosol reservoirs.** Begin with mineral dust, sea salt, smoke/black carbon, sulfate-like and biological modes.
4. **Implement conservative aerosol transport/deposition.** Reuse regional transport but introduce size-dependent settling and wet scavenging.
5. **Improve cloud thermodynamics.** Separate vapor, cloud liquid, cloud ice and precipitation water; include latent heat.
6. **Add warm-rain closure.** Condensation, autoconversion, accretion, evaporation and surface delivery.
7. **Add mixed-phase processes.** Ice nucleation, deposition, aggregation, riming and snow/rain phase diagnosis.
8. **Add reduced radiation.** Couple cloud/aerosol optical effects to surface and atmospheric energy budgets.
9. **Add reduced chemistry.** Begin with sulfur oxidation and selected carbon/nitrogen pathways; preserve stoichiometry.
10. **Add event-based lightning.** Only after storm state includes suitable mixed-phase and updraft conditions.
11. **Connect deposition to soil, freshwater, marine and cryosphere owners.**
12. **Calibrate fidelity tiers.** Use observations to set ranges, then tune gameplay without misrepresenting the model as a forecast system.

This order prioritizes conservation and interface correctness before adding visually compelling but weakly grounded complexity.

## 24. Research conclusions

The atmosphere should become a planetary connector rather than a standalone weather effect. It carries heat, water, chemical precursors, mineral nutrients, pollutants and biological material between land, ocean, ice and living systems. The current Seedrift atmosphere is a useful regional foundation, but its next evolution should formalize phase-aware inventories, chemical stoichiometry and conserved transfers.

The most defensible architecture is a deterministic regional transport system with reduced chemistry, modal aerosol populations, bulk cloud microphysics, explicit precipitation phase routing, broadband radiation and event-based atmospheric electricity. Expensive detail should be activated only where weather events or player proximity justify it. Uncertain processes—especially aerosol-cloud effects and mixed-phase ice production—should remain tunable and explicitly uncertain.

The core rule is simple: **every atmospheric transformation must have an owner, a unit, a source, a sink and a conservation story.** This makes future systems composable and prevents clouds, rain, snow, aerosols and ecological deposition from becoming disconnected visual simulations.

---

## Selected scientific sources

1. Li, T. et al. (2025). “A review of aerosol-cloud interactions: Mechanisms, climate effects, and observation methods.” *Atmospheric Research*. https://doi.org/10.1016/j.atmosres.2025.108267
2. Michibata, T. et al. (2025). “Recent Advances in the Observation and Modeling of Aerosol-Cloud Interactions, Cloud Feedbacks, and Earth’s Energy Imbalance: A Review.” *Current Pollution Reports*. https://doi.org/10.1007/s40726-025-00382-6
3. “Aerosol-Cloud Interactions: Overcoming a Barrier to Projecting Near-Term Climate Evolution and Risk.” *AGU Advances* (2026). https://doi.org/10.1029/2025AV001872
4. “An advanced double-moment cloud microphysics scheme with explicit aerosol-cloud interactions…” *Atmospheric Research* (2026). https://doi.org/10.1016/j.atmosres.2025.108649
5. “Multifaceted aerosol effects on precipitation.” *Nature Geoscience* (2024). https://doi.org/10.1038/s41561-024-01482-6
6. “Interconnection of Aerosol-Cloud Interactions and Cloud Feedback Through Warm Rain Process.” *Journal of Geophysical Research: Atmospheres* (2026). https://doi.org/10.1029/2025JD044854
7. “Large discrepancies in dominant microphysical processes governing mixed-phase clouds across climate models.” *npj Climate and Atmospheric Science* (2026). https://www.nature.com/articles/s41612-026-01342-7
8. “The Impact of Aerosols on Cloud Microphysical Processes: A Theoretical Review” (2025). https://doi.org/10.3390/geosciences15080312
9. “Atmospheric chemistry: from the gas phase to the multiphase system” (2026). https://doi.org/10.1007/s40828-026-00226-w
10. Yue, K. et al. (2026). “An observation-based methodology and application for future atmosphere secondary pollution control via an atmospheric oxidation capacity path tracing approach.” *Atmospheric Chemistry and Physics*, 26, 3195–3210. https://doi.org/10.5194/acp-26-3195-2026
11. “The application and uncertainty of the observation-based model in ozone and secondary aerosols simulation: A review.” *Atmospheric Environment* (2026).
12. “Global dust impacts on biogeochemical cycles and climate.” *Nature Reviews Earth & Environment* (2025).
13. Hamilton, D.S. et al. (2022). “Earth, Wind, Fire, and Pollution: Aerosol Nutrient Sources and Impacts on Ocean Biogeochemistry.” *Annual Review of Marine Science*, 14, 1–28. https://doi.org/10.1146/annurev-marine-031921-013612
14. “Seasonal Variations in Aerosol Trace Element Source Contributions and Deposition Fluxes to the North Pacific Subtropical Gyre.” *Global Biogeochemical Cycles* (2026). https://doi.org/10.1029/2025GB009003
15. NASA EarthCARE mission: https://earth.esa.int/eogateway/missions/earthcare
16. AERONET: https://aeronet.gsfc.nasa.gov/
17. NASA MODIS atmosphere products: https://modis.gsfc.nasa.gov/data/dataprod/
18. CloudSat: https://cloudsat.atmos.colostate.edu/

*This document is research and architecture guidance. It does not assert that the proposed mechanisms have been implemented, tested or calibrated in the Seedrift runtime.*
