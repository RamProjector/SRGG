# Seedrift Research: Plant Hydraulics, Photosynthesis, Forest Architecture and Vegetation–Climate Feedbacks

**Date:** 2026-12-02  
**Scope:** Scientific synthesis and proposed simulation architecture. This document is research only; it does not claim that the proposed plant physiology, forest-demography or dynamic vegetation systems are implemented in Seedrift.

## 1. Executive synthesis

Plant function emerges from coupled flows of water, carbon, energy and nutrients across soil, roots, stems, leaves, canopy and atmosphere. Forest form is not a static collection of tree meshes: it is the accumulated outcome of growth, hydraulic limitation, light competition, mechanical loading, disturbance, regeneration and mortality. At landscape scale, vegetation changes climate and hydrology through evapotranspiration, roughness, albedo, interception, carbon storage and atmospheric moisture recycling.

For Seedrift, the most useful conceptual shift is to model vegetation as a hierarchy of linked but differently timed processes:

1. **Fast leaf exchange:** stomatal conductance, photosynthesis, transpiration and leaf temperature respond to light, CO2, vapor pressure deficit (VPD), water status and temperature.
2. **Hydraulic transport:** soil-to-root uptake, xylem conductance, internal water storage, water-potential gradients and embolism risk constrain leaf exchange.
3. **Carbon and nutrient economy:** photosynthetic carbon is partitioned among maintenance, growth, storage, roots, defense, reproduction and symbiotic exchange.
4. **Plant architecture:** leaves, branches, crowns, stems and roots reorganize over seasons to compete for light, water and space while maintaining mechanical stability.
5. **Population and stand dynamics:** recruitment, growth, competition, suppression, mortality, gaps and succession change stand composition and structure.
6. **Landscape feedback:** canopy cover, plant functional composition and disturbance alter surface energy balance, water fluxes, atmospheric humidity, carbon balance and fire conditions.

A credible simulation need not resolve every leaf, vessel or root. It should preserve the causal relationships and conservation constraints that determine observable outcomes. A regional plant cohort can carry aggregate traits and physiological state, while a small number of important or nearby individuals can be represented explicitly.

### Principal research conclusions

- Hydraulic safety is a syndrome of traits, not a single resistance parameter. Xylem vulnerability, stomatal closure, residual conductance, capacitance, rooting access and leaf damage jointly determine drought exposure and survival.
- VPD is an atmospheric driver in its own right. Soil moisture alone cannot explain plant water stress; high atmospheric demand can restrict photosynthesis, growth and survival even when soil water is not yet exhausted.
- Stomata are coupled control elements: opening gains CO2 but increases water loss and hydraulic tension. Closure protects water transport but constrains carbon uptake and evaporative cooling.
- Hydraulic dysfunction and carbon limitation interact. Avoid simplistic universal claims that drought mortality is always hydraulic failure or always carbon starvation.
- Forest crowns are plastic, spatially asymmetric structures. Competition should be evaluated in canopy space as well as by stem distance or biomass.
- Canopy architecture influences light, microclimate, rainfall interception, wind exposure, evapotranspiration and habitat structure.
- C3, C4 and CAM pathways change responses to temperature, CO2, water and light; they are not merely cosmetic biome labels.
- Plant carbon allocation is dynamic and source–sink regulated. Carbon reserves, roots, defense and reproduction compete with stem and leaf growth.
- Vegetation feedbacks can amplify or damp climate stress. Canopy loss may increase surface heating and soil evaporation, while vegetation recovery can rebuild roughness, shade, infiltration and atmospheric moisture recycling.
- Dynamic vegetation models should operate at multiple temporal scales and distinguish individual physiology, cohort demography, stand structure and regional biogeochemistry.

## 2. Plant water relations: the soil–plant–atmosphere continuum

### 2.1 Water potential as the common currency

Water moves along gradients in water potential, conventionally expressed as pressure units such as MPa. A useful conceptual decomposition is:

- Pressure potential: hydrostatic or turgor pressure.
- Osmotic potential: solute effects on water chemical potential.
- Matric potential: binding to soil particles and porous surfaces.
- Gravitational potential: elevation-dependent contribution.

For plant-scale models, the relevant state is a connected gradient from soil water potential through root, stem and leaf tissues to the atmosphere. The atmosphere has a very negative effective water potential under high evaporative demand. Water movement is therefore not simply “soil moisture enters plant”; it is a flow through resistances driven by potential differences.

A first-order flow relation is:

\[
E \approx K_{plant}(\Psi_{soil}-\Psi_{leaf})
\]

where E is transpiration-related water flow, Kplant is effective hydraulic conductance and the potential terms describe the driving gradient. In a more detailed representation, root, stem, branch and leaf conductances form a series/parallel network. The effective conductance is limited by bottlenecks and changes with tissue state, temperature, embolism, aquaporin regulation and soil contact.

Seedrift should not equate volumetric soil water content with plant-available water. Texture, organic matter, salinity, rooting depth, soil structure and the soil water-retention curve determine how much water remains extractable at a given water content. A simplified regional model can store water content by soil layer and use biome/soil parameters to estimate soil water potential and extractable fraction.

### 2.2 Root uptake and rooting depth

Roots explore soil volume rather than drawing uniformly from a single global pool. Uptake depends on:

- Fine-root surface area and density.
- Root distribution with depth and lateral distance.
- Soil water potential and hydraulic conductivity.
- Root–soil contact and rhizosphere conditions.
- Root hydraulic conductance and aquaporin regulation.
- Competing vegetation and microbial activity.
- Oxygen availability, salinity, temperature and compaction.

A useful model separates structural rooting depth from active uptake profile. A deep-rooted plant can access deep reserves, but deep roots do not guarantee high uptake if deep soil is dry, saline, cold, anoxic or poorly connected. Conversely, shallow-rooted species can exploit frequent small rainfall events rapidly.

