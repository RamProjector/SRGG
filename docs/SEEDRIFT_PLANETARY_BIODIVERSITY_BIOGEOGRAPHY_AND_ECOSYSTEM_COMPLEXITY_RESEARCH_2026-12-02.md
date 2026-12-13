# Seedrift research: planetary biodiversity, biogeography and ecosystem complexity
**Date:** 2026-12-02  
**Scope:** integrated macroecology, spatial population dynamics, biogeography, community assembly, food webs, ecosystem functioning, disturbance and resilience  
**Branch:** feature/biome-ground-cover-instancing  
**Status:** research synthesis and proposed architecture only; no gameplay/runtime implementation.

## 1. Executive synthesis

Planetary biodiversity is not a static list of species assigned to biome IDs. It emerges from spatially structured populations, dispersal, environmental filtering, evolutionary history, interaction networks, disturbance, and exchanges of energy and matter. A credible simulation must represent not only which organisms exist, but where populations persist, how individuals and propagules move, which habitats are reachable, how interactions change, and how ecological functions respond when species or links disappear.

Five coupled scales matter:

1. **Organism and local interaction:** physiology, resource acquisition, predation, competition, mutualism, infection, reproduction and movement.
2. **Population and habitat patch:** abundance, recruitment, mortality, occupancy, local extinction, recolonization, dormancy and genetic exchange.
3. **Landscape and metacommunity:** patch area and quality, corridors, barriers, dispersal kernels, source–sink dynamics, disturbance mosaics and community turnover.
4. **Biome and biogeographic province:** climate envelopes, evolutionary history, regional species pools, endemism, range limits, continental/island history and large-scale gradients.
5. **Planetary biosphere:** global biodiversity patterns, elemental and energy fluxes, ecosystem functions, regime shifts, extinctions and long-term diversification.

These scales should exchange bounded summaries rather than duplicate all detail everywhere. Local ecology can remain agent- and event-rich near the player, while distant populations evolve through deterministic or stochastic cohort models. The planetary layer should conserve quantities and expose uncertainty; it should not pretend that a small set of equations predicts every species response.

A central principle: **connectivity, diversity and complexity are context-dependent properties, not universal bonuses.** Connectivity can rescue isolated populations but also spread pathogens, invasive competitors or synchronized disturbances. Richer food webs can support complementary functions, but topology and interaction strengths determine whether added links stabilize, destabilize or reorganize a system. Diversity can provide functional insurance, yet redundancy is not infinite and unique foundation species can remain irreplaceable.

A 2025 analysis of more than 30,000 species identified recurring core-to-transition organization within biogeographic regions, with distinct combinations of richness, range size, endemicity and transition structure. A 2026 review emphasizes that ecological networks rewire as environments vary rather than remaining static. A 2026 analysis of 318 food webs across marine, freshwater and soil systems found that food-web complexity helps explain biodiversity–function relationships across trophic levels. These findings support regional species pools and dynamic interactions rather than independent biome species lists. [1–3]

## 2. Metrics and vocabulary

- **Taxonomic richness:** number of taxa in a defined sample, area and time window.
- **Abundance:** number or density of individuals; a rich community can still be dominated by one taxon.
- **Evenness:** distribution of abundance among taxa.
- **Occupancy:** fraction of suitable or sampled sites occupied by a taxon.
- **Alpha diversity:** diversity within a local sampling unit.
- **Beta diversity:** compositional difference or turnover among units; partition replacement and nestedness where useful.
- **Gamma diversity:** diversity across a larger region or landscape.
- **Functional diversity:** distribution of traits relevant to ecosystem processes.
- **Phylogenetic diversity:** evolutionary breadth represented by a community.
- **Endemism:** restriction of a taxon's natural range to a particular region.
- **Population viability:** probability or expected persistence under demographic and environmental processes.
- **Ecosystem function:** process rate such as production, decomposition, nutrient retention, pollination or predation.
- **Resistance:** degree to which a system changes under a disturbance.
- **Recovery:** rate and trajectory of return after disturbance.
- **Resilience:** define explicitly as recovery rate, persistence within a basin of attraction, or capacity to reorganize while retaining identity.
- **Stability:** specify invariability, persistence, resistance, recovery or boundedness rather than using an undefined scalar.

Every metric requires a sampling unit, taxonomic resolution, spatial grain, temporal window and observation process. A map of species richness without these is not a complete state variable.

## 3. Spatial population ecology

### 3.1 Local population state

A population is not just an entity count. A minimal state includes abundance or biomass, age/stage structure where relevant, reproductive condition, recruitment, mortality, movement, resource limitation, health/pathogen burden and uncertainty.

For a discrete regional step:

