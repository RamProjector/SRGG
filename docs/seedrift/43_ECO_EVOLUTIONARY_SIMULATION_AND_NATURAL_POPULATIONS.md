# 43. Eco-Evolutionary Simulation: Natural Populations, Reproduction, and Long-Term Change

**Status:** Research synthesis + proposed simulation architecture. Not approved Kharon canon and not implemented runtime functionality.
**Scope:** Population establishment, life cycles, reproduction, inheritance, ecological interactions, adaptation, migration, extinction, and accelerated-time simulation.

## 1. Executive conclusion

A convincing naturally changing ecosystem does not require every organism to be a full AI actor at all times, nor does it require simulating atoms, molecules, or every genetic reaction.

The recommended architecture is a **hybrid eco-evolutionary model** with four coupled scales:

1. **Individual organisms** near the player or involved in a meaningful event: physiology, movement, perception, feeding, mating, parental care, injury and death.
2. **Local populations** in nearby habitat patches: life-stage counts, resource use, births, deaths, dispersal and local interactions.
3. **Regional metapopulations** in unloaded patches: compact abundance, reproductive potential, trait distributions, resource conditions and connectivity.
4. **Planetary background**: sparse environmental drivers and long-term aggregate changes, not a planet-wide per-frame simulation.

The world generates opportunities and constraints, not guaranteed life. A seed creates reproducible initial conditions; geology, chemistry, energy gradients, habitat connectivity, reproduction and chance determine whether a population establishes, persists, adapts, migrates or goes extinct.

**Key recommendation:** population dynamics and ecological resource accounting should be authoritative at patch/population level. Promote selected organisms into full actors only when needed. Treat speciation as a rare, long-term outcome of population divergence and reproductive isolation, not a random species-name generator.

## 2. What the scientific literature supports

### 2.1 Digital evolution is an experimental system, not proof of biological equivalence

The 2021 review *Digital Evolution for Ecology Research* describes computational populations used to investigate competition, facilitation, parasitism, predation and macroecological patterns. Systems such as Avida, Tierra, EcoSim, Symbulation and Chromaria offer controlled experiments into eco-evolutionary mechanisms. Their results depend on the designed fitness landscape and ecological rules; they do not demonstrate that a game simulation has recreated biological life.

**Seedrift use:** prototype whether resource limitation and interactions can produce stable coexistence or competitive exclusion; test whether parasites, mutualists and predators create non-obvious responses; explore sensitivity to mutation, dispersal, generation time and environmental change. Do not present emergent digital traits as predictions of real alien biology.

Source: *Digital Evolution for Ecology Research: A Review* (2021), Frontiers in Ecology and Evolution 9, 750779. DOI: https://doi.org/10.3389/fevo.2021.750779

### 2.2 Individual behavior scales into population distribution

Movement is not simply random wandering. Habitat selection, movement constraints, energetic gains, risk and nested decisions jointly determine where populations occur.

Florko et al. (2025) compare resource-selection functions (RSF), step-selection functions (SSF), hidden Markov models (HMM) and related methods. These approaches answer different questions and require different temporal/spatial resolutions; a model can still mislead when its assumptions are not validated.

Source: *An introduction to statistical models used to characterize species-habitat associations with animal movement data*, Movement Ecology 13:27. DOI: https://doi.org/10.1186/s40462-025-00549-2

A 2025 study introduced a steady-state distribution framework combining habitat selection and movement in sparse Markov transition matrices. It predicted landscape-scale space use efficiently and in some cases outperformed more assumption-heavy agent-based simulations. This is a useful warning: not every regional distribution needs thousands of continuously simulated agents.

Source: *Choices to Landscapes: Mechanisms of Animal Movement Scale to Landscape Patterns of Space Use*, Ecology Letters (first published 22 Dec 2025). DOI: https://doi.org/10.1111/ele.70279

Fortin & Bouderbala (2026) used energetic gains, travel costs, missed opportunities and predation risk to recover hierarchical foraging states from simulated movement. This supports multi-scale decision models, but success on simulated data is not direct validation of Kharon fauna.

Source: *Mechanisms of animal distribution: bridging advances in movement analysis with hierarchical and optimal foraging theories*, Landscape Ecology 41:130. DOI: https://doi.org/10.1007/s10980-026-02378-z

### 2.3 Population size and connectivity affect evolutionary outcomes

A 2025 review describes how population size and demographic history influence drift, founder events, genetic diversity, adaptive potential, divergence and extinction risk. Small populations may diverge through drift and founder effects, but can also lose variation and go extinct. Large populations may retain more variation, while gene flow can counter divergence.

