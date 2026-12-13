# Seedrift plant-resource, pollination, reproduction and regional-to-active ecology audit — 2026-12-03

## Scope and evidence

This is a bounded source audit of the PR #97 branch, focused on:

- `scripts/world/resource_node.gd`
- `scripts/creatures/lumen_moth.gd`
- `scripts/creatures/grazer.gd`
- `scripts/systems/ecosystem.gd`
- `scripts/systems/region_simulation.gd`

It follows the trophic-transfer audit by tracing the plant/resource side of the same food web: finite forage, nectar, pollen carryover, seed-bank production, germination, regional growth, active reproduction and persistence.

This is not a claim that the whole repository was exhaustively audited. No runtime code was changed, and no test, benchmark or hardware validation was run for this document.

## What already exists

### Finite authored resource nodes

`SeedriftResourceNode` has two distinct finite stores:

- Discrete harvest charges, consumed by both player sampling and active grazer `graze()` calls.
- Continuous nectar reserve, consumed by active moths through `collect_nectar()`.

Charges are bounded and depletion disables visibility/collision, unregisters the node from regional flora counts, and starts a regrowth timer. Regrowth restores charges, nectar and regional registration. Nectar is separately regenerated while the node is active and is clamped to its configured capacity. Persistence stores sparse deltas relative to deterministic scene defaults.

The bounded resource spatial-index refresh also synchronizes a moved node's regional flora registration. This is a useful separation between resource identity, local interaction and regional accounting.

### Active moth feeding and pollen carryover

A Lumen Moth searches the ecosystem's nearby-resource spatial query, selects a resource with available nectar, moves toward it and consumes a bounded nectar amount. Its energy gain is scaled by the collected nectar, and its physiology uses energy, health, age, climate suitability and inherited traits.

After feeding, the moth calls `_pollinate_from_resource`. It remembers the previous resource's `flora_species_id`; when the current resource has the same species ID and the cooldown has expired, it adds a climate/resilience-adjusted amount to that species' regional seed bank. It then updates its carried pollen species to the current resource's species. Pollen carryover and cooldown persist.

This is a compact, deterministic gameplay abstraction for same-species pollen transfer, not a full flower-level pollination model.

### Regional flora and seed banks

The regional simulation tracks flora counts, seed-bank reserves and fractional growth remainders per species. Seed production scales with regional count and environmental suitability. A species with no standing regional count can germinate when its seed reserve and suitability pass thresholds. Regional growth is bounded by carrying capacity and nutrient reserve; nutrient costs are withdrawn before whole-number births are accepted. Drought/poor suitability can accumulate fractional mortality and return a small detritus amount.

The flora loop is deterministic and bounded by the configured maximum species keys. Seed-bank addition has a hard capacity and records overflow.

### Active and aggregate reproduction

Active grazers, predators and moths use nearby spatial-index queries to find eligible same-species partners. Parents must satisfy species-specific maturity, health/energy and cooldown requirements. Offspring placement is deterministic and collision-aware; genome inheritance is seeded by parent identity and birth serial. Parent cooldowns and birth serial are applied only after a valid placement is found.

Regional fauna reproduction is a separate aggregate model. It uses food-availability ratios, climate/gene-pool fitness and fractional growth/mortality remainders to update regional counts without instantiating a scene node for every organism. Dormant tracked identities are selectively reconciled when aggregate predation removes individuals.

These are two fidelity levels of reproduction, not yet one explicit shared birth transaction with a formally documented rule for when an aggregate individual becomes an active, individually tracked organism.

## Important gaps and coupling risks

### 1. Resource charges are not a biomass measure

A resource node's charge is a gameplay interaction count. `graze(amount)` decrements charges, but the node does not expose edible dry matter, species-specific tissue, regrowth mass, digestibility or elemental composition. A charge therefore cannot be treated as kilograms of plant biomass or as a conserved trophic transfer.

The regional flora population is also an organism/count representation, not an independently measured standing plant-biomass stock. Regional grazing currently consumes flora counts in deterministic species-key order and records a fixed detritus return per unit. This is a bounded population-pressure abstraction, not a plant tissue mass balance.

**Required distinction:** keep harvest charges, individual plant abundance, standing edible biomass, stored plant reserves and elemental stocks as separate typed quantities. If a charge remains a gameplay abstraction, label it as such and never silently convert it to physical biomass.