N(i,t+1) = N(i,t) + births - deaths + immigration - emigration.

This is bookkeeping, not a demographic model. Births and deaths should be derived from stage-specific vital rates, density dependence, resource availability, environmental stress and interactions. A logistic approximation, dN/dt = rN(1-N/K), is useful as a baseline but does not capture age structure, Allee effects, seasonal reproduction, resource pulses, stage transitions or stochastic catastrophe. It must not become a universal species law.

Small populations are vulnerable to demographic stochasticity, inbreeding and random age/sex imbalance. Environmental stochasticity affects many individuals simultaneously. Catastrophes can remove populations regardless of normal growth. Allee effects can make recovery difficult below a critical density because mate finding, cooperative defense, pollination or group foraging fails.

### 3.2 Metapopulations and local extinction

A metapopulation consists of spatially separated local populations linked by dispersal. The classical Levins approximation is:

dp/dt = c p(1-p) - e p,

where p is the fraction of patches occupied, c colonization rate and e local extinction rate. It assumes many equivalent patches and simple colonization/extinction processes. It is useful for conceptual thresholds, not a universal engine.

Patch-specific occupancy should depend on patch area and carrying capacity, habitat quality, disturbance history, source population abundance, distance and resistance, propagule pressure, species traits, environmental covariance and establishment requirements.

### 3.3 Source–sink dynamics

A source patch produces surplus individuals; a sink patch has local reproduction below replacement and persists only through immigration. A visually lush patch may be demographically dependent on distant habitat. A seemingly low-quality patch can be a seasonal refuge, stepping stone or temporary resource.

Do not label habitat “good” solely from vegetation density or instantaneous biomass. Track whether local births compensate for deaths, and whether immigration maintains occupancy. This creates consequences when corridors close or source patches are degraded.

### 3.4 Dispersal and establishment

Dispersal is taxon- and life-stage-specific. A simple isotropic kernel may be exponential or Gaussian in distance, but real movement is affected by wind, water flow, terrain, vegetation structure, temperature, moisture, barriers, behavior and propagule size.

A generalized transition weight can be expressed as:

P(i→j) ∝ K_s(d_ij) × Q_j × C_ij × R_ij,

where K_s is a species-specific distance kernel, Q_j destination suitability, C_ij corridor permeability and R_ij directionality or transport assistance from wind, currents or slope. Normalize over reachable destinations and retain probability of remaining or failing to establish.

Separate **movement, arrival, establishment, survival and reproduction**. A propagule landing in a habitat is not successful colonization.

### 3.5 Connectivity is not always beneficial

Connectivity can rescue small populations, restore gene flow, enable recolonization, permit seasonal migration and reconnect mutualists. It can also spread parasites, pathogens and invasive species; expose populations to predators or competitors; synchronize local dynamics; create ecological traps; and facilitate fire spread through continuous fuels.

Model functional connectivity rather than geometric proximity. Different species perceive the same landscape differently. A river can be a corridor for fish, a barrier for terrestrial arthropods and a partial filter for amphibians. A forest edge can be permeable to a generalist but isolating for an interior specialist.

### 3.6 Climate-driven range redistribution

Species ranges can shift, expand, contract, fragment or remain apparently stationary. Temperature is not the only driver: moisture, soil, host availability, competition, predation, landform, currents, dispersal capacity and sampling effort matter. A 2024 synthesis found that a majority—but not all—documented shifts were directionally consistent with climate expectations; substantial variation and counter-directional shifts remain important. [4]

Represent range boundaries as probabilistic occupancy and demographic limits, not a single temperature contour. Track trailing-edge mortality, leading-edge establishment and interior turnover separately. Climate velocity—the speed and direction at which local climate conditions move across geography—is useful exposure information, but it is not a species' realized movement rate.

## 4. Island biogeography and habitat fragmentation

### 4.1 Equilibrium theory and its limits

Classical island biogeography relates richness to immigration and extinction. Immigration tends to decline as the island's species pool fills; extinction tends to rise with resident richness and may be higher on smaller islands. Isolation reduces immigration; area can support larger populations and more habitat types.

Real islands also differ in geological origin and age, elevation and heterogeneity, habitat quality, disturbance, stepping-stone structure, source-region pool, taxon-specific dispersal, evolutionary diversification and extinction. A static equilibrium richness value misses colonization history, adaptive radiation, ecological release, evolutionary lag and delayed extinction.

### 4.2 Habitat islands

Apply island-biogeographic reasoning to isolated mountain summits, alpine meadows, caves, sinkholes, aquifers, lakes, wetlands, hydrothermal vents, cold seeps, canopy patches, old-growth fragments, temporary ponds and disconnected soil/rock microbial habitats. These are habitat islands with distinct dispersal physics, not identical to oceanic islands.