Source: Yamaguchi et al. (2025), *Speciation Through the Lens of Population Dynamics: A Theoretical Primer on How Small and Large Populations Diverge*, Population Ecology. DOI: https://doi.org/10.1002/1438-390X.70008

Implication: Seedrift must not equate isolation with guaranteed speciation. A small isolated population may instead become inbred, lose adaptive variation, fail to reproduce, or disappear.

### 2.4 Energy limitation creates very different time scales

Hoehler and Jørgensen (2013) review deep subsurface microbial communities operating under energy fluxes far below laboratory cultures. Some deep biosphere settings have biomass turnover times of hundreds to thousands of years.

Source: *Microbial life under extreme energy limitation*, Nature Reviews Microbiology 11, 83–94. DOI: https://doi.org/10.1038/nrmicro2939

Implication: not all Kharon life should reproduce or evolve on the same accelerated clock. Microbial mats, slow-growing cave organisms, grazers and short-lived signal pollinators need distinct life histories and response rates.

## 3. The causal chain for natural population generation

A population should arise only when a complete chain of requirements is satisfied:

```text
Geology / fluids / atmosphere / thermal gradients
                    |
                    v
        Habitat and chemical resources
                    |
                    v
    Energy acquisition + nutrients + solvent
                    |
                    v
        Viable organism physiology
                    |
                    v
     Survival through life-stage constraints
                    |
                    v
       Reproductive opportunity and mate/
          propagule compatibility
                    |
                    v
       Viable offspring / germination / growth
                    |
                    v
       Recruitment into local population
                    |
                    v
     Dispersal, competition, predation, disease
                    |
                    v
     Persistence / decline / adaptation / extinction
```

A seed may deterministically generate candidate habitats and starting propagules. It must not force a mature animal into every biome just because the biome exists.

Separate five concepts:
- **Generation:** reproducible initial world state.
- **Colonization:** a propagule or organism reaches a suitable patch.
- **Establishment:** survival and reproduction exceed losses over a meaningful interval.
- **Adaptation:** heritable trait frequencies change through selection, drift, mutation and gene flow.
- **Speciation:** divergence becomes sufficient for independently evolving lineages, potentially including reproductive isolation.

These are different events and need different rules.

## 4. Population state model

### 4.1 Patch-local state

For each stable habitat patch, maintain a compact record:

| State | Meaning |
|---|---|
| patch_id | Stable spherical-world spatial identity |
| habitat_suitability | Derived from environmental and species tolerances |
| resource_pools | Available food/feedstock by resource class |
| abundance_by_stage | Propagules, juveniles, adults, senescent |
| births / deaths | Interval counts and causes |
| immigration / emigration | Transfers between connected patches |
| trait_summary | Mean, variance and categorical trait frequencies |
| genetic_summary | Compact heritable locus representation only where justified |
| disease_pressure | Prevalence or risk class where modeled |
| disturbance_state | Damage, recovery, refuge and propagule bank |
| last_simulated_time | Prevents double simulation after reload |
| model_version | Migration and deterministic replay contract |

Avoid storing a complete genome and AI history for every organism in every patch. Persist exceptional individuals separately.

### 4.2 Individual state

A full organism actor should be created only for nearby or otherwise relevant entities. Its state may include stable organism and lineage IDs, patch and local position, life stage, age, developmental progress, energy/reserve, health, reproductive state, current goal, short-lived memory, heritable traits or genome reference, and persistent story/scan flags where relevant.

Visual animation, particles, path interpolation, transient perception caches and most short-lived AI decisions should not be persisted.

### 4.3 Population ledger invariant

For every interval:

[
N_{t+Delta t} = N_t + B + I - D - E
]

Where N is abundance, B recruited births, I immigration, D deaths and E emigration. This is a bookkeeping identity, not a universal ecological growth law.

**Critical invariant:** promoting a population into visible actors or demoting actors into aggregate state must not create or destroy individuals in the ledger. Actor representation is a view of the population, not a second population.

## 5. Reproduction and life cycles

### 5.1 Reproduction is conditional

For each lineage define reproductive mode (sexual, asexual, budding, spores, propagules, fragmentation or another justified mechanism); mature stage and reproductive window; energy/material costs; compatibility or propagule viability; offspring distribution; development duration; juvenile survival and recruitment; parental care; dispersal; inheritance and variation; environmental constraints and failure conditions.

A timer may open a reproductive window, but resources, condition, compatibility, habitat and survival must still matter.

### 5.2 Simplified recruitment model

A game-level expected recruitment term:

