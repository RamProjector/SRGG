# Species Catalog and Dossier Standard

**Status:** PROPOSED data/content standard.

## 1. Catalog rules
Give each taxon a stable ID independent of display name. Names may change; IDs should not be casually recycled. Record aliases separately. The catalog is an index, not a substitute for full dossiers.

## 2. Minimum index fields
Stable ID; display name; aliases; taxonomic placement and confidence; organism category; known/proposed biomes and microhabitats; content status; dossier link; visual asset references; runtime script/resource references; discovery/sample IDs; evidence and approval state.

## 3. Full dossier template
### Identity
ID, display name, aliases, taxonomy, lineage, classification confidence, canon status.

### Summary
One-sentence identity, ecological function, discovery hook, distinguishing behavior.

### Distribution and habitat
Planet region, biome, microhabitat, elevation/depth, pulse-phase and long-term-cycle distribution, suitability, refuge/breeding sites, movement corridors.

### Anatomy and physiology
Body plan, size/mass, support, appendages, surfaces, sensory structures, specialized organs, organ systems, energy source, diet/feedstock, metabolic strategy, exchange/transport, temperature/water balance, tolerances, stress response, energy allocation.

### Life history
Reproduction, developmental stages, growth, maturity, parental investment, lifespan, mortality, dispersal.

### Behavior
Activity, foraging, threat detection, defense, sociality, communication, learning/memory, territory/home range.

### Ecology
Resources consumed, predators, competitors, symbionts, parasites/pathogens, ecosystem engineering, waste/by-products, population regulation, interactions.

### Adaptations
For each: pressure → mechanism → benefit → cost → constraint → evidence status.

### Player interaction
Scan evidence, sample, tool requirements, risks, research unlock, harvesting impact, protection/restoration opportunity.

### Implementation
Data resource, runtime scene/script, AI state model, collision/scan layer, spawn rules, simulation tier, persistence key, tests, performance budget.

### Validation and open questions
Scientific, ecological, gameplay, technical review; unresolved questions; change history.

## 4. Completion levels
| Level | Meaning | Evidence |
|---|---|---|
| L0 | Concept | Clearly marked idea |
| L1 | Ecological role | Habitat and resource pathway |
| L2 | Biological dossier | Anatomy, physiology, life history, behavior |
| L3 | Content-ready | Asset and implementation checklist |
| L4 | Implemented | Runtime entity and interactions verified in source |
| L5 | Validated | Relevant behavior and persistence tests |
| L6 | Ecosystem-integrated | Population/community effects and recovery tests |

Track each dimension separately. A species may have implemented scanning but only conceptual population ecology.

## 5. Asset caution
An image, mesh, catalog entry, or script does not prove a finished species. Track art, model, rig, animation, physiology data, AI, spawn integration, scan/sample flow, save behavior, ecosystem interactions, and tests separately.

## References
- [Habitat-selection modeling guidelines](https://pmc.ncbi.nlm.nih.gov/articles/PMC9285351/).
- [Food-chain functioning and stability](https://pmc.ncbi.nlm.nih.gov/articles/PMC6379062/).