### 4.3 Area, isolation, age and habitat diversity

Larger patches often support more species because they contain more individuals, reduce extinction risk and include more environmental types. Species–area relationships are influenced by passive sampling, habitat heterogeneity, productivity, edge effects and scale. A global synthesis of passive sampling shows that random placement can explain part, but not necessarily all, of the pattern. [5]

A commonly used power law is S = cA^z, where S is richness and A is area. It is empirical, scale-dependent and taxon-dependent. Do not use it to generate a guaranteed species count independent of habitat quality or history.

Age matters because colonization and speciation require time, but old islands can accumulate extinctions or lose habitat through erosion and subsidence. Young islands may be species-poor yet undergoing rapid assembly. A 2026 perspective on deep-time island biogeography highlights the value of combining modern theory with geological and paleontological context, while noting fossil sampling and island-identification limitations. [6]

### 4.4 Dynamic archipelagos

Sea-level change, volcanism, erosion, uplift, glaciation, river capture and tectonic movement alter area and isolation. Habitat patches can emerge, split, merge, migrate or vanish.

Proposed patch variables: stable identity and parent/child lineage; area, perimeter and elevation range; habitat heterogeneity; substrate and hydrology; age and disturbance history; nearest-neighbor distances and directional connectivity; colonization/extinction records; endemic lineages; edge-to-interior ratio and edge microclimate.

Species do not respond equally to fragmentation. Body size, mobility, generation time, specialization, reproduction and habitat requirements alter sensitivity.

## 5. Planetary biodiversity gradients

### 5.1 Latitude

Many taxa exhibit higher richness in tropical regions, but no single mechanism explains all groups. Candidate mechanisms include long-term climatic stability and evolutionary time, energy and productivity, historical area, stronger biotic interactions and specialization, lower seasonal extremes, faster diversification or lower extinction in some clades, and climatic range dynamics.

These mechanisms interact and differ among taxa. Geographic gradients in species interactions vary with climate extremes, temperature, productivity and biodiversity; “tropics have stronger interactions” is insufficient for local prediction. [7]

### 5.2 Elevation, depth and environmental gradients

Elevation and ocean depth create gradients in temperature, pressure, oxygen, light, nutrient supply and habitat structure. Richness can peak at low, middle or multiple elevation bands depending on taxon, region, productivity, area, history and sampling. Marine depth adds pressure, light attenuation, particle flux, oxygen minimum zones and chemosynthetic habitats.

Do not use one universal richness curve for latitude, elevation or depth. Store environmental conditions and species traits; derive patterns from coupled mechanisms and compare emergent patterns with empirical ranges.

### 5.3 Productivity and energy

Energy availability constrains biomass and can support more individuals, potentially reducing stochastic extinction. Productivity can also increase dominance, competition, disease transmission or consumer pressure. Resource supply can shift trophic structure rather than monotonically increasing every diversity metric.

Distinguish primary production, standing biomass, resource turnover, consumer production, detrital flux, nutrient limitation, energy-transfer efficiency and habitat area/heterogeneity. High productivity can coexist with low evenness; low-productivity systems can support specialized, slow-growing taxa.

### 5.4 Heterogeneity and beta diversity

Heterogeneity can increase landscape richness by providing niches and refugia. Extreme, unstable or fragmented heterogeneity can reduce persistence if dispersal is insufficient. Landscape richness can rise through species turnover even when local alpha diversity remains modest.

Separate within-patch diversity, between-patch turnover, regional pool size, functional complementarity and phylogenetic turnover. The 2025 biogeographic-region analysis supports spatial organization with core and transition areas distinguished by range size, richness and endemicity. [1]

### 5.5 Observation bias

Observed richness is not true richness. Detection changes with organism size, activity, season, visibility, depth, habitat complexity and method. Rare species may be present but missed. Fossils and environmental DNA have preservation and transport biases.

Any biodiversity scan should record sampled area/duration, detection probability, taxonomic resolution, method, environmental conditions, false-positive/negative risk and confidence. Player-facing discoveries should depend on an observation model; ecology and knowledge are separate states.

## 6. Community assembly

Community assembly combines environmental filtering, competition, facilitation, dispersal limitation, priority effects and stochastic processes.

**Environmental filtering:** temperature, water, substrate, salinity, oxygen, pH, nutrients and disturbance determine which traits can persist. A realized niche is constrained by competitors, enemies, mutualists, dispersal and historical access—not only physiological tolerance.