[
B = A_m cdot r cdot f(E,H,C) cdot s_j
]

Where A_m is mature reproductive adults, r potential offspring per adult per interval, f a bounded modifier for energy/habitat/compatibility (0–1), and s_j juvenile survival/recruitment probability (0–1).

For asexual lineages, compatibility may be omitted. For sexual lineages, it may depend on encounter probability, mate availability and reproductive barriers. This is a tunable game abstraction, not a universal biological law.

Use a stochastic count distribution for small populations rather than rounding fractional expected births every update. For large aggregate populations, a deterministic expected-value approximation may suffice. Document the transition point and test for discontinuities.

### 5.3 Stage structure matters

A population of 100 juveniles is not equivalent to 100 breeding adults. Use stages such as propagule/egg/spore, juvenile, subadult, reproductive adult and senescent adult. A Leslie/Lefkovitch-style matrix can model stage survival and fecundity for suitable species. It is a population approximation, not a replacement for nearby individual behavior.

## 6. Heredity, mutation and adaptation

### 6.1 Separate genotype, phenotype and condition

- **Genotype:** heritable information passed to offspring.
- **Phenotype:** expressed morphology, physiology or behavior resulting from genotype and development.
- **Condition:** temporary state such as hunger, injury, hydration, stress or acclimation.

An injured grazer does not inherit its injury as a mutation. A creature that becomes temporarily pale under stress has not necessarily evolved a new pigment genotype.

### 6.2 Begin with quantitative traits, not a giant genome

A first model can use a small set of heritable trait axes with explicit mechanisms and trade-offs:
- thermal tolerance;
- salinity/ion tolerance;
- solvent retention;
- locomotion efficiency;
- sensory range/sensitivity;
- diet breadth;
- body size/growth allocation;
- reproductive allocation;
- defensive investment;
- signal wavelength/intensity/duty cycle for luminous lineages.

Each trait needs an inheritance rule, variation source, expression range, environmental interaction, energetic/developmental cost, correlated effects where relevant, and validation method. Do not claim a one-to-one mapping between arbitrary game stats and real genes.

### 6.3 Mutation, recombination and selection

Offspring inherit parental trait values or allele states. Mutation occurs with documented per-locus/per-generation probability and bounded effect distributions. Recombination exists only for lineages whose reproductive biology supports it. Harmful, neutral and beneficial outcomes are possible. Do not preselect mutations to match the biome or guarantee adaptation.

A simplified expected contribution can be represented as:

[
W_i = P(	ext{survive}) cdot E(	ext{recruited offspring}mid	ext{survival})
]

Environmental suitability should affect survival and reproduction through mechanisms such as water loss, locomotor cost, food acquisition, thermal stress, signal detection or pathogen resistance. Avoid a magic fitness score that directly teleports a species toward an ideal biome.

### 6.4 Speciation guardrail

A new lineage should require sustained population separation or ecological divergence, reduced gene flow, heritable divergence across multiple traits/loci, reproductive incompatibility or another explicit lineage criterion, and enough generations/population history to make the transition plausible under the fictional life history.

A cosmetic variant is not speciation. Isolation can also cause inbreeding, loss of variation or extinction.

## 7. Food webs, resources and ecological stability

Every trophic pathway needs an energy/material source: primary energy conversion, consumption of living biomass, detritus/waste, decomposer processing, recycled nutrients and chemical substrates.

Kharon's biosphere cannot default to solar photosynthesis. Existing canon identifies a sunless rogue planet, internal heat, bioluminescent biosphere, Relay and Chorus. Document 40 addresses energy feasibility. Do not create energy by adding organisms or treating emitted light as free energy.

Predation requires spatial overlap, detection, capture capability and prey vulnerability. Mutualism requires conditional benefits to both partners. Parasitism requires a transmission route and host impact. Competition requires a limiting shared resource or contested factor.

Avoid a hard-coded maximum population as the main ecological control. Use resource-limited recruitment, density-dependent mortality/competition, predator-prey feedback where supported, dispersal and refuge. Logistic growth is a baseline, not a complete model of age structure, spatial patchiness, delayed recruitment, trophic cycles or evolution.

## 8. Spatial ecology on Kharon

Use the existing canonical planetary spatial identity and wraparound API. Each habitat patch is a graph node; dispersal edges encode distance/travel cost, habitat continuity, barriers/corridors, supported fluid/air currents or signal transport, organism-specific dispersal capability and destination suitability.

A lineage may consist of local populations connected by dispersal. Local extinction does not always mean planetary extinction if other patches can recolonize. Conversely, a lineage may exist elsewhere but be absent from the player's region.

