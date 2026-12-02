# Seedrift Trophic Transfer, Biomass Conservation and Cross-Species Evolution Audit — 2026-12-03

**Project:** Seedrift / SRGG  
**Target:** Existing PR #97 research branch  
**Status:** Source audit and architecture research. No runtime implementation or benchmark is claimed.

## 1. Executive finding

Seedrift already contains meaningful ecological mechanics: grazer resource consumption, predator attacks, predator scavenging, carcass-to-detritus deposition, regional decomposer activity, dormant population aggregates, genome inheritance and climate-trait migration. However, these mechanics do not yet form a dimensionally consistent, closed trophic and evolutionary model.

The most important distinction is between:
- **gameplay energy:** a bounded scalar stored by an individual;
- **biomass:** physical/abstract organic matter in a defined unit;
- **elemental mass:** carbon, nitrogen, phosphorus and other conserved atoms;
- **health:** damage/survival state, not biomass;
- **detritus:** a regional aggregate whose present unit and composition are not explicit.

These quantities must not be treated as interchangeable. The current code provides useful gameplay feedback loops, but does not yet prove biomass or elemental conservation.

## 2. Direct source audit

### 2.1 Predator-prey transfer

In `scripts/creatures/predator.gd`, predator attacks call prey `take_predator_damage`. The predator then derives a fraction from the prey's health reduction and adds a proportional amount of `prey_energy_gain` to its own stored energy.

This is a simple combat-reward mechanic, not a biomass transfer:
- health lost is not measured tissue mass;
- the predator can receive energy from non-lethal damage;
- the amount is independent of prey body size, composition, edible fraction, assimilation efficiency and predator capacity except for the predator's energy cap;
- no explicit carcass harvest or prey biomass removal is represented by this function.

The grazer currently deposits a fixed detritus amount when killed by a predator or when dying through its physiology path. This is useful as a minimum ecological return path, but the amount is not derived from the grazer's body mass, age, reserves, or prior consumption history.

### 2.2 Scavenging and detritus

Predator scavenging calls regional `consume_detritus`, limits the requested amount to the predator's remaining energy capacity, and converts the consumed amount into gameplay energy using `scavenging_energy_per_unit`. The regional method atomically subtracts detritus and records a consumption ledger flux.

This is a sound bounded-transaction pattern, but the conversion factor currently has no declared physical units. It does not distinguish edible carcass tissue from plant litter, feces, microbial detritus, woody material or mineral-associated organic matter. Those substrates have very different accessibility and nutritional value.

### 2.3 Decomposition

The regional soil-decomposer routine removes a fraction of detritus based on microbial biomass, moisture, temperature suitability and elapsed step. It allocates the removed scalar into:
- 12% microbial growth;
- 55% nutrient reserve;
- 33% decomposer respiration ledger.

The coefficients sum to 100%, which is a useful bookkeeping shape. But the state variables are not yet a single dimensional mass ledger: microbial biomass is a bounded 0–1 index, nutrient reserve is a separate scalar, and respiration is accumulated as a flux. The model does not identify carbon content, nutrient stoichiometry, oxygen/electron-acceptor limits, dissolved products, or whether nutrient return is an element mass or a game fertility unit. Thus the fractions are not evidence of elemental conservation.

### 2.4 Genetics and selection

`scripts/systems/organism_genome.gd` currently defines four diploid loci: thermal affinity, moisture affinity, mobility and resilience. Offspring inherit one allele from each parent per locus, with bounded mutation, using deterministic seeds.

The ecosystem uses this shared genome model for grazers, predators and moths. Regional simulation records genome-derived trait summaries and diversity proxies; climate migration carries weighted trait means between regional populations.

This establishes a working inheritance foundation, but the current four loci do not model:
- species-specific trait architectures or different genetic constraints;
- explicit dominance, epistasis, linkage, recombination maps or sex-specific inheritance;
- resource acquisition, diet breadth, digestive physiology or trophic efficiency;
- predator detection, pursuit, attack, prey escape and defense coevolution as linked heritable traits;
- plant chemical/structural defense and grazer detoxification;
- moth sensory preference, pollination effectiveness and plant reproductive response;
- selection from realized survival and reproductive success in a persistent regional gene pool.

The present climate fitness and trait summary systems should be described as early quantitative-genetic scaffolding, not a complete evolutionary ecosystem.

## 3. Required conceptual separation

Use four coupled but distinct ledgers.

### A. Individual energy budget

For individual (i):

[
Delta E_i = E_{assimilated} - E_{maintenance} - E_{movement} - E_{thermoregulation} - E_{growth} - E_{reproduction} - E_{repair} - E_{excretion}
]

Energy is stored in a game-scale unit initially, but every transfer should state the conversion rule. It may be normalized for gameplay, provided the conversion is stable and not mislabeled as joules.