**Competition:** exploitative competition depletes shared resources; interference competition directly obstructs or excludes. Coexistence can arise through resource partitioning, temporal separation, spatial heterogeneity, frequency dependence, trade-offs, storage effects and disturbance-mediated coexistence. Lotka–Volterra competition is a minimal model, but constant coefficients hide resource dynamics and environmental dependence. Explicit resource pools are preferable for major limiting resources.

**Facilitation:** organisms improve conditions for others through shading, substrate stabilization, burrows, nutrient fixation, shelter, detoxification, propagule dispersal or hydrological modification. Facilitation may dominate under harsh stress and weaken or reverse under benign conditions when competition strengthens.

**Priority effects:** arrival order can alter community composition. Early colonists pre-empt space, modify soil, pH or oxygen, create habitat or recruit mutualists. Preserve colonization sequence, disturbance legacy and propagule banks; recomputing community composition from current climate alone erases ecological memory.

**Neutral processes:** demographic drift, dispersal limitation and random colonization can shape communities even when species have similar roles. Neutral theory is a null model, not a claim that species are biologically identical.

**Transient coexistence:** a community can persist for a long time while slowly losing species, or appear stable because the observation window is short. Total biomass can remain stable while species identities turn over.

## 7. Food webs and interaction networks

### 7.1 Energy pathways

Food webs include producers, herbivores, predators, omnivores, detritivores, decomposers, parasites and microbial consumers. Detrital pathways—dead biomass, feces, dissolved organic matter and microbial processing—are central, not optional. Represent interaction strength and flux, not only binary links.

A generic biomass balance is dB_i/dt = production - consumption losses - respiration - other losses + movement. Consumer production is constrained by ingestion, assimilation, respiration and waste. Do not create energy when biomass is consumed. Trophic transfer efficiency varies with food quality, temperature, body size, feeding mode and metabolic costs; the “10% rule” is a teaching heuristic, not a universal constant.

### 7.2 Trophic cascades and indirect effects

Predators can regulate herbivores, but net effects depend on alternative prey, habitat, behavior and compensatory interactions. Omnivory and intraguild predation connect trophic levels and can dampen or redirect cascades.

A plausible cascade: predator decline increases herbivore survival; herbivory changes plant recruitment and biomass; vegetation changes soil exposure, infiltration, shade and fire fuel; soil and microclimate alter microbes and nutrient cycling; these feed back into plant recovery and prey supply. Simulate altered rates, not automatic scripted outcomes. Refuges, alternative resources and density dependence can dampen or amplify the chain.

### 7.3 Complexity and stability

Complexity includes richness, connectance, interaction-strength distribution, modularity, trophic diversity, omnivory, compartmentalization and link turnover. No single “complexity” scalar guarantees stability.

A 2026 study of 318 food webs reported that taxon richness across trophic levels was associated with greater ecosystem functioning, with vertical diversity and predator complementarity contributing. This supports explicit multi-trophic complementarity, not the rule that adding any species or link always increases stability. [2]

Stability can mean bounded biomass fluctuations, species persistence, recovery after perturbation, low functional variance, invasion resistance or robustness to network loss. These can conflict. Total production may remain stable during species turnover. A connected network can distribute perturbations or transmit them rapidly, depending on topology and interaction strengths.

### 7.4 Network descriptors and rewiring

Useful descriptors: connectance, degree distribution, weighted degree/strength, modularity, nestedness, trophic coherence, chain length, interaction asymmetry, redundancy, uniqueness and robustness under node/link removal. Compare networks at similar sampling completeness and resolution.

Interactions change with season, life stage, resources, temperature, habitat and abundance. A 2026 review identifies network rewiring as a fundamental response to environmental variability and a key process for ecosystem function. [3] Represent interactions as conditional functions of abundance, environment, resource and life stage. Rewiring does not always rescue a network: alternative partners may be absent, weaker or costly.

### 7.5 Multiplex networks

Taxa participate in trophic, pollination, seed-dispersal, mutualism, host–parasite, competition, microbial cross-feeding, engineering and communication layers. A species may be prey in one layer, a dispersal partner in another and a pathogen host in a third. Loss of a mutualist can reduce reproduction, then prey availability, then trophic structure. Store typed, directed interactions rather than one generic relationship field.

## 8. Biodiversity and ecosystem functioning

Mechanisms include selection/sampling, complementarity, overyielding, insurance, response diversity, functional redundancy and unique contributions. These operate at different scales and can affect production, nutrient retention, decomposition, pollination, predation, carbon storage and water regulation differently.

Redundancy is conditional. Two species may appear functionally redundant under normal conditions but diverge under drought, heat, disease or seasonal scarcity. Track:
- effect traits: influence on ecosystem processes;
- response traits: response to environmental change;
- interaction traits: partners, prey, enemies and competitors;
- dispersal traits: recolonization and range shifts.