Movement should emerge from resources, refuge, reproductive opportunity, risk and organism capability. For unloaded regions, a transition matrix or patch-level flow can approximate movement. Promote a nearby organism to a full actor at a deterministic valid location. Avoid instant migration that ignores travel time unless explicitly treated as a coarse interval flow.

Do not create a second globe projection or duplicate seam math.

## 9. Accelerated time without breaking causality

### 9.1 Do not multiply every timer blindly

A fast-forward command should advance a simulation clock, not merely multiply every system's frame delta. Different processes have different timescales:
- loaded locomotion/collision: real-time only;
- nearby perception/decisions: seconds or sub-seconds;
- physiology: seconds to hours in simulation time;
- local population transitions: days to seasons;
- slow microbial/deep subsurface processes: potentially years to centuries;
- genetic change: generations;
- lineage divergence/speciation: many generations and population history.

These are relative categories, not fixed Kharon values. Each species dossier must define generation time and rates.

### 9.2 Event-driven interval advancement

For an unloaded patch, calculate elapsed simulation time since its last update. Process scheduled events or bounded aggregate transitions. Use deterministic event ordering, stable random keys and a maximum catch-up budget.

For long intervals, use analytical/aggregate approximations only where assumptions are valid. If a patch changes regime (resource collapse, disturbance, extinction threshold), split the interval at that transition rather than applying one average rate across incompatible states.

### 9.3 Stable random streams

Random outcomes must not depend on node load order or frame timing. Derive event randomness from planet seed, model version, stable patch ID, lineage ID, event type and simulation interval/sequence. Avoid one global RNG stream. Loading a patch must not change random evolution in distant regions.

### 9.4 Fast-forward constraints

- Suspend or safely pause real-time physics actors while advancing global time.
- Resolve authoritative population changes first.
- Reconcile visible actors after advancement.
- Stage huge jumps; never iterate millions of daily events synchronously.
- Record whether a patch used analytical, event-batch or individual-step simulation.
- Preserve deterministic replay for identical seed/version/state/time.
- Make consequences observable: population changes, tracks, remains, altered feeding sites, juveniles, migration traces or local absence.

## 10. Storage and compute budget principles

Regenerate static species definitions, base habitat maps and deterministic candidate sites from seed/version/patch ID. Persist patch population deltas, resource deviations, important lineage/trait changes, unique named organisms, player-caused disturbance, simulation clock and model version.

Do not persist every frame transform, path node, particle, temporary perception result or unchanged procedural prop.

Let P be ecological patches, S lineages/species tracked per patch, A nearby full actors, and E active patch graph edges. Aggregate update work should scale approximately with P×S + E per coarse interval; high-fidelity actor work scales with A, not total theoretical planetary population. This is a complexity estimate, not a measured Seedrift benchmark. Profile actual Godot data structures, serialization and cadence before selecting patch size.

## 11. Candidate simulation algorithm

For each coarse interval:
1. Determine environmental state and resource production/decay per active patch.
2. Apply consumption and detrital/nutrient transfers.
3. Evaluate survival/stress by life stage and habitat tolerance.
4. Resolve mortality causes and recruitment eligibility.
5. Evaluate reproduction, compatibility, propagule production and juvenile survival.
6. Resolve dispersal across valid patch edges.
7. Update trait distributions through inheritance, mutation, selection, drift and gene flow.
8. Evaluate lineage divergence only on long intervals and against explicit criteria.
9. Check population ledger and resource bounds.
10. Persist state changes and timestamps/version.
11. Reconcile nearby actors, visuals, audio and discoveries.

Use deterministic phase ordering. If processes feed back on one another, document ordering and sensitivity.

## 12. Validation experiments before implementation

Build a small offline/reference simulator before connecting it to Godot actors.

- **No resources:** a population without accessible energy/nutrients must not grow indefinitely.
- **Viable habitat:** suitable resources and reproduction should establish a population within its designed life-history range without exceeding resource production.
- **Failed colonization:** propagules in unsuitable patches fail or remain dormant according to tolerance.
- **Competition:** outcomes respond to supply, efficiency, niche overlap and disturbance, not arbitrary species ID.
- **Predator/prey:** predator recruitment depends on prey availability/capture constraints; prey does not explode if other limits remain.
- **Patch connectivity:** isolated and connected networks differ in local extinction, recolonization and gene flow according to explicit edges.
- **Evolution:** with mutation disabled and identical initial state, heritable traits do not mutate; with mutation/selection enabled, changes occur only through documented processes. Replicates quantify stochastic variance.
- **Fast-forward equivalence:** compare many small steps with one coarse interval where equivalence is claimed; quantify error where it is not.
- **Load/unload invariance:** compare loaded actors with aggregate patch state; no duplication or changed distant evolution.
- **Kharon energy closure:** no organism or luminous signal creates net usable energy without an accounted source.