### B. Biomass budget

For each organism or aggregate:

[
Delta B = B_{growth} + B_{assimilation} - B_{mortality} - B_{consumption} - B_{excretion} - B_{export}
]

Biomass needs a consistent unit, preferably kg dry matter or a declared normalized dry-mass unit. Wet mass and dry mass must not be mixed. Organism body mass should be linked to life stage, size and condition.

### C. Elemental budget

For each element (X) (at minimum C, N and P):

[
Delta X_{pool} = X_{in} - X_{out} + X_{internal transfers}
]

Internal transformations conserve total element mass. Trophic ingestion transfers element from prey/resource to consumer; assimilation moves a fraction into consumer tissue; unassimilated material moves to feces/detritus; respiration exports carbon in gaseous form; excretion returns dissolved nutrients. External boundary fluxes must be separately identified.

### D. Population and genetic budget

Population count changes through births, deaths, immigration and emigration. Allele frequencies change through inheritance, mutation, migration, selection and drift. Do not infer genetic change from averaged phenotype alone. Regional aggregates need either allele-frequency summaries or a clearly labelled trait-distribution approximation.

## 4. Recommended trophic transaction

Represent each feeding event as an atomic, auditable transfer:

1. Resolve consumer, resource/prey, location, time step and event ID.
2. Check that the resource is alive/available, edible and not already consumed or reserved.
3. Compute accessible dry biomass from resource body size, tissue condition and edible fraction.
4. Compute requested ingestion bounded by consumer capacity and available resource biomass.
5. Remove the accepted biomass exactly once from the source.
6. Split ingested material into assimilated biomass/energy, feces, dissolved excretion and unassimilated detritus using explicit efficiencies.
7. Add assimilated material to consumer reserves and/or growth; do not award energy from health damage directly.
8. Record carbon/nitrogen/phosphorus transfers using the source and consumer composition.
9. Publish the transaction only after every destination accepts its share; otherwise rollback.
10. Persist event identity or monotonic transaction revision to prevent replay duplication after save/load.

Predation should distinguish attack damage from feeding. A failed attack may damage prey but should not grant edible biomass. A kill should create a carcass record with the remaining biomass after injury and any already-consumed tissue. Scavenging should consume that carcass through the same transfer transaction as other feeding.

## 5. Carcass and detrital substrate model

Do not collapse all dead matter into one nutritionally uniform scalar. Start with a low-cost substrate classification:
- fresh animal carcass;
- plant litter;
- fecal material;
- fungal/microbial residues;
- coarse woody matter;
- dissolved/particulate organic matter.

Each substrate can carry dry biomass, C:N:P ratios, moisture, accessibility, decomposition resistance and decay stage. If the full chemistry is too expensive, store a small vector of pools and use bounded regional updates.

A carcass should transition through states such as fresh → scavenged/fragmented → microbial decomposition → mineral nutrient return. The state machine must ensure the same biomass cannot be eaten by a predator and decomposed by microbes simultaneously. Decomposition rate should depend on temperature, moisture, oxygen/redox and substrate quality; coarse woody matter and carcass tissue must not share one universal rate.

## 6. Cross-species evolutionary architecture

Preserve the compact diploid genome approach, but evolve toward species-specific trait schemas and common ecological interfaces.

Suggested heritable trait modules:
- **Plants:** tissue toughness, chemical defense, regrowth, root allocation, water-use strategy, nutrient acquisition, flowering/fruiting timing, nectar/pollen traits.
- **Herbivores:** sensory detection, vigilance, escape acceleration, maneuverability, diet breadth, bite rate, detoxification, gut assimilation, dispersal.
- **Predators:** sensory range, detection threshold, pursuit efficiency, burst speed, endurance, attack success, prey-size preference, scavenging propensity.
- **Moths/pollinators:** spectral sensitivity, odor sensitivity, flight endurance, host preference, pollen transfer effectiveness, activity timing.
- **Fungi/microbes:** substrate specialization, enzyme investment, temperature/moisture tolerance, nutrient immobilization/mineralization, dispersal and stress resistance.

Use explicit trait-to-phenotype functions and costs. A stronger defense should carry a growth/reproduction or resource cost where biologically appropriate. Faster pursuit may increase energy expenditure. Greater sensory range may increase neural/metabolic cost. These trade-offs create evolution from ecological constraints rather than arbitrary trait buffs.

### Selection loop

At a bounded regional cadence:
1. Sample individual outcomes or update cohort summaries.
2. Estimate survival and reproductive contributions by genotype/trait class.
3. Apply migration and inheritance at the cohort level.
4. Apply mutation and drift with deterministic seeded sampling.
5. Update allele-frequency distributions and uncertainty.
6. Keep named/unique individuals exact; represent large anonymous populations as compact cohorts.
7. Validate that cohort counts, births, deaths and migration reconcile exactly.