Do not combine all functions into one ecosystem-health score. A 2026 synthesis of 423 studies found biodiversity effects vary among functions and services; some regulating functions show additive patterns, while others depend strongly on distinctive foundation taxa. [8]

Model separate fluxes: gross/net primary production; herbivory and predation; detrital input and decomposition; carbon sequestration and respiration; nitrogen fixation/mineralization/loss; phosphorus mobilization/retention; soil formation/erosion; infiltration/evapotranspiration/runoff; pollination/seed dispersal; habitat construction/maintenance.

Function does not equal service. Ecological process rates can be simulated without imposing a human valuation system.

## 9. Biome formation and feedbacks

Biomes are broad formations associated with climate, vegetation structure, soils, disturbance and evolutionary history—not merely temperature-selected IDs. Vegetation changes albedo, roughness, evapotranspiration, infiltration, soil carbon, fuel and nutrient cycling. Feedbacks can reinforce or oppose climatic forcing.

A biome state should include climate normals and variability, seasonal water balance, dominant plant functional types, canopy/ground-cover structure, soil and nutrient limitation, fire/herbivory regimes, hydrological connectivity, disturbance history, succession and foundation species.

Ecotones are transition zones, not necessarily crisp lines. They can contain mixed communities, high turnover, unique microhabitats and range-edge species. Their width changes with topography, variability, disturbance and dispersal. Hard boundaries may be useful for rendering/streaming but are not ecological discontinuities.

Fire depends on ignition, fuel amount/continuity, fuel moisture, weather, topography and barriers. Vegetation affects fuel; fire changes composition, soil, nutrients and habitat mosaics. More biomass does not automatically mean more fire. Repeated fire can shift a forest to grassland or shrubland if regeneration windows are lost, but thresholds are ecosystem-specific.

Herbivores alter recruitment, canopy structure, seed dispersal and fuel. Effects depend on selectivity, density, season, defenses, predators and forage. Grazing is not uniformly beneficial or harmful.

Biome process families differ:
- **Forests:** canopy stratification, gap dynamics, succession, shade, litter, roots, fungal symbioses, fire and windthrow.
- **Grasslands/savannas:** grazing, fire, rainfall pulses, belowground allocation and dormancy.
- **Wetlands:** hydroperiod, redox gradients, sediment trapping, methane, nutrient retention and flood connectivity.
- **Reefs:** carbonate accretion, calcification, bioerosion, symbiosis, light, heat, acidification, storms and recruitment.
- **Deserts:** pulse productivity, soil crusts, seed banks, extreme temperature, water redistribution and dormancy.
- **Tundra/alpine:** freeze-thaw, snow insulation, permafrost, short growing seasons and slow recovery.
- **Caves/subsurface:** energy limitation, hydrological connectivity, mineral chemistry and microbial primary production.

Use functional templates and process modules rather than one hand-authored script per species and cell.

## 10. Disturbance and succession

Characterize disturbance by frequency/return interval, intensity/severity, extent/geometry, duration, seasonality, onset rate, predictability, interaction with prior events and recovery interval relative to generation time.

Fire, flood, drought, storms, landslides, volcanic events, marine heatwaves, hypoxia, disease and grazing pulses have distinct pathways. Compound sequences matter: drought can raise fire probability; fire can increase erosion; erosion can reduce water storage; heavy rain can then export nutrients. Heatwaves can intensify aquatic hypoxia.

Disturbance creates mosaics of patches at different successional stages. This can maintain landscape diversity when refugia remain; excessive frequency or severity can prevent recovery. Succession is not a fixed linear ladder: it can branch, stall, reverse or follow alternative trajectories depending on soil legacies, propagules, herbivory and hydrology.

Persist ecological memory: surviving adults, seed banks, resprouting organs, microbes, fungal networks, nutrient pulses/depletion, soil structure, hydrology, deadwood, microclimate and pathogens. These legacies affect recovery and should not be discarded when visual patches regenerate.

## 11. Resilience and regime shifts

Track population persistence, composition turnover, functional variability, resistance to a specified perturbation, recovery rate, spatial recolonization and network robustness separately.

Alternative persistent states can occur under similar external conditions, such as clear versus turbid shallow lakes or vegetation states maintained by fire/herbivory feedbacks. Hysteresis means reversing the forcing may not reverse the transition along the same path. But complexity alone does not guarantee multistability. A 2024 analysis identifies distinct multistability regimes in complex ecological communities and emphasizes characterizing their fingerprints rather than assuming one generic tipping mechanism. [9]

Potential early-warning indicators include rising variance, increasing autocorrelation, slower recovery, spatial correlation changes and flickering. They can fail under nonstationary forcing, seasonality, noisy observations, abrupt shocks, heterogeneity and short time series. Their absence does not prove safety; their presence does not prove an imminent tipping point. Warnings should be probabilistic and confidence-qualified.