## 13. Integration with actual Seedrift architecture

The research library identifies:
- planet_sampler.gd as the deterministic environmental signal source;
- planetary_world.gd as owner of shared wraparound and coordinate conversion;
- planetary_clipmap.gd as active local terrain;
- existing grazer, Lumen Moth and Rift Stalker scripts as limited gameplay actors, not a complete food web;
- ecosystem.gd and weather_controller.gd as scripts previously found not integrated into the inspected main scene/autoload configuration;
- 12_WORLD_SIMULATION.md as already proposing individual/proxy/aggregate/dormant tiers and stable IDs.

This document extends those proposals. It does not claim population simulation, reproduction, inheritance, mutation, speciation or fast-forward ecology is implemented.

**Integration guardrails:** do not activate dormant systems as part of this research commit; do not alter creature scripts or save formats; do not add full genome simulation before a trait model is justified; do not use actor count as authoritative population count; do not alter Kharon's sunless canon, four-minute pulse, Relay or Chorus; preserve the stability-first master plan and clipmap performance diagnosis.

## 14. Open research and canon decisions

1. Primary energy pathways for each Kharon biome.
2. Which lineages share ancestry and which are convergent.
3. Reproductive modes for each lineage.
4. Plausible generation-time bands.
5. Hereditary information mechanism for each lineage.
6. Heritable traits versus plastic/reversible traits.
7. Dispersal units and patch connectivity.
8. Reproductive barriers that could produce lineage divergence.
9. Whether Chorus/Relay communication is inherited, learned, symbiotic, environmental or mixed.
10. How the four-minute pulse affects behavior/reproduction without implying implausible bulk planetary heating.

These require species/canon review. The model must not silently answer them.

## 15. Evidence boundary

Digital evolution papers validate computational experiments for selected ecological mechanisms, not literal biological life. Movement ecology supports scale-aware habitat/movement models, not a universal AI algorithm. Population genetics supports drift, gene flow, demographic effects and divergence, not automatic speciation. Deep biosphere literature demonstrates extreme energy limitation and slow turnover in some Earth environments, not exact Kharon generation times.

All Seedrift numerical rates, trait distributions and thresholds remain uncalibrated until species dossiers and energy budgets are complete.

## 16. References

1. *Digital Evolution for Ecology Research: A Review* (2021). Frontiers in Ecology and Evolution 9:750779. https://doi.org/10.3389/fevo.2021.750779
2. Florko, K.R.N. et al. (2025). *An introduction to statistical models used to characterize species-habitat associations with animal movement data*. Movement Ecology 13:27. https://doi.org/10.1186/s40462-025-00549-2
3. *Choices to Landscapes: Mechanisms of Animal Movement Scale to Landscape Patterns of Space Use* (first published 2025-12-22). Ecology Letters. https://doi.org/10.1111/ele.70279
4. Fortin, D. & Bouderbala, I. (2026). *Mechanisms of animal distribution: bridging advances in movement analysis with hierarchical and optimal foraging theories*. Landscape Ecology 41:130. https://doi.org/10.1007/s10980-026-02378-z
5. Yamaguchi, R. et al. (2025). *Speciation Through the Lens of Population Dynamics: A Theoretical Primer on How Small and Large Populations Diverge*. Population Ecology. https://doi.org/10.1002/1438-390X.70008
6. Hoehler, T.M. & Jørgensen, B.B. (2013). *Microbial life under extreme energy limitation*. Nature Reviews Microbiology 11:83–94. https://doi.org/10.1038/nrmicro2939
7. DeAngelis, D.L. & Mooij, W.M. (2005). *Individual-based modeling of ecological and evolutionary processes*. Annual Review of Ecology, Evolution, and Systematics 36:147–168. https://doi.org/10.1146/annurev.ecolsys.36.102003.152644
8. *Conceptual and methodological advances in habitat-selection modeling: guidelines for ecology and evolution* (2021). Ecology and Evolution. https://doi.org/10.1002/eap.2470
9. *Ecological diffusion models are still useful in ecology* (2026). Landscape Ecology 41:140. https://doi.org/10.1007/s10980-026-02353-8
10. *Data-driven agent-based modeling for animal space use prediction* (2026). Ecological Modelling 516:111536. https://doi.org/10.1016/j.ecolmodel.2026.111536
