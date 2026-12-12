# Seedrift Emergent Biospheres, Planetary History and Non-Predefined Life Research

**Date:** 2026-12-12  
**Project:** Seedrift  
**Status:** Research and architecture proposal; no new runtime implementation or validation is claimed.  
**Scope:** Replace predefined creature/biome placement as the long-term world-generation authority with a history-dependent model in which astronomical and planetary conditions constrain environments, biological possibilities, evolutionary lineages and ecological communities.

## 1. Executive decision

Seedrift should not assume that a generated planet contains Earth-like forests, grazers, predators, insects, fungi or any other familiar creature category. Nor should a biome label automatically select a fixed species roster.

The long-term target is a **history-dependent biosphere**:

**stellar and system history → planetary formation and evolution → geochemical and environmental history → habitable opportunities → (uncertain) origin and persistence of life → inherited variation and evolution → community assembly → ecosystem engineering → changed planetary environment.**

This does not mean every stage can be calculated exactly. Planetary physics and many ecological processes have useful governing models; the origin of life and the exact evolutionary history of an unknown planet remain unresolved. Seedrift must preserve that distinction.

Existing authored organisms (including the current Grazer, Rift Stalker and Lumen Moth) remain useful playable prototypes, test fixtures and examples of current simulation contracts. They must not be treated as universal biological templates or as proof that every generated world should contain those species.

## 2. Scientific basis and limits of inference

### 2.1 Dynamic habitability, not a static habitable checkbox

The National Academies' *Origins, Worlds, and Life* (2023) describes habitability as a continuum that changes over space and time. Stellar evolution, orbital/dynamical history, planetary interiors, water, organic chemistry, nutrients and energy sources interact; life can also modify the environment. A planet may gain, lose or relocate potentially habitable environments during its history.

Seedrift therefore must not infer "life exists" from a single temperature band, an Earth-like radius, a habitable-zone orbit or a biome score. It should calculate environmental histories and evaluate whether particular habitats could support particular modeled processes.

### 2.2 The origin of life is unresolved

NASA astrobiology research explicitly works on the gap between abiotic organic chemistry and the emergence of life, including prebiotic reaction networks, protocell sustainability and early evolution. Organic molecules are not themselves life. A chemically rich environment is not proof of abiogenesis.

Research such as Harrison et al. (2023), *Life as a Guide to Its Own Origins*, discusses a possible continuum involving non-equilibrium geochemical environments, reaction networks, compartmentalization and selectable function. These are active hypotheses and research frameworks, not a universally accepted, complete recipe.

**Engine rule:** Seedrift may model candidate prebiotic environments and alternative origin-of-life hypotheses, but must not claim that a simple threshold or random roll is a scientifically established abiogenesis law. If the game needs life to exist for a playable scenario, it may use an explicit scenario premise or seeded origin event, recorded as an assumption rather than a predicted scientific certainty.

### 2.3 Evolution is constrained but historically contingent

Environmental conditions filter traits; they do not uniquely prescribe a body plan. Mutation, recombination, inheritance, drift, selection, developmental constraints, population structure, ecological interactions, dispersal and historical accidents all affect outcomes. Similar environments can produce convergent functions without producing identical organisms.

A generator should therefore create **lineages and trait histories**, not choose an animal archetype and decorate it with random attributes.

### 2.4 Habitability and detection are different

A world can be habitable without life being present. Life can be present without being detected by a given sensor. Observations can be ambiguous or produce false positives/negatives. Keep authoritative simulated state separate from player observations, scan results and inferred explanations.

## 3. Causal generation hierarchy

### 3.1 Stellar and system boundary conditions

A generated system should establish, at an appropriate fidelity:
- stellar mass, luminosity, spectrum, age and evolution track;
- multiplicity and companion-star dynamics where relevant;
- disk mass, composition, angular momentum and lifetime;
- planetesimal/embryo distributions and accretion history;
- orbital architecture, migration, resonances and long-term stability;
- impact delivery/loss history and volatile inventory.

These inputs influence planetary energy, radiation, tidal forcing, volatile delivery and long-term climate opportunities. Do not assume all systems resemble the Solar System.

### 3.2 Planetary formation and evolution

Planetary properties must be mutually constrained rather than independently randomized. Relevant state includes mass, radius, bulk composition, differentiation, core/mantle/crust structure, heat budget, volatile inventory, rotation, obliquity, orbit, satellites, magnetic-field potential, atmospheric inventory and impact history.

A generated planet's present-day conditions should be explainable by its formation and subsequent history. For example, atmospheric composition must account for sources, sinks, escape, photochemistry, volcanic outgassing, surface/ocean exchange and biological alteration if life is present.

### 3.3 Environmental history and habitat mosaics