## 12. Evolutionary biogeography

Distributions arise through dispersal into new regions and vicariance when barriers divide ancestral ranges. Plate movement, mountain uplift, river capture, sea-level change, glaciation and ocean circulation create/remove barriers.

Speciation modes include allopatric, peripatric, parapatric and sympatric divergence. These are long-timescale outcomes, not immediate reactions to crossing a biome boundary. Adaptive radiation can follow ecological opportunity, mass extinction, key innovations or release from competitors, but vacant niches do not guarantee new species.

Gene flow can restore variation and reduce inbreeding, but can swamp local adaptation. Hybridization can introduce adaptive alleles or reduce fitness through incompatibilities. Evolutionary rescue requires adaptation fast enough to prevent extinction and depends on standing variation, mutation, generation time, population size and selection.

Track trait distributions or genetic variation in focal populations rather than mutating every organism's complete genome each tick. Organisms also construct niches: plants change soils and microclimate, burrowers alter aeration and water flow, microbes change redox chemistry, reef builders create substrate. Evolution and ecosystem engineering feed back.

## 13. Quantitative model toolkit

| Process | Candidate abstraction | Main caveat |
|---|---|---|
| Local population | Stage-structured or biomass balance | Vital rates need calibration |
| Metapopulation | Patch occupancy / colonization–extinction | Equivalent-patch assumptions often fail |
| Dispersal | Species-specific kernel with resistance | Arrival is not establishment |
| Island richness | Immigration–extinction equilibrium | Ignores history and habitat quality |
| Species–area | S = cA^z | Scale and sampling dependent |
| Competition | Resource-mediated or Lotka–Volterra | Constant coefficients can mislead |
| Consumer–resource | Bioenergetic/allometric food web | Parameter uncertainty and stiffness |
| Food-web topology | Weighted directed multilayer graph | Incomplete sampling biases metrics |
| BEF | Complementarity/selection/insurance | Functions respond differently |
| Disturbance | Frequency/severity/extent process | Compound effects are nonlinear |
| Succession | State-transition or patch model | Not always linear or deterministic |
| Range dynamics | Occupancy + suitability + dispersal | Climate-only envelopes omit interactions |
| Evolution | Quantitative genetics/adaptive dynamics | Long timescales and uncertain traits |
| Regime shift | Nonlinear feedback/stability analysis | Early warnings unreliable |

For patch occupancy, a discrete colonization probability can be expressed as P(z(i,t+1)=1 | z(i,t)=0) = 1-exp(-lambda(i,t)), where lambda depends on occupied sources, propagule pressure, connectivity and suitability. Extinction probability can be 1-exp(-mu(i,t)), where mu depends on area, quality, abundance, disturbance and demographic risk. Key random streams to stable species, patch and epoch IDs, not frame order.

Represent habitat patches as nodes and movement pathways as weighted directed edges. Edge weight is species- or guild-specific permeability, not merely inverse distance. Use a shared physical landscape graph and derive taxon-specific resistance views.

Represent interaction layers with typed edges. Store source/target IDs, interaction type/direction, strength or flux, environmental/seasonal modifiers, evidence/confidence, persistence/rewiring rule and provenance (observed, inferred, generated). Sparse adjacency is preferable to dense all-pairs matrices.

For every trophic transfer, subtract ingested material from source pools; partition assimilation into production and respiration; route unassimilated material to detritus/waste; route mortality to detritus; constrain production by available energy and nutrients. Biomass/detrital pools should carry elemental masses or ratios where modeled. Use residual diagnostics to detect drift.

True occupancy/abundance must be distinct from player detection. With detection probability q, the chance of missing a present species after n independent samples is approximately (1-q)^n. Independence is often imperfect, so a bounded observation model should account for repeated conditions and survey method.

## 14. Proposed Seedrift architecture

### 14.1 Existing foundations

Known project foundations include seeded planetary sampling for climate/moisture/elevation/biome; regional fixed-step ecology at 8 m region scale; bounded deterministic updates and time-debt limits; regional hydrological/ecological state; dormant fauna records and coarse off-screen physiology; fungal ecology and indexes; regional atmosphere, wind, weather approximation and hydrological coupling; snapshots/restoration; acoustic propagation and bounded creature scheduling.

These provide useful substrate, but do **not** establish a complete population-genetic, metapopulation, macroevolutionary, global biodiversity, food-web or biogeographic engine. Those remain proposed until verified in code and tested.

### 14.2 Proposed hierarchy