Do not average all genes into one mean and then use that mean as if it were a real genotype. Means lose variance, linkage and rare adaptive alleles. A small fixed number of trait/genotype bins or allele-frequency vectors can retain useful diversity without storing every organism.

## 7. Low-end simulation strategy

Use a fidelity hierarchy:
- **Active individual:** near player, directly observed, interacted with, named, injured, carrying unique state or involved in an active event.
- **Local cohort:** nearby but not individually observed; aggregate feeding, reproduction, mortality and movement.
- **Regional population:** distant populations represented by species/cohort counts, trait distributions and resource constraints.
- **Planetary summary:** coarse biogeographic abundance and migration signals only.

The same transaction semantics should apply at each level. An aggregate feeding event moves a bounded amount between regional biomass pools; it must not create energy or nutrients from a count-only population update.

Bound work by species/cohort keys per region, events per step, transaction queue length and per-frame time. Keep all catch-up bounded and persist time debt. Use deterministic order and stable IDs so save/load and replay do not duplicate births, kills or transfers.

## 8. Source-level gap table

| Capability | Current source evidence | Assessment |
|---|---|---|
| Individual energy and health | Creature scripts | Implemented as gameplay state |
| Grazer resource consumption | `graze(1)` and energy reward | Implemented, resource mass contract unverified |
| Predator damage and prey energy reward | Health-damage fraction converted to energy | Implemented gameplay loop; not biomass transfer |
| Carcass-to-detritus | Fixed detritus amount on grazer death | Implemented, not body-mass-derived |
| Predator detritus scavenging | Bounded regional detritus consumption | Implemented, substrate composition/units undefined |
| Regional decomposition | Detritus removal and 12/55/33 split | Implemented simplified aggregate |
| Elemental C/N/P trophic conservation | No unified event transfer contract found in inspected paths | Not established |
| Diploid inheritance | Four loci, deterministic inheritance and mutation | Implemented foundation |
| Cross-species trait schemas | Shared four-locus genome | Not established |
| Evolutionary selection by realized fitness | Climate fitness and trait summaries; complete cohort selection not found in inspected paths | Partial/unverified |
| Active individual vs regional cohort conservation | Dormant identities and population aggregates exist | Partial; reconciliation requires tests |

This table describes the inspected creature, ecosystem, genome and regional simulation paths. It is not a repository-wide proof that no other implementation exists.

## 9. Implementation sequence and acceptance tests

### Stage 1 — declare units and contracts
- Define dry biomass unit, game-energy unit, body condition, edible fraction and C:N:P composition.
- Document existing resource node `graze` contracts and normalize resource outputs.
- Add schema versions and finite/range validation.

### Stage 2 — atomic feeding transaction
- Implement one shared transaction API for grazing, predation and scavenging.
- Ensure source subtraction equals accepted destination shares.
- Separate attack damage from ingestion and kill/carcass creation.
- Make repeated transaction IDs idempotent across save/load.

### Stage 3 — carcass/decomposition pools
- Add carcass and substrate classes with bounded capacity.
- Ensure scavenging and decomposition cannot consume the same matter twice.
- Track C/N/P pools and explicit respiration/excretion outputs.
- Preserve mass under failed transactions and interrupted saves.

### Stage 4 — cohort genetics and selection
- Introduce species-specific trait schemas while preserving old save compatibility.
- Keep allele frequencies/trait bins for regional cohorts.
- Derive selection from survival and reproductive contribution, not arbitrary fitness multipliers alone.
- Test migration, mutation, drift, reproduction and selection conservation.

### Stage 5 — fidelity tiers
- Connect active individuals to regional cohorts through atomic promotion/demotion.
- Ensure individual death, feeding and migration reconcile with aggregate counts and biomass.
- Add deterministic replay fixtures and low-end profiling.

Acceptance requires:
- no negative biomass or elemental pools;
- each feeding/death/decomposition transaction conserves declared mass except explicit boundary outputs;
- no duplicate consumption after replay or restore;
- no population count creation/loss during promotion, demotion or migration;
- deterministic results for a fixed seed and event sequence within declared numeric tolerance;
- bounded worst-case per-region work and memory;
- performance measured on the 4-core / 8 GB / integrated-GPU / 720p planning device before budgets are promoted to guarantees.

## 10. Decision

The current project has more ecological machinery than a simple spawn-and-chase loop, but its trophic flows are still gameplay abstractions rather than a closed mass/energy system. The next implementation should establish units and an atomic feeding/death/decomposition transaction before expanding species complexity. In parallel, preserve the existing compact genetics foundation and add cohort-level selection without pretending four shared climate loci constitute a complete multi-species evolutionary model.