### 2. Active resource nectar and regional nectar are parallel stores

Authored resource nodes maintain local nectar reserves, while `region_simulation.gd` maintains an independent regional nectar reserve produced from regional flora counts and consumed by aggregate moth demand. The code paths do not establish a common stock identity or a reconciliation transaction between these stores.

This can be valid as a multi-fidelity model only if the distinction is explicit: local nectar is the active high-fidelity interaction pool, while regional nectar is a separate aggregate pool representing uninstantiated flora/fauna. When an active moth is represented in the regional moth count, its feeding must not also be charged to both pools for the same simulated time interval.

**Required gate:** define ownership of each moth and flower across active, dormant-individual and anonymous-cohort states. On promotion/demotion, transfer state or reconcile the aggregate reserve so that one organism does not consume twice and one flower does not produce nectar twice.

### 3. Pollination is species-memory based, not recipient-flower based

The moth stores only one previous `flora_species_id`. A same-species visit after the cooldown deposits a fixed regional seed-bank amount. The system does not currently identify a donor plant, recipient plant, compatible genotype, flower receptive state, pollen viability, pollen load, pollen limitation, fertilization success or seed parentage. The seed-bank addition is not linked to a specific plant's reproductive output or a pollen transfer event with a unique ID.

This is a useful low-cost pollination signal, but it should not be described as a full pollination/fertilization simulation.

**Recommended progression:**
1. Keep the current species-level model as the cheapest regional approximation.
2. Add a bounded pollen-load record with donor species and optional donor genotype/lineage summary.
3. Give active flowering plants stable IDs, receptive windows and a small number of flower/inflorescence slots.
4. On compatible visitation, atomically consume pollen load and update the recipient's fertilization/seed-set state.
5. Transfer matured seeds to the regional seed bank with species identity, viability and provenance.
6. Persist only non-default reproductive deltas; aggregate the rest by species and region.

### 4. Seed-bank units and germination accounting are underspecified

The seed bank is a floating-point amount. Regional germination subtracts one unit and increases flora population by one; active moth pollination adds fractional seed-bank amounts. The code does not define whether one unit means one viable seed, a normalized seed-equivalent, a probability mass or a cohort weight. Seed viability, age structure, dormancy class, predation, pathogen loss and dispersal distance are not represented in this path.

Seed production and germination are bounded, but the biological interpretation and transition probabilities are not yet calibrated.

**Required gate:** declare the seed-bank unit. Prefer viable-seed equivalents with a compact age/viability histogram (or a small number of age bins) over an untyped scalar. Germination must atomically remove viable seed equivalents and add a corresponding plant cohort count; mortality/decay and dispersal must be explicit fluxes.

### 5. Active birth and regional birth are not yet a single lifecycle ledger

Active reproduction creates an offspring node from two eligible parents and inherited genomes. Regional reproduction changes population counts using food and climate ratios. The regional model does not create a complete per-offspring genome for every aggregate birth; it uses gene-pool summaries. Promotion of an anonymous individual to an active actor must therefore sample a genome from the regional allele distribution deterministically, not copy a mean phenotype as if it were a real diploid genome.

Conversely, demotion of a tracked individual must update cohort counts and allele-frequency summaries exactly once. Death, predation, migration, reproduction, promotion and demotion should all use idempotent identity-aware transactions.

### 6. Flora registration and regional autonomous growth need a declared population meaning

Authored resource nodes register/unregister one flora individual when depleted/regrown or moved between regions. The regional flora updater also produces aggregate births and germinates seeds. These mechanisms can coexist if regional flora count means *total standing flora individuals*, including authored nodes plus anonymous cohort members. The current API does not make that partition explicit, so future code can accidentally overwrite or double-count one population source.

**Required gate:** track at least:
- authored/active flora identities,
- dormant individually tracked flora identities,
- anonymous regional flora count,
- total flora count (derived, never independently mutated).

Depletion should change whether the authored individual is alive/available, not erase its ecological identity. Regrowth should be modeled as recovery of that same individual when biologically appropriate, not a new population birth.

### 7. Reproduction costs are gameplay gates, not complete material budgets