A planet does not have one climate or one uniform habitability value. It has spatially and temporally varying environments:
- atmosphere and climate regimes;
- surface and subsurface water/other fluids;
- temperature, pressure, radiation and chemical gradients;
- mineral substrates, nutrients and redox disequilibria;
- geothermal, impact, tidal and photochemical energy sources;
- disturbance regimes, seasonality and long-term climate transitions.

Habitats may occur underground, beneath ice, in oceans, at interfaces, in clouds or in surface environments. A planet may support several distinct habitat types—or none that meet a chosen life model's requirements.

## 4. From chemistry to biological possibility

Do not jump directly from planetary habitability to animal spawning. Use staged candidate models with explicit uncertainty:

1. **Abiotic inventory:** track relevant elements, compounds, phases and reservoirs with mass/charge/energy accounting.
2. **Chemical disequilibrium:** identify available gradients and energy-yielding reaction pathways under the local temperature, pressure, solvent and mineral conditions.
3. **Prebiotic reaction networks:** represent selected experimentally or theoretically supported reaction families with stated validity ranges. Do not simulate all molecular chemistry.
4. **Concentration and compartmentalization:** evaluate candidate mechanisms such as mineral pores, surfaces, vesicles or other compartments only where the chemistry/physics supports them.
5. **Persistence and autocatalysis:** test whether a network can persist, reproduce components, maintain boundaries or amplify useful flux under environmental perturbation.
6. **Heritable variation:** only introduce Darwinian evolutionary dynamics when the modeled system has a defensible mechanism for variation, inheritance and differential persistence/reproduction.
7. **Cellular/ecological diversification:** add complexity only through explicit transitions with energetic, material and developmental constraints.

A candidate pathway is not proof of life. A threshold score is not abiogenesis. Multiple competing hypotheses should be allowed, with confidence and provenance attached.

## 5. Organisms must emerge from lineage constraints, not generic templates

### 5.1 Separate functional requirements from familiar anatomy

A lineage may need to solve problems such as:
- acquiring usable energy and raw materials;
- maintaining a bounded internal environment;
- exchanging matter and energy with its surroundings;
- maintaining structural integrity;
- moving or dispersing, if its niche requires it;
- sensing relevant gradients or signals, if behavior benefits it;
- reproducing and transmitting heritable information;
- repairing damage and managing waste.

These are functional challenges, not a required list of organs. A sessile organism need not evolve legs; an aerial organism needs a viable lift/drag and energy budget; an organism in a dark subsurface habitat should not receive visual adaptations without a plausible selective context.

### 5.2 Trait architecture

Represent inherited and expressed traits as typed, lineage-specific modules rather than one universal "alien creature" record. Candidate trait domains include:
- biochemical/energetic pathway and environmental dependencies;
- boundary/compartment properties;
- structural material and support strategy;
- geometry, size and scaling relationships;
- transport/exchange surfaces and rates;
- locomotion or attachment strategy;
- sensory modalities and detection ranges;
- feeding/resource-acquisition strategy;
- defense, repair, immunity and stress tolerance;
- developmental stages and life-history schedule;
- reproductive mode, propagules and dispersal;
- social/communication behavior where supported;
- symbiotic, parasitic and microbiome dependencies.

Not every lineage uses every module. Trait combinations must satisfy cross-module compatibility, construction/development constraints and energy/material budgets. A random combination of independently rolled traits is not a plausible organism generator.

### 5.3 Genotype, phenotype, plasticity and condition

Keep distinct:
- inherited genetic/regulatory state;
- expressed phenotype;
- reversible acclimation/developmental plasticity;
- current physiological condition;
- learned or lifetime state;
- population/lineage history.

A cold-tolerant phenotype may arise through several different mechanisms; a temperature-affinity scalar alone cannot represent all relevant physiology. Existing grazer thermal/moisture loci are a narrow prototype, not a universal evolutionary model.

### 5.4 Evolutionary mechanisms and guardrails

A lineage model should declare mutation supply, inheritance mode, recombination/transfer where applicable, population size, drift, selection pressures, migration/gene flow, developmental constraints and extinction criteria. Selection acts through differential survival and reproduction in a defined environment; it must not optimize a designer-defined "complexity" or "intelligence" score.

Avoid:
- inevitable progression toward larger or more intelligent organisms;
- assuming every lineage becomes multicellular;
- assuming every planet develops plants, animals, fungi or Earth-like trophic levels;
- unconstrained mutation that produces arbitrary viable body plans;
- instantaneous adaptation to new conditions;
- treating a trait-environment correlation as proof of a causal mechanism.

## 6. Biomes should be derived ecological descriptions

Biome labels should be **derived classifications** over a continuous environmental and ecological field, not primary world-generation switches.