Hydraulic redistribution occurs when roots move water between soil layers through the plant pathway, often from wetter to drier layers during periods of low transpiration. It can buffer shallow roots, alter rhizosphere moisture and affect neighboring plants or microbes. It is conditional and species-dependent; it should not be implemented as universal net water creation. The regional water ledger must debit and credit the appropriate soil layers.

**Seedrift implication:** root uptake should be a bounded allocation over soil layers. If a plant has access to several layers, the model can calculate layer-specific extraction weights from root density, soil availability and conductance. Hydraulic redistribution can be a later fidelity feature with strict mass conservation.

### 2.3 Xylem transport and embolism

Xylem transports water under tension. Cavitation can form gas-filled embolisms that reduce hydraulic conductivity. Vulnerability curves describe the loss of conductivity as xylem water potential becomes more negative. Common summary traits include the water potential at 50% conductivity loss (P50 or Ψ50) and the water potential at a specified smaller loss (for example P12).

The biological consequence is not a binary alive/dead switch at P50. Hydraulic impairment accumulates across organs, and plants differ in:
- Vulnerability of roots, stems, branches and leaves.
- Hydraulic segmentation, where expendable distal organs may fail before critical stem tissues.
- Redundancy and connectivity of xylem pathways.
- Stomatal closure thresholds.
- Capacitance and stored water.
- Ability to shed leaves or branches.
- Recovery and new xylem formation after stress.

Hydraulic safety margin is commonly framed as the distance between the minimum operating water potential and a damaging or failure threshold. Its sign convention must be made explicit in code and documentation. A plant operating close to its vulnerability threshold has little buffer against a heatwave, soil drying or abrupt VPD rise.