**Planetary province:** climate/geological history summaries, regional species pools, endemic lineages, biome transitions, broad barriers/corridors, long-term extinction/speciation.

**Landscape/watershed/habitat network:** patch identity, area, quality, succession, disturbance history, connectivity graph, species-specific permeability, source–sink and seasonal resource relations.

**Regional population:** guild/species abundance, biomass, stage structure, occupancy, births, deaths, recruitment, movement, local interactions and resource constraints; dormant summaries and uncertainty.

**Local active simulation:** visible organisms, near-field movement and interactions, local habitat modification and immediate disturbance; reconcile with regional population budgets.

**Observation/discovery:** survey effort, detection probability, discovered taxa, uncertain identification, tracks/calls/spores/eDNA and confidence distinct from true state.

### 14.3 Proposed data contracts

A HabitatPatchState should contain stable patch ID and bounds; habitat class and continuous environmental descriptors; area, edge ratio and heterogeneity; soil/substrate and hydrology; disturbance/succession; carrying-capacity modifiers; connectivity summary; update epoch and schema version.

A PopulationPatchState should contain taxon/guild ID; abundance/biomass and optional stage cohorts; occupancy and trend; births, deaths, immigration and emigration; resource limitation/stress; pathogen burden where modeled; uncertainty and last-updated epoch.

A SpeciesTraitProfile should contain thermal/moisture/oxygen/salinity tolerances; resource/habitat requirements; body size/metabolic class; dispersal mode/kernel/barriers; generation time and reproduction; trophic role/interactions; response/effect/engineering traits; disturbance sensitivity/recovery; dormancy/propagule traits; confidence/provenance and valid environmental envelope.

An EcologicalInteraction should contain source/target IDs; type/direction; strength/flux or bounded effect; environmental/seasonal conditions; evidence/confidence; start/end epoch and rewiring status.

A DisturbancePatchRecord should contain event type, epoch and footprint; intensity/severity/duration/season; affected variables; direct mortality and indirect effects; legacy state and recovery trajectory.

### 14.4 Active/dormant reconciliation

The dormant-fauna system is a useful foundation, but macroecological consistency requires:
1. Reserve a population budget when regional populations are promoted to active actors.
2. Update regional ledgers for active births, deaths, migration, predation and harvest.
3. Summarize actor state when actors become dormant without duplicating abundance.
4. Reconcile stable actor IDs or cohort accounting.
5. Prevent double counting during streaming transitions and save/restore.
6. If local simulation cannot represent every individual, use weighted cohort representatives with defined error bounds.

Do not independently simulate the same population in dormant regional state and active scene.

### 14.5 Fidelity tiers

- **Tier 0 — biome/guild potential:** seeded suitability and a few functional guilds; distant background.
- **Tier 1 — patch occupancy/abundance:** occupancy, coarse biomass, colonization/extinction, dispersal and disturbance; adjacent/visited landscapes.
- **Tier 2 — structured populations/networks:** stage cohorts, seasonal movement, weighted trophic links, selected mutualisms and disease; important regions.
- **Tier 3 — active local ecology:** individual actors, movement, behavior, detailed interactions and local feedback; near player/focal encounters.

Fidelity should depend on ecological importance, proximity, player history and event relevance—not distance alone. A remote source population may require high fidelity if it controls a migration or local extinction outcome.

## 15. Numerical and simulation safeguards

1. Conserve population, biomass, carbon, nitrogen, phosphorus, water and energy where modeled.
2. Bound births, mortality, dispersal and interaction effects.
3. Prevent negative abundance, biomass, nutrients and water with conservative updates or flux limiting.
4. Use stable IDs for species, patches, cohorts and actors across streaming and saves.
5. Key deterministic random streams to stable IDs and epochs, not frame/traversal order.
6. Use multirate stepping for movement, demography, phenology and geological evolution.
7. Define event ordering for disturbance, mortality, dispersal, reproduction and resources.
8. Prevent double counting between active actors, dormant cohorts and regional totals.
9. Use sparse networks; evaluate only plausible links.
10. Distinguish measured, inferred, generated and unknown parameters.
11. Do not equate undiscovered with absent.
12. Aggregate to guild/cohort state under budget pressure without losing total mass or abundance.
13. Version persistent state and provide old-save defaults.
14. Region streaming must not erase demographic or disturbance history.
15. Route causal changes through explicit fluxes and state transitions, not unrelated scripted modifiers.

## 16. Proposed implementation order (not executed)