A region's description may summarize:
- climate distributions and seasonality;
- water/solvent availability and hydrology;
- substrate, soil/regolith and mineral chemistry;
- disturbance frequency and intensity;
- primary production or other basal energy throughput;
- dominant functional guilds and community structure;
- vertical structure and habitat connectivity;
- successional stage and historical disturbance;
- uncertainty and observation coverage.

The same climate may support different communities depending on substrate, colonization history, dispersal, competition, mutualists, pathogens and prior disturbances. Conversely, similar ecosystem functions may arise from unfamiliar organisms.

The game may still use readable names such as forest, desert, tundra or reef when appropriate, but those labels must summarize generated state. Alien worlds may require new descriptors, and some regions may not fit terrestrial biome categories.

## 7. Community assembly and ecosystem feedback

Community formation should combine:
- environmental filtering;
- dispersal and colonization;
- competition and facilitation;
- predation, herbivory and other consumption;
- parasitism, disease and immunity;
- symbiosis and mutualism;
- detrital processing and decomposition;
- demographic stochasticity and ecological drift;
- priority effects and disturbance history;
- evolutionary change in interacting lineages.

Represent actual resource/energy/material flows and conditional interactions, not a fixed food-chain template. Include basal producers only where a modeled energy pathway supports them; alternative metabolisms may underpin ecosystems. Decomposers and nutrient recyclers must have plausible substrates and stoichiometric constraints.

Ecosystems feed back into their planet: biological activity can alter atmospheric gases, ocean chemistry, weathering, soil formation, sedimentation, albedo and nutrient cycles. Those changes can modify selection pressures and habitability. Feedbacks must be bounded by conserved reservoirs and rates.

## 8. Seedrift implementation architecture

Do not implement a universal creature generator or one giant biosphere solver. Use domain-owned services and staged contracts.

### 8.1 Proposed layers

1. **Astronomical history service:** stellar/system initial conditions and time-dependent boundary forcing.
2. **Planetary history service:** formation, interior, atmosphere, hydrosphere and geological events.
3. **Habitat field service:** spatial/temporal environmental fields with units, validity and uncertainty.
4. **Prebiotic chemistry experiments:** optional candidate reaction networks and compartment hypotheses, not assumed life.
5. **Lineage and heredity service:** stable lineage IDs, inheritance model, variation and population history.
6. **Phenotype/development service:** maps heritable state plus environment to viable expressed traits.
7. **Organism process services:** physiology, transport, energy, sensing, locomotion, reproduction and defense.
8. **Community assembly service:** colonization, interaction networks, resource fluxes and demographic processes.
9. **Biome/ecoregion description service:** derives names and summaries from generated environmental/community state.
10. **Observation/discovery service:** converts actual state into imperfect sensor/player observations.

### 8.2 Fidelity and storage

- Use detailed individuals only where identity, proximity, interaction or discovery matters.
- Use lineage/population cohorts and regional fluxes for distant or large populations.
- Preserve stable identities and important life histories for discovered or otherwise significant organisms.
- Aggregate anonymous populations only with explicit conservation and disaggregation rules; do not invent precise individual histories after aggregation.
- Persist compact lineage parameters, population statistics, key events, environmental state deltas and deterministic seeds/versions.
- Regenerate presentation geometry, non-authoritative animation and other derivable content.
- Keep simulation fidelity independent of rendering quality.

### 8.3 Determinism and reproducibility

Separate random streams for:
- astronomical/planetary generation;
- abiotic chemical experiments;
- lineage mutation/recombination;
- demographic events;
- behavior;
- presentation/audio.

Every stream must be keyed by stable identity and versioned. A cosmetic random draw must never alter authoritative evolutionary history. Record model versions and scenario assumptions so old worlds do not silently change when algorithms are updated.

### 8.4 Uncertainty and scientific status

Every model contract should identify:
- established physical/biological relationship;
- empirical calibration domain;
- extrapolation beyond observed Earth conditions;
- active scientific hypothesis;
- game abstraction;
- unknown or unsupported mechanism.

Store uncertainty separately from random variation. Randomness represents modeled stochastic events; uncertainty represents limited knowledge or model inadequacy. A stochastic outcome must not disguise an unsupported assumption as scientific prediction.

## 9. Required validation scenarios

The research should be converted into tests before implementation. Initial scenarios:

1. **Sterile world:** a planet with no modeled origin event remains lifeless despite having a potentially habitable environment.
2. **Chemically rich but nonliving world:** abundant organics do not automatically create organisms.
3. **Subsurface habitat:** surface hostility does not erase a separately supported subsurface habitat.
4. **Changing habitability:** stellar/planetary evolution can create, move or destroy habitable regions.
5. **Independent evolutionary histories:** two similar environments can yield different lineages due to distinct histories and stochastic events.
6. **Convergent function:** unrelated lineages can independently develop similar functional solutions without becoming the same species.
7. **No obligatory complexity:** a lineage can remain microbial/simple for deep time or go extinct.
8. **Non-Earth ecology:** a viable community can use a different basal energy pathway and need not contain Earth-like plants or animals.
9. **Biome relabeling:** changing a display classification must not change the underlying environmental or biological state.
10. **Disturbance and succession:** fire-like, impact, volcanic, climatic or chemical disturbances alter communities through explicit processes and recovery constraints.
11. **Conservation:** biomass, elemental nutrients, energy and population transfers balance across active, cohort and dormant representations.
12. **Observation uncertainty:** a scan can miss life or return ambiguous signals without changing authoritative world state.
13. **Deterministic replay:** the same initial conditions, model versions and authoritative random streams reproduce the same modeled history under the declared reproducibility level.
14. **Model uncertainty:** unsupported origin pathways are reported as hypotheses and cannot silently become established facts.

## 10. Relationship to current Seedrift content

Current game-side foundations include seeded planetary generation, environmental/biome sampling, regional hydrology and ecology, flora growth and seed banks, grazer/predator/moth life histories, narrow genetic loci, fungal and microbial decomposition, dormant populations and persistent world saves.

These are useful foundations for ecological simulation. They are not a complete origin-of-life model, a general evolutionary-development engine, a validated alien organism generator, or a full cosmological-to-biosphere pipeline.

Current named organisms should be retained as:
- authored demonstration lineages;
- regression and performance fixtures;
- examples of current physiology/genetics interfaces;
- possible inhabitants of a deliberately authored scenario.

They should not be automatically spawned on every procedurally generated planet. A world-generation scenario may explicitly seed a known lineage, but that should be recorded as authored input.

## 11. Recommended implementation sequence

1. Audit current planet parameters and environment sampler outputs; document units, ranges, causal ownership and versioning.
2. Convert biome labels into derived regional classifications without changing existing gameplay behavior.
3. Define a habitat suitability contract based on multiple necessary conditions and limiting factors, not one score.
4. Define lineage, organism, phenotype, life-stage and population contracts independently of current species scripts.
5. Add deterministic lineage identity and event/provenance records.
6. Build a bounded cohort/individual ecological prototype using authored test lineages first.
7. Add multiple functional guilds and explicit resource/energy budgets; validate community assembly and extinction.
8. Prototype prebiotic chemistry as an isolated research experiment with competing hypotheses and no automatic life guarantee.
9. Only after those gates, evaluate whether a limited origin-of-life pathway is suitable for a playable generated-world mode.
10. Connect stellar/system history to planetary boundary conditions as the separate cosmological research tranche matures.

Do not replace the current playable ecology path until parity, persistence, determinism, conservation, performance and save-migration gates pass.

## 12. Sources and scientific grounding

1. National Academies of Sciences, Engineering, and Medicine (2023), *Origins, Worlds, and Life: A Decadal Strategy for Planetary Science and Astrobiology 2023–2032*, Chapter 13, “Dynamic Habitability.” https://doi.org/10.17226/26522 — emphasizes time-dependent habitability, planetary/stellar feedbacks, water, organics, nutrients and energy; notes that Earth remains the only confirmed inhabited world.
2. NASA, “Core Capability 7 – Astrobiology and Detection of Life.” https://www.nasa.gov/core-capability-7-astrobiology-and-detection-of-life/ — describes the unresolved transition from abiotic organic molecules to life, prebiotic reaction networks, protocell research, environmental limits and biosignature interpretation.
3. NASA Science, “Astrobiology at NASA.” https://science.nasa.gov/astrobiology/at-nasa/ — outlines origin-of-life research and co-evolution between life and planetary environments.
4. Harrison, S. A. et al. (2023), “Life as a Guide to Its Own Origins,” *Annual Review of Ecology, Evolution, and Systematics*, 54:327–350. https://doi.org/10.1146/annurev-ecolsys-110421-101509 — presents a proposed continuum from prebiotic chemistry to protocells, metabolism and genetic systems; this is a research hypothesis framework, not settled consensus.
5. NASA Science, “Are there environments beyond Earth that could be habitable?” https://science.nasa.gov/astrobiology/learning-resources/alp/environments-beyond-earth-habitable/ — illustrates diverse candidate environments and the importance of chemistry, energy and liquid media; examples are not evidence of extraterrestrial life.

## 13. Conclusion

Seedrift's long-term biological world-building should be **history-first, constraint-driven and lineage-based**. Planets establish evolving environmental possibilities; biological systems, if present under the chosen scenario and modeled hypotheses, develop through inheritance, variation, ecological interaction and planetary feedback. Creature names and biome labels are descriptions of outcomes—not instructions that dictate what must exist.

This research changes the target architecture and future content-generation policy. It does not delete current creatures, rewrite the current game, or claim that abiogenesis and alien evolution are solved.