A 2025 meta-analysis across 223 studies found average plastic changes under drier conditions consistent with greater embolism resistance and altered sapwood allocation, but these responses did not necessarily compensate for more negative minimum water potentials. The implication is that adaptation does not eliminate risk when the environment itself becomes more extreme. [Nature Ecology & Evolution, 2025](https://www.nature.com/articles/s41559-025-02830-4).

### 2.4 Hydraulic capacitance and storage

Water is stored in elastic tissues, bark, sapwood, leaves and other compartments. Capacitance allows plants to buffer short-term differences between transpiration and root uptake. It can delay declines in water potential and postpone hydraulic damage, but storage is finite and must be replenished.

A coarse plant state may include:
- Stored water fraction.
- Maximum capacitance.
- Current plant water potential.
- Root uptake rate.
- Transpiration rate.
- Hydraulic conductance multiplier.
- Embolism/dysfunction fraction.

Storage should be depleted by transpiration in excess of uptake and replenished by uptake in excess of transpiration, subject to capacity and conductance. It must not act as an inexhaustible drought reserve. A species with high capacitance may survive a short dry spell yet still fail during prolonged drought.

### 2.5 Hydraulic failure and mortality

Drought mortality can involve interacting pathways:
- Loss of xylem conductivity and inability to supply leaves.
- Turgor loss and tissue dehydration.
- Stomatal closure and reduced carbon uptake.
- Increased maintenance costs and reduced growth.
- Depletion or inaccessibility of nonstructural carbohydrate reserves.
- Phloem transport impairment.
- Leaf and fine-root mortality.
- Pathogen or insect susceptibility.
- Heat injury and membrane damage.
- Failure to recover after rewatering.

The relative importance differs by species, organ, developmental stage and drought trajectory. A 2024 experimental study of Mediterranean cypress seedlings illustrates that mortality can occur before a simple high-embolism threshold is reached, with membrane injury and whole-plant water loss relevant to the point of no return. [Plant Biology, 2024](https://onlinelibrary.wiley.com/doi/10.1111/ppl.14467).

**Modeling rule:** mortality should emerge from accumulated stress and recovery failure, not a single universal drought timer or one Ψ50 comparison. A probabilistic hazard model can combine hydraulic dysfunction, tissue dehydration, carbon reserve, heat stress and pathogen pressure. The model should preserve species differences and uncertainty.

## 3. Stomata, VPD, photosynthesis and leaf energy balance

### 3.1 Stomatal trade-off

Stomata regulate CO2 entry and water vapor loss. Opening increases potential CO2 uptake but also raises transpiration and hydraulic demand. Closing conserves water and can reduce hydraulic risk, but constrains photosynthesis and evaporative cooling.

Stomatal behavior responds to multiple signals:
- Light and photosynthetic demand.
- Internal and external CO2.
- Leaf and air temperature.
- VPD and humidity.
- Soil and leaf water status.
- Abscisic acid and other hormonal signals.
- Hydraulic and guard-cell mechanical feedback.
- Circadian and developmental state.

The VPD response is not fully reducible to a single external humidity sensor. Recent work emphasizes interacting passive hydraulic and active biochemical pathways, and uncertainty about the precise signals experienced by guard cells. A 2026 review discusses how local leaf humidity, transpiration and stomatal aperture are mutually coupled. [Plant Science, 2026](https://www.sciencedirect.com/science/article/pii/S0168945226004413).

### 3.2 VPD as a distinct environmental pressure

VPD is the difference between saturation vapor pressure and actual vapor pressure. It expresses the atmosphere's evaporative demand. It rises with warmer air and/or lower humidity. It is not the same as soil drought: plants may experience high VPD while soil water remains available, or low VPD during a soil drought.

Rising VPD can:
- Increase transpiration demand when stomata remain open.
- Trigger stomatal closure.
- Reduce photosynthesis and growth.
- Increase leaf temperature when evaporative cooling declines.
- Accelerate depletion of plant water stores.
- Increase mortality risk, especially in tall or hydraulically constrained plants.
- Interact with soil moisture to intensify ecosystem drought.

A 2024 review synthesizes the broad effects of rising VPD across natural and managed ecosystems and highlights land–atmosphere feedbacks. [Plant, Cell & Environment, 2024](https://onlinelibrary.wiley.com/doi/10.1111/pce.14846).

For Seedrift, VPD should be derived from local air temperature and humidity (or a consistent atmospheric vapor-pressure representation), then sampled at canopy height. A single global VPD is insufficient where canopy layers and terrain create microclimates.

### 3.3 Photosynthetic pathways

**C3 photosynthesis**
- The Calvin cycle fixes CO2 through Rubisco.
- Photorespiration rises under high temperature and low internal CO2.
- Common among trees, shrubs and cool-season plants.
- Often responds strongly to CO2 availability, temperature, light and water limitation.

**C4 photosynthesis**
- A biochemical CO2-concentrating mechanism reduces photorespiration.
- Often advantageous in warm, bright environments and under some water-limited conditions.
- Has additional energetic costs and is not universally superior.
- Includes many tropical grasses and important crop lineages.

**CAM photosynthesis**
- Temporal separation of initial CO2 uptake and Calvin-cycle fixation.
- Many CAM plants open stomata at night and store carbon as organic acids.
- Often supports high water-use efficiency in arid or epiphytic settings.
- CAM expression can be facultative and vary with drought or development.

Pathway alone is not a complete functional type. Rooting depth, leaf structure, phenology, hydraulic strategy, canopy placement and nutrient economy all matter. A 2024 observation-constrained analysis of C4 vegetation found that global C4 cover and contribution to photosynthetic carbon uptake were not captured perfectly by dynamic vegetation model ensembles, underscoring the value of observations and pathway-aware models. [Nature Communications, 2024](https://www.nature.com/articles/s41467-024-45606-3).

### 3.4 Photosynthetic response and limitation

A practical leaf photosynthesis model should consider:
- Absorbed photosynthetically active radiation (PAR).
- Leaf temperature.
- Intercellular CO2.
- Stomatal conductance.
- Biochemical capacity (for example maximum carboxylation and electron transport capacities).
- Nitrogen and phosphorus status.
- Leaf age and acclimation.
- Water stress and photoinhibition.

At low light, photosynthesis is light-limited. At high light, biochemical capacity, CO2 supply, temperature or water may become limiting. Canopy position changes the light environment: sun leaves and shade leaves can have different morphology and photosynthetic capacity. Leaf-level capacity cannot simply be multiplied by total leaf area without accounting for light attenuation and canopy gradients.

Photosynthetic efficiency is shaped by both climate and plant traits. A 2025 study integrating plant traits, remote sensing and flux observations found that traits such as chlorophyll, leaf longevity and leaf mass per area materially improved explanation of spatiotemporal photosynthetic efficiency compared with climate-only inputs. [Nature Plants, 2025](https://www.nature.com/articles/s41477-025-01958-2).

### 3.5 Leaf energy balance

Leaf temperature depends on absorbed shortwave and longwave radiation, sensible heat exchange, latent heat loss through transpiration, leaf size, orientation, boundary-layer conductance and wind. Therefore:
- Two leaves in the same air temperature can have different temperatures.
- Stomatal closure can reduce evaporative cooling and intensify heat stress.
- Wind can cool leaves while increasing boundary-layer exchange.
- Large leaves can have thicker boundary layers and different heat loads than small leaves.
- Canopy shading reduces radiation and buffers extremes.

A full leaf energy balance is expensive. A useful tiered model can estimate leaf temperature from air temperature, absorbed radiation, wind, leaf size and transpiration, with a simpler canopy-temperature approximation for distant vegetation.

## 4. Carbon allocation, source–sink dynamics and plant growth

### 4.1 Carbon accounting

Photosynthesis creates gross primary production (GPP). Plants use carbon in autotrophic respiration, leaving net primary production (NPP). NPP is allocated to tissues and functions:
- Leaves and photosynthetic stems.
- Fine roots and coarse roots.
- Sapwood and heartwood.
- Reproductive structures and seeds.
- Defense compounds and repair.
- Symbiotic exchange and exudates.
- Nonstructural carbohydrate (NSC) storage.

A model must distinguish gross carbon fixation, respiration, net growth and changes in stored carbon. Carbon should not appear merely because a growth timer elapsed.

### 4.2 Source–sink relationships

Sources supply assimilated carbon or mobilized reserves; sinks consume carbon for growth, maintenance, defense, storage and reproduction. Sink strength varies with development, phenology, injury, resource availability and reproductive state.

Allocation is plastic. During drought, plants may:
- Reduce leaf expansion and shoot growth.
- Increase relative allocation to roots in some contexts.
- Reduce fine-root production if carbon and water are severely constrained.
- Mobilize storage.
- Shed leaves or branches.
- Delay or reduce reproduction.
- Increase defense investment under some stress combinations.

There is no universal fixed root:shoot ratio response. The direction depends on species, stress severity, nutrient availability, developmental stage and time scale. A static biome multiplier cannot represent this complexity.

### 4.3 Nonstructural carbohydrates

NSC pools include soluble sugars and starch. They serve as:
- Short-term buffers between assimilation and demand.
- Substrates for respiration and regrowth.
- Osmotic adjustment contributors.
- Transportable resources for roots, buds and defense.

NSC concentration is not equivalent to whole-plant accessible carbon. Transport can be blocked; tissues may contain reserves that cannot be mobilized quickly; drought can reduce phloem transport; and concentration can rise because growth is inhibited rather than because carbon is abundant.

Seedrift should represent a small number of pools rather than a detailed metabolome:
- Mobile sugar pool.
- Storage starch/reserve pool.
- Structural biomass pools.
- Optional defensive/metabolic allocation pool.

A pool ledger should track photosynthetic input, respiration, tissue construction, storage mobilization and losses.

### 4.4 Growth and allometry

Plant growth changes height, stem diameter, crown dimensions, leaf area and root distribution. These dimensions are constrained by species traits, age, resource access and mechanical stability. Allometric relations are useful priors, not rigid laws. Trees can alter crown width, branch distribution and height growth in response to local competition and disturbance.

Growth should be limited by the tightest relevant resource or process: carbon, water, nutrients, temperature, hydraulic supply, meristem activity or mechanical stability. A simple Liebig-style minimum can be useful for coarse growth, but a more realistic model uses interacting limitation factors and avoids multiplying many arbitrary penalties without calibration.

## 5. Forest architecture and canopy competition

### 5.1 Canopy is a three-dimensional resource field

A forest canopy determines:
- Vertical and horizontal light distribution.
- Rainfall interception and throughfall.
- Wind attenuation and turbulence.
- Humidity and temperature gradients.
- Evapotranspiration and roughness.
- Habitat and movement corridors.
- Fuel continuity and fire behavior.

A stand is not accurately represented by total biomass alone. Two forests with equal biomass can have different height distributions, crown shapes, leaf area, gaps, understory light, root competition and disturbance exposure.

### 5.2 Crown architecture and plasticity

Crown shape reflects species architecture and plastic response to:
- Light direction and intensity.
- Neighboring crowns and crown contact.
- Water availability.
- Wind loading and mechanical stability.
- Fire exposure and resprouting strategy.
- Branch damage and herbivory.
- Age and developmental stage.

A 2025 global analysis using 374,888 trees from 1,914 species found water availability and light competition to be major controls of height–diameter scaling, while wind and fire exposure were important in crown-width variation. Southeast Asian dipterocarps were among the distinctive tall/slender forms identified. This is especially relevant for tropical forest representation: a generic “tree” shape will not capture the architectural spectrum. [Nature Communications, 2025](https://www.nature.com/articles/s41467-025-60262-x).

Crowns can become asymmetric or displaced toward available light. Branch-level interactions and mechanical abrasion can constrain expansion. Crown shyness should not automatically be interpreted as cooperative avoidance; mechanical collision and repeated damage are important candidate mechanisms. A recent 2026 review of terrestrial LiDAR methods describes how canopy competition can be quantified through crown overlap, crown-space occupancy and plastic crown responses, while noting that most available studies are temporally sparse. [Forestry, 2026](https://doi.org/10.1093/forestry/cpag048).

### 5.3 Competition must be resource-specific

Aboveground competition:
- Light interception and shading.
- Crown overlap and lateral space.
- Height advantage and canopy position.
- Wind exposure and mechanical interference.

Belowground competition:
- Root-zone overlap.
- Water extraction by soil layer.
- Nutrient uptake.
- Mycorrhizal associations and rhizosphere interactions.

Competition is asymmetric in many forests: a taller canopy tree can suppress a shorter neighbor more than the reverse. But species can coexist through differences in shade tolerance, rooting depth, phenology, disturbance response and resource use.

A 2025 analysis of more than one million trees across nine European countries found that explicitly considering light competition clarified how competition interacts with climate in predicting tree growth and survival. [Journal of Ecology, 2025](https://besjournals.onlinelibrary.wiley.com/doi/10.1111/1365-2745.14489).

### 5.4 Leaf area index and light attenuation

Leaf area index (LAI) is one-sided leaf area per unit ground area. It is a useful aggregate canopy state but does not describe leaf angle, clumping, vertical distribution or species composition. Light attenuation can be approximated with Beer–Lambert-type relations:

\[
I(z)=I_0\exp(-k\,L(z))
\]

where I0 is incoming light, k is an extinction coefficient and L(z) is cumulative leaf area above a canopy depth. The extinction coefficient depends on leaf angle distribution, clumping and solar geometry.

For Seedrift, use a canopy profile with a few vertical layers and species/cohort-specific leaf area. This captures much of the functional difference without simulating every leaf. A local tree near the player can have a richer crown representation for visual and interaction purposes, while regional cohorts contribute aggregate LAI and shading.

### 5.5 Self-thinning, gap formation and infilling

As stands develop, trees compete for light and belowground resources. Some are suppressed, damaged or die; surviving trees expand into available space. Self-thinning is not a universal fixed density curve. It depends on species, size distribution, disturbance, resource supply and stand structure.

Gap dynamics involve:
1. Canopy tree death or branch loss.
2. Increased light and altered microclimate in the gap.
3. Seed arrival and seed-bank activation.
4. Seedling establishment and herbivory.
5. Sapling growth and competitive filtering.
6. Canopy closure or persistent open structure.

Gap infilling can fail when gaps are too large, seed sources are absent, soils are degraded, drought is severe or browsing pressure is high. A 2025 minimal crown-competition model demonstrated that branch-level competition can reproduce self-thinning, crown asymmetry, gap infilling and limits to infilling, suggesting that crown geometry is more informative than biomass-only competition for some stand dynamics. [Ecological Modelling, 2025](https://www.sciencedirect.com/science/article/pii/S0304380024003983).

### 5.6 Tree mechanics and disturbance

Trees must support their own mass and resist wind, gravity, snow/ice, slope failure and impact. Mechanical stability depends on:
- Stem taper and diameter.
- Wood density, stiffness and strength.
- Root plate geometry and soil anchorage.
- Crown area and drag.
- Branch architecture and flexibility.
- Soil saturation and root damage.
- Wind direction, gustiness and exposure.
- Defects, decay and previous damage.

A simple windthrow risk model can compare estimated wind loading and overturning moment against a species/size/soil-dependent resistance. It should be probabilistic, not a deterministic wind-speed threshold. Saturated soils can reduce anchorage; crown loss can reduce wind load; prior damage and root decay can lower resistance.

## 6. Plant functional types and trait spectra

Functional types should summarize ecological strategy without pretending all members are identical. Useful trait axes include:

- Leaf mass per area and leaf longevity.
- Maximum photosynthetic capacity.
- Stomatal sensitivity to VPD and soil drought.
- Xylem embolism resistance and hydraulic safety margin.
- Rooting depth and fine-root turnover.
- Wood density, stem taper and growth rate.
- Shade tolerance and crown plasticity.
- Deciduous/evergreen phenology.
- Nitrogen fixation and nutrient acquisition.
- Fire resistance, resprouting and bark thickness.
- Seed size, dispersal distance and recruitment strategy.

The leaf economics spectrum is a useful broad pattern: fast-return leaves often have high photosynthetic rates and short lifespans, while conservative leaves tend to be longer-lived and more structurally robust. But this is a spectrum with exceptions and multidimensional trade-offs, not a single axis that predicts every trait.

A useful initial Seedrift functional-type set:
- Fast-growing pioneer tree.
- Shade-tolerant understory tree.
- Tall emergent canopy tree.
- Drought-deciduous tree/shrub.
- Evergreen conservative tree.
- Deep-rooted savanna tree.
- C4 grass.
- C3 grass/forb.
- CAM succulent.
- Nitrogen-fixing woody plant.
- Fire-resprouting shrub/tree.
- Riparian/waterlogged specialist.
- Epiphyte or canopy specialist (later tier).

Species identity can refine each type through trait distributions and genetic/evolutionary variation. Functional type should never hard-code a biome boundary: species distributions emerge from dispersal, establishment, competition and environmental filters.

## 7. Phenology, succession and biome change

### 7.1 Phenology

Budburst, leaf expansion, flowering, fruiting, senescence and dormancy respond to temperature, photoperiod, chilling, water status and resource reserves. Different species use different cues. Climate warming can shift timing and create mismatches with pollinators, herbivores, rainfall and frost risk.

A phenology model should use species-specific cue combinations, not a universal temperature threshold. Seasonal state can alter leaf area, photosynthetic capacity, transpiration, reproductive allocation and litterfall.

### 7.2 Succession and regeneration

Succession is not a guaranteed linear march toward one climax forest. It is shaped by:
- Disturbance regime and recurrence.
- Seed sources and dispersal.
- Seed bank and resprouting.
- Soil condition and nutrient cycling.
- Herbivory and pathogen pressure.
- Light environment and shade tolerance.
- Drought, fire, flood and storm exposure.
- Priority effects and local species pools.

Pioneer species can establish rapidly in open, high-light conditions; later species may tolerate shade and replace them under canopy. Yet repeated disturbance, browsing, fire or altered hydrology can maintain alternative states.

### 7.3 Biome boundaries and migration

Biome shifts occur through changes in establishment, growth, survival and disturbance over many generations. Individual trees do not instantly transform into another biome because a climate label changed. Seed dispersal, generation time, soil legacies and competition create lags.

A regional model should track:
- Climate suitability envelope.
- Recruitment probability.
- Juvenile survival.
- Adult stress and mortality.
- Seed production and dispersal.
- Disturbance-mediated transitions.
- Migration barriers and dispersal limitation.

This allows gradual shifts, range contraction, novel communities and ecological debt rather than instantaneous biome swapping.

## 8. Vegetation–climate and vegetation–hydrology feedbacks

### 8.1 Energy balance and albedo

Vegetation alters how incoming energy is partitioned. Forest canopies often have lower albedo than bright grassland, snow or bare ground, absorbing more shortwave radiation. But canopy shading, evapotranspiration and aerodynamic roughness can cool surfaces and alter boundary-layer exchange. The net climate effect depends on latitude, season, snow, cloud, water availability and canopy structure.

A biome transition can therefore have competing effects:
- Forest expansion may increase carbon storage and evapotranspiration.
- Darker canopy may reduce albedo.
- Increased roughness may enhance turbulent exchange.
- Canopy shade can reduce ground temperature and evaporation.
- Loss of forest can expose soil, alter snow cover and change local energy balance.

Do not encode “more trees = always cooler” or “forest always warms” as universal rules.

### 8.2 Evapotranspiration and atmospheric moisture

Evapotranspiration combines evaporation from soil/wet surfaces and transpiration from plants. Vegetation controls the transpiration fraction through leaf area, stomatal conductance, rooting depth and water status. It also affects interception and the timing of water return to the atmosphere.

Transpired water can contribute to local or downwind precipitation through moisture recycling, but transport depends on atmospheric circulation. Seedrift's atmosphere model already represents simplified regional gas transport and cloud/hydrology; vegetation can contribute bounded water-vapor fluxes into that system. This should not be treated as immediate guaranteed local rainfall.

### 8.3 Surface roughness and wind

Canopies increase aerodynamic roughness and alter wind speed profiles, turbulence and exchange of heat, moisture and gases. Forest edges create strong gradients and exposure effects. Clearing can increase near-surface wind and evaporative demand. These effects can influence fire spread, seed dispersal, pollination and animal movement.

### 8.4 Carbon cycle

Vegetation removes CO2 through photosynthesis and returns carbon through respiration, decomposition, fire and disturbance. Carbon is stored in leaves, wood, roots, litter and soil organic matter. A forest's carbon sink strength depends on growth, mortality, decomposition, disturbance and age structure; standing biomass alone does not reveal current net flux.

Seedrift's atmosphere currently includes simplified CO2 fluxes from biomass/fungal ecology. A future vegetation carbon interface should report net regional flux by process and keep biomass carbon, litter carbon and soil carbon distinct. Carbon mass must be conserved across plant death, litter transfer, decomposition and atmospheric release.

### 8.5 Fire feedbacks

Vegetation controls fuel amount, continuity, moisture and vertical structure. Drought and high VPD can dry fuels; canopy structure affects wind and humidity; species differ in flammability, bark protection, resprouting and post-fire recruitment. Fire changes canopy cover, albedo, roughness, carbon stocks, soil properties and future fuel structure.

Fire–vegetation feedbacks can create persistent states such as grass–fire systems or forest–fire suppression systems, depending on climate and disturbance frequency. Avoid using vegetation density alone as a fire-risk proxy: fuel moisture, fine-fuel continuity, dead material, wind and ignition matter.

## 9. Quantitative model families and appropriate use

### 9.1 Plant hydraulics

Candidate families:
- Soil–plant hydraulic resistance networks.
- Vulnerability curves for xylem conductivity.
- Hydraulic capacitance compartments.
- Root water uptake models.
- Stomatal optimization and empirical stomatal models.
- Plant water potential balance models.

Use a network or lumped compartment model. Explicit vessel-scale fluid simulation is unnecessary for regional ecology and too expensive for ordinary gameplay.

### 9.2 Photosynthesis and canopy exchange

Candidate families:
- Farquhar–von Caemmerer–Berry (FvCB) C3 photosynthesis.
- C4 biochemical models.
- CAM day/night carbon uptake models.
- Ball–Berry or Medlyn-type stomatal formulations.
- Light-use efficiency models.
- Canopy radiative transfer and sun/shade leaf integration.
- Penman–Monteith-type evapotranspiration estimates.

Use biochemical leaf models only for high-fidelity or representative species. A regional tier can use trait-calibrated light-use efficiency with stress scalars and explicit water/carbon budgets.

### 9.3 Carbon and growth

Candidate families:
- Carbon pool/flux models.
- Source–sink allocation models.
- Pipe-model and allometric growth relations.
- Functional balance and optimal allocation models.
- Dynamic energy budget concepts where life-stage allocation matters.
- NSC pool models.

Separate structural biomass from mobile reserves. Ensure carbon input, respiration, tissue production, litterfall and disturbance losses balance.

### 9.4 Forest demography and vegetation dynamics

Candidate families:
- Individual-based forest gap models.
- Cohort-based size-structured models.
- Size- and age-structured matrix models.
- Dynamic global vegetation models (DGVMs).
- Ecosystem demography models.
- Trait-based coexistence and competition models.
- Disturbance and succession models.

An individual-based model is useful near the player or in small research plots. Cohort models are more efficient for distant regions. A hybrid approach is recommended.

### 9.5 Observation and calibration

Relevant evidence sources include:
- Forest inventory and permanent plots.
- Sap flow and leaf gas-exchange measurements.
- Pressure chamber and vulnerability curve datasets.
- Eddy covariance flux towers.
- Remote sensing of LAI, canopy height, vegetation indices and solar-induced fluorescence.
- Terrestrial and airborne LiDAR for crown structure.
- Soil moisture and soil hydraulic datasets.
- Dendrochronology and mortality records.
- Fire history and post-disturbance succession records.

Remote-sensing GPP products have model uncertainty. A 2024 perspective notes substantial structural differences among models and recommends stronger observational constraints, harmonized flux-tower evaluation and trait-informed optimality approaches. [Nature Reviews Earth & Environment, 2024](https://www.nature.com/articles/s43017-024-00601-6).

## 10. Proposed Seedrift architecture

This section is a proposal, not a claim about current runtime implementation.

### 10.1 State hierarchy

**Plant species/functional profile (static or slowly evolving):**
- Photosynthetic pathway.
- Leaf economics traits.
- Stomatal response parameters.
- Hydraulic vulnerability and safety traits.
- Rooting profile.
- Wood density and mechanical parameters.
- Phenology and shade tolerance.
- Carbon allocation preferences.
- Disturbance and regeneration traits.

**Individual or cohort state:**
- Age/size class.
- Height, stem diameter, crown width and crown depth.
- Leaf area and phenological state.
- Root distribution by soil layer.
- Plant water storage and water potential.
- Hydraulic conductance/dysfunction.
- Carbon reserves and structural pools.
- Growth, reproduction and health.
- Recent stress and recovery memory.

**Regional vegetation state:**
- Cohort abundance and biomass by functional type/size.
- Canopy-layer leaf area.
- Canopy cover, gap fraction and height distribution.
- Root extraction demand by soil layer.
- Litter input and plant carbon flux.
- Transpiration and interception.
- Fuel quantity/moisture proxies.
- Recruitment, mortality and disturbance counters.

### 10.2 Proposed process interfaces

1. **Environment sample:** soil-layer water, temperature, nutrients, light, CO2, humidity, wind, pressure and disturbance.
2. **Root uptake:** requests water by soil layer and returns actual uptake constrained by availability and conductance.
3. **Hydraulic update:** updates storage, water potential, conductance and dysfunction risk.
4. **Leaf exchange:** computes photosynthesis, transpiration, stomatal conductance and heat stress.
5. **Carbon allocation:** allocates net carbon to maintenance, tissue growth, storage, defense and reproduction.
6. **Architecture update:** adjusts leaf area, crown dimensions, stem growth and root profile slowly.
7. **Demography:** recruitment, growth-class transition, mortality, seed production and dispersal.
8. **Regional flux export:** returns water vapor, CO2, litter and canopy parameters to atmosphere/hydrology/soil/fire systems.

Each interface should have explicit units, ownership and conservation rules. Plant code should request water, not silently decrement soil state in multiple places. Hydrology should remain the authoritative owner of soil water.

### 10.3 Integration with existing Seedrift systems

Known existing foundations:
- RegionSimulation runs deterministic regional fixed-step simulation with bounded catch-up, region work and persistence.
- AtmosphereController has regional gas layers, wind transport, emitters, humidity/cloud/precipitation approximations and simplified biomass/fungal CO2/O2/spore fluxes.
- Existing ecological and hydrological state is regional and includes dormant fauna and fungal ecology.
- Weather is a weighted state cycle, not a complete physical atmosphere.
- Existing plant–herbivore and pollination research is documented, but this does not establish that plant immunity, hydraulics, detailed canopy structure or vegetation demography are implemented.

Proposed integrations:
- **Hydrology:** plant cohorts request soil water by depth; hydrology applies extraction and returns actual uptake. Root competition must share one water budget.
- **Atmosphere:** vegetation exports transpiration and CO2 fluxes through bounded interfaces. Atmosphere remains responsible for transport and regional humidity.
- **Weather:** rain, heatwaves, wind and VPD drive plant physiology; plant canopy changes microclimate and roughness.
- **Soil and biogeochemistry:** litter and root turnover transfer carbon and nutrients into soil pools; decomposition returns CO2 and nutrients.
- **Fire:** vegetation provides fuel structure, live/dead moisture and species fire traits; fire returns mortality, litter/char and canopy loss.
- **Fauna/herbivory:** edible biomass, defenses, phenology, cover and fruit/seed availability become fauna resources and habitat.
- **Plant interactions:** existing research on herbivory, immunity, chemical ecology, pollination and mycorrhiza can consume or modify plant state through defined interfaces.
- **Rendering:** visual canopy/ground cover is a presentation of ecological state, not the authoritative ecological state itself.

### 10.4 Deterministic bounded scheduling

Use separate update cadences:
- Fast exchange: seconds to minutes in representative active plants or aggregate canopy samples.
- Hydraulic stress: minutes to hours.
- Carbon and growth: hours to days.
- Phenology and architecture: days to weeks or seasonal transitions.
- Recruitment and demography: days to seasons, with event-driven updates.
- Evolutionary trait shifts: generations, not ordinary frame ticks.

Do not run every process every frame. Use deterministic regional fixed steps and seeded event ordering. Distant vegetation should be cohort-simulated; nearby significant plants can be explicit actors. The model should never require iterating every leaf or root for every region.

### 10.5 Fidelity tiers

**Tier 0 — visual only:** existing or placeholder vegetation meshes, no claim of physiological simulation.

**Tier 1 — regional functional cohorts:** plant functional types, seasonal leaf area, biomass, simple growth/mortality, transpiration and carbon flux scalars.

**Tier 2 — coupled plant water and carbon:** soil-layer root uptake, VPD response, plant water storage, stomatal limitation, carbon pools and drought stress memory.

**Tier 3 — spatial forest structure:** tree size classes, crown geometry, canopy light layers, asymmetric competition, gaps, recruitment and disturbance.

**Tier 4 — mechanistic selected species:** C3/C4/CAM pathways, hydraulic vulnerability curves, capacitance, detailed allocation, trait plasticity, species-specific phenology and advanced fire feedbacks.

**Tier 5 — research-grade experiments:** explicit calibration datasets, uncertainty propagation, trait evolution, ecohydrological feedback experiments and validated biome transitions.

The correct target is not Tier 5 everywhere. A hybrid Tier 1–3 world model with selected Tier 4 focal organisms is likely the most useful balance.

## 11. Suggested state contracts and equations

These are conceptual contracts to guide future design, not ready-to-merge code.

### 11.1 Plant water balance

For a time step:

\[
\Delta W = U - T - L
\]

where W is internal water storage, U is root uptake, T is transpiration and L represents other losses. Clamp W to the plant's storage capacity and ensure actual uptake never exceeds soil-layer availability or root conductance.

### 11.2 Soil-layer uptake

For soil layer i:

\[
U_i \propto R_i K_i f(\Psi_i)
\]

where Ri is root presence/density, Ki is effective soil–root conductance and f is a bounded availability function. Normalize requests only where appropriate; do not allow every neighboring plant to independently consume the same soil water.

### 11.3 Hydraulic dysfunction

A vulnerability function maps xylem water potential to fractional conductivity loss. Use species-level curve parameters and an explicit sign convention. Conductance reduction then feeds back into maximum uptake and leaf supply. Avoid a hard threshold at P50.

### 11.4 Stomatal conductance

A stomatal model should be bounded and respond to light, CO2, VPD and water status. It should preserve the trade-off between carbon gain and water loss. A Medlyn-type optimality model is a candidate for research-grade tiers; empirical response curves are more appropriate for low-cost regional simulation.

### 11.5 Carbon budget

\[
C_{available}=GPP-R_a
\]

Then allocate available carbon to growth, storage, defense and reproduction after accounting for maintenance and tissue turnover. The allocation fractions must sum to no more than one; unallocated carbon must be explicitly retained or respired rather than disappearing.

### 11.6 Canopy light

Use cumulative leaf area and a layer-specific extinction coefficient to estimate light availability. For mixed stands, calculate light attenuation by layer and species functional groups. Keep the approximation stable and deterministic.

### 11.7 Mortality risk

Mortality should combine hydraulic dysfunction, heat exposure, carbon reserve, age/size, pathogen/herbivore pressure and disturbance. A hazard probability per interval can be calibrated by species or functional type. Keep reversible stress separate from irreversible damage.

## 12. Common modeling errors to avoid

- Treating soil moisture percentage as plant water potential or directly available water.
- Using rainfall as the only drought driver while ignoring VPD.
- Assuming stomata close only because soil dries.
- Assuming all plants respond to drought by increasing root allocation.
- Treating P50 as a universal death threshold.
- Treating carbon starvation and hydraulic failure as mutually exclusive explanations.
- Assuming high NSC concentration always means abundant usable energy.
- Using a single leaf photosynthesis rate for every canopy position.
- Treating C4 as universally more drought tolerant or productive than C3.
- Treating CAM as simply “desert plant mode” without temporal and facultative variation.
- Modeling trees as symmetric cylinders with circular crowns.
- Using stem distance alone to represent canopy competition.
- Treating self-thinning as a fixed density formula independent of species and disturbance.
- Assuming all gaps rapidly infill.
- Instantly changing biomes when climate state changes.
- Equating canopy cover with biomass, carbon sink strength or habitat quality.
- Allowing transpiration, soil extraction and atmospheric vapor addition to duplicate the same water.
- Allowing carbon to disappear between biomass, litter, soil and atmospheric pools.
- Treating vegetation–climate feedbacks as universally positive or negative.
- Running detailed physiology for every plant every rendered frame.
- Presenting proposed systems as implemented without repository evidence.

## 13. Research gaps and calibration priorities

Before implementation, resolve:
1. What spatial scale represents soil layers and root competition in the current regional simulation?
2. Does the existing hydrology expose authoritative water pools and extraction APIs, or would a new contract be needed?
3. What plant state currently exists in code versus visual-only vegetation?
4. Which species and functional types are required for the first playable biomes?
5. What local climate and soil data will calibrate tropical, seasonal, arid and high-elevation vegetation?
6. How will the system represent leaf area and canopy layers without duplicating rendering state?
7. Which physiological variables materially affect gameplay, ecological outcomes or visible world change?
8. What are the acceptable update rates and maximum regional plant cohorts?
9. How will carbon and water conservation be recorded and debugged?
10. What uncertainty ranges are appropriate for species traits and mortality parameters?
11. How will recovery after drought be distinguished from irreversible tissue damage?
12. How will disturbances create persistent successional pathways rather than deterministic resets?

A high-value initial experiment would compare two contrasting plant strategies under the same rainfall sequence but different VPD trajectories: one fast-growing, high-conductance strategy and one conservative, high-safety/capacitance strategy. Track water potential, stomatal closure, carbon uptake, storage depletion, growth and survival. A second experiment should compare identical stand biomass arranged as a dense even-aged canopy versus a vertically stratified mixed canopy; measure light, transpiration, ground temperature, wind and gap recruitment.

## 14. Implementation sequencing recommendation

Research does not imply immediate implementation. If this subject is later approved for engineering, the safest sequence is:

1. Inspect and document the current plant, ground-cover, soil-water and hydrology code paths.
2. Define one authoritative soil-water ledger and plant uptake interface.
3. Add coarse plant functional profiles and cohort state without changing visuals.
4. Add seasonal leaf-area and simple water/carbon fluxes with conservation diagnostics.
5. Add VPD-aware stomatal limitation and internal water storage.
6. Add size classes, canopy layers and asymmetric light competition.
7. Add recruitment, mortality, gap dynamics and disturbance response.
8. Add selected mechanistic species and calibration experiments.
9. Connect vegetation fluxes to atmosphere, hydrology, soil, fire and fauna only after ownership contracts are explicit.

No step should silently replace existing systems or introduce a second authoritative water or carbon store.

## 15. Selected scientific sources

1. **Limited plastic responses in safety traits support greater hydraulic risk under drier conditions.** Nature Ecology & Evolution (2025). Meta-analysis of 223 studies; hydraulic trait plasticity and residual risk under drying. https://www.nature.com/articles/s41559-025-02830-4
2. **The impacts of rising vapour pressure deficit in natural and managed ecosystems.** Plant, Cell & Environment (2024). VPD impacts on plant function and land–atmosphere interactions. https://onlinelibrary.wiley.com/doi/10.1111/pce.14846
3. **Plant hydraulic traits influencing crop production in water-limited environments.** Plant Physiology (2025). Hydraulic conductance, stomatal traits, drought avoidance and tolerance. https://academic.oup.com/plphys/article/199/3/kiaf521/8286255
4. **Stomatal aperture, VPD and transpiration – The chicken or the egg?** Plant Science (2026). Coupled hydraulic and active stomatal response mechanisms. https://www.sciencedirect.com/science/article/pii/S0168945226004413
5. **Plant hydraulics at the heart of plant, crops and ecosystem functions in the face of climate change.** New Phytologist (2023). Hydraulic integration across plant and ecosystem function. https://nph.onlinelibrary.wiley.com/doi/10.1111/nph.19463
6. **Leaf membrane leakage and xylem hydraulic failure define the point of no return in drought-induced tree mortality in Cupressus sempervirens.** Plant Biology (2024). Whole-plant drought injury and mortality mechanisms. https://onlinelibrary.wiley.com/doi/10.1111/ppl.14467
7. **The global spectrum of tree crown architecture.** Nature Communications (2025). Global tree crown and stem allometry dataset across 1,914 species. https://www.nature.com/articles/s41467-025-60262-x
8. **Light competition affects how tree growth and survival respond to climate.** Journal of Ecology (2025). More than one million trees across nine European countries. https://besjournals.onlinelibrary.wiley.com/doi/10.1111/1365-2745.14489
9. **A minimal model for tree crown competition.** Ecological Modelling (2025). Branch-level competition, self-thinning and gap infilling. https://www.sciencedirect.com/science/article/pii/S0304380024003983
10. **Quantifying the effect of canopy space competition on crown architecture using terrestrial LiDAR: a review.** Forestry (2026). Crown-space metrics and temporal limitations. https://doi.org/10.1093/forestry/cpag048
11. **Plant traits shape global spatiotemporal variations in photosynthetic efficiency.** Nature Plants (2025). Trait-informed photosynthetic efficiency across C3/C4 vegetation. https://www.nature.com/articles/s41477-025-01958-2
12. **Mapping the global distribution of C4 vegetation using observations and optimality theory.** Nature Communications (2024). Observation-constrained C4 distribution and carbon uptake. https://www.nature.com/articles/s41467-024-45606-3
13. **Principles for satellite monitoring of vegetation carbon uptake.** Nature Reviews Earth & Environment (2024). GPP model uncertainty and observational constraints. https://www.nature.com/articles/s43017-024-00601-6

## 16. Scope and implementation status

This document is a research synthesis and architecture proposal. It does not establish that Seedrift currently has mechanistic plant hydraulics, stomatal regulation, C3/C4/CAM photosynthesis, detailed carbon allocation, crown competition, dynamic forest demography or coupled vegetation–climate feedbacks. Existing regional ecology, hydrology, atmosphere and fungal systems are integration foundations, not proof that these proposed plant systems already exist.

No runtime code was changed. No tests, parser checks, gameplay checks, audits or runtime validations were run. No pull request was created and no merge was performed.