1. Audit actual regional ecology and dormant-fauna contracts before adding systems.
2. Define shared patch/region identity and spatial hierarchy.
3. Add population accounting and active/dormant reconciliation.
4. Introduce guild-level patch occupancy and dispersal for a few representative guilds.
5. Add patch quality, source–sink and disturbance legacy.
6. Separate observation/detection from player discovery.
7. Add selected weighted trophic interactions and detrital flux accounting.
8. Add functional diversity and function-specific ecosystem outputs.
9. Add dynamic rewiring and mutualistic/host-parasite layers where gameplay requires them.
10. Add regional species pools, endemism, evolutionary history and deep-time transitions after persistence/accounting is robust.
11. Calibrate emergent richness, occupancy, turnover, biomass and recovery against plausible reference ranges.
12. Expand fidelity only when profiling supports it.

The order prioritizes identity, ledgers and connectivity before adding more species. More agents without population reconciliation increase visual density while reducing ecological coherence.

## 17. Calibration, verification and research limits

A future implementation should be evaluated against species–area slopes at multiple grains; occupancy-abundance relationships; range-size distributions; alpha/beta/gamma diversity; turnover after disturbance; dispersal/recolonization time; source–sink dependence; trophic biomass pyramids and energy budgets; decomposition/nutrient retention; network degree/interaction-strength distributions; temporal variability/recovery; fragmentation/corridor responses; detection probability and survey completeness.

Avoid overfitting one biome or species. Use held-out regions, sensitivity analysis and uncertainty intervals. For invented organisms and a fictional planet, Earth patterns are constraints and analogues, not mandatory targets.

Uncertainties: no universal explanation covers every biodiversity gradient; species–area relationships are scale- and sampling-dependent; connectivity effects depend on taxa, disease, disturbance and network structure; food-web complexity does not map monotonically to every stability metric; BEF relationships vary among functions; regime shifts and early warnings remain difficult to forecast; deep-time biogeography is limited by incomplete fossil records. Proposed contracts and tiers have not been integrated or runtime-tested.

## 18. Sources

1. Astigarraga et al. (2025), “A general rule on the organization of biodiversity in Earth’s biogeographical regions,” Nature Ecology & Evolution. https://doi.org/10.1038/s41559-025-02724-5
2. Barnes et al. (2026), “Food web complexity underlies biodiversity effects on ecosystem functioning,” Nature. https://doi.org/10.1038/s41586-026-10710-5
3. “The rewiring of ecological networks in a variable world” (2026), Nature Reviews Biodiversity. https://www.nature.com/articles/s44358-026-00159-9
4. “Mechanisms, detection and impacts of species redistributions under climate change” (2024), Nature Reviews Earth & Environment. https://doi.org/10.1038/s43017-024-00527-z
5. Ferreira da Silva, Mendes & Prevedello (2024), “How important is passive sampling to explain species-area relationships? A global synthesis,” Landscape Ecology. https://doi.org/10.1007/s10980-024-01819-x
6. Jezierski et al. (2026), “Island biogeography in deep time,” Nature Reviews Biodiversity. https://www.nature.com/articles/s44358-026-00209-2
7. Hargreaves (2024), “Geographic Gradients in Species Interactions: From Latitudinal Patterns to Ecological Mechanisms,” Annual Review of Ecology, Evolution, and Systematics. https://doi.org/10.1146/annurev-ecolsys-110421-102810
8. Woodward et al. (2026), “Biodiversity safeguards ecosystem services and functions worldwide,” Nature Ecology & Evolution. https://doi.org/10.1038/s41559-026-03200-4
9. “A taxonomy of multiple stable states in complex ecological communities” (2024), Ecology Letters. https://doi.org/10.1111/ele.14413
10. Benavides Rios et al. (2024), “Species distribution models and island biogeography: Challenges and prospects,” Global Ecology and Conservation. https://doi.org/10.1016/j.gecco.2024.e02943
11. Lamont & Pausas (2024), “Species richness–environmental diversity relationships are shaped by the underlying species–area curves and negative secondary effects.” https://doi.org/10.1007/s12080-024-00592-6
12. “Linking biodiversity and biotic interactions to ecosystem functioning” (2024), Sustainable Agriculture Research. https://doi.org/10.1002/sae2.12119

## 19. Seedrift-specific conclusion

The next meaningful ecological leap is not simply adding hundreds of species. It is connecting the seeded planet and regional ecology to spatial population accounting, habitat-patch connectivity, species-specific dispersal, dynamic interactions and function-specific ecosystem fluxes. That creates causal continuity between a local encounter and a planetary pattern: a corridor enables recolonization; disturbance fragments a source population; a foundation species alters habitat; trophic change affects vegetation and nutrient cycling; long-term isolation creates endemic lineages.

Establish identities, ledgers, spatial links and active/dormant reconciliation first. Increase biological complexity only where causality, conservation and performance can be preserved. This document records research direction; it does not claim implementation, validation or testing in the current branch.