Active moth reproduction requires high nectar energy, health and maturity, then applies cooldowns. Regional fauna births depend on food availability and climate suitability. These are meaningful constraints, but offspring creation does not yet withdraw explicit parental biomass, reproductive tissue, mineral nutrients, water or energy reserves from a shared conservation ledger. Plant seed production is also a count-equivalent rather than a carbon/nutrient investment.

Keep the current behavior as a gameplay-level model until a shared unit system is introduced. Do not bolt on arbitrary resource costs before the stock units and life-history strategy are defined.

## Proposed shared ecological transaction model

All cross-scale transitions should use one event contract, with fidelity-specific payloads:

- `transaction_id`: deterministic unique ID derived from world seed, region, simulation step, actor/resource IDs and event serial.
- `event_kind`: graze, nectar_feed, pollinate, fertilize, seed_produce, germinate, birth, death, predation, migrate, promote, demote, regrow.
- `participants`: stable source and destination identities, where they exist.
- `stocks_before` / `stocks_after`: typed stock changes, never generic unlabelled floats.
- `fluxes`: consumed, assimilated, respired, excreted, exported, decayed and overflow amounts with units.
- `cohort_delta`: species count and allele-frequency/trait-bin changes for aggregate transitions.
- `provenance`: causal event and source lineage for reproduction/pollination.
- `revision`: region state revision to prevent stale writes.

Transactions should validate all inputs and capacity before commit. Failed transactions leave all participants unchanged. Replaying the same transaction ID must not apply the change twice.

## Low-end implementation strategy

Do not create a detailed flower simulation for every plant. Use a hierarchy:

- **Tier A — regional cohort:** species counts, viable-seed equivalents, mean environmental suitability, pollen/nectar production and aggregate pollination success.
- **Tier B — local patch:** a small set of flowering/fruiting resource patches with bounded nectar, seed production and seasonal state.
- **Tier C — active individuals:** only nearby, scanned, player-modified or otherwise important plants and pollinators receive persistent individual state.
- **Promotion/demotion:** transfer stock and identity between tiers; never duplicate the same organism or resource across tiers.

Use integer/fixed-point or quantized stock units for conservation-critical counts and seed equivalents. Keep floats for continuous physiology where bounded numerical tolerance is appropriate. Batch cohort updates by region and species, use deterministic ordering and cap per-step species/patch work. Persist only sparse deviations from deterministic baselines.

## Acceptance tests required before calling this ecology closed

1. Harvesting and grazing the same resource cannot consume more charges or edible stock than exists.
2. Depleted resource nodes are excluded from nectar search and regional active-flora counts; regrowth restores exactly one registration.
3. Moving a resource across a region boundary transfers its registration once, including save/load and repeated restore.
4. Active moth nectar consumption and aggregate moth demand cannot debit the same nectar stock twice.
5. Regional and active nectar production cannot create duplicate stock during actor promotion/demotion.
6. Pollination requires compatible donor/recipient species and a viable pollen load; repeated event replay cannot create duplicate seed set.
7. Seed-bank production, decay, dispersal, predation and germination balance against declared viable-seed units.
8. Germination removes the same number of viable seed equivalents that it adds as plant cohort members, subject to explicit germination success.
9. Active births and aggregate births preserve population counts and allele-frequency mass across promotion/demotion.
10. A newly promoted cohort individual receives a deterministic sampled genome consistent with the cohort distribution, not a fabricated diploid from the mean.
11. Reproduction, death and migration update population and genetic ledgers exactly once.
12. Regional updates remain deterministic under different frame batching and respect the configured work budget.
13. Sparse persistence restores resource charges, nectar, pollen, seed-bank and cohort state without duplicate registration or event replay.
14. Metrics expose active identities, dormant identities, anonymous cohort counts, nectar stocks, viable seed equivalents, pollination success and conservation residuals separately.

## Decision

The existing plant/resource, moth and regional ecology code is a real foundation: finite resource charges, renewable local nectar, persisted moth pollen carryover, regional seed banks, nutrient-limited flora growth, active deterministic reproduction and aggregate fauna dynamics are present. The principal missing work is not another isolated behavior; it is a clearly typed, conserved, idempotent bridge between local active resources and regional aggregate stocks.

No runtime implementation is claimed by this audit. Treat the current system as a useful multi-fidelity gameplay ecology, not yet a physically closed plant–pollinator–herbivore model.
