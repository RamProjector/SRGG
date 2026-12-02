# Kharon Ecological Interaction Matrix

**Status:** CANON-CANDIDATE network hypotheses; no new interactions are implemented by this document.

## 1. Purpose
Connect species, functional guilds, habitats, and material cycles. A species roster is not a functioning ecology until interaction pathways are explicit and spatially/temporally possible.

## 2. Network rules
Every interaction record must state:
- actor A and actor B stable IDs;
- interaction type;
- life stage involved;
- biome/microhabitat overlap;
- pulse phase or timing;
- resource/material transferred;
- direct and indirect effects;
- interaction strength/confidence;
- whether the relationship is implemented, proposed, or unknown.

Do not infer interaction from two species appearing in the same biome roster.

## 3. Candidate interaction network

| Interaction | Candidate mechanism | Ecological consequence | Status |
|---|---|---|---|
| Chemotrophic mat → veil reed/seedgrass | Root-associated nutrient/energy symbiosis | Supports primary production in Bloomfields | PROPOSED |
| Veil reed/seedgrass → Bloomfields grazer | Grazing on biomass/films | Biomass transfer and plant structure regulation | PROPOSED; grazer feeding not implemented |
| Bloomfields grazer → Rift Stalker | Predator consumes grazer | Natural population regulation | PROPOSED; predator AI currently targets player |
| Lumen moth ↔ reed/fungal propagules | Pollination/spore transport | Reproduction and gene flow | PROPOSED; no transfer system implemented |
| Fungal decomposer → nutrient pool | Mineralization of detritus | Nutrient return and producer support | PROPOSED |
| Wetland spore cloud → grazer/moth | Dispersal and exposure | Reproduction and possible irritation | PROPOSED |
| Relay mineral biofilm → signal scavenger | Chemotrophic feeding/scavenging | Energy transfer in Relay Scar | PROPOSED |
| Relay pulse → fauna sensory behavior | Signal detection and response | Communication and movement | CANON-CANDIDATE |
| Ridge wind roots → ridge grazer | Biofilm/propagule food | Resource transfer in exposed habitats | PROPOSED |
| Thermal fungi → ember grazer/cinder moth | Warm-mat feeding or propagule use | Transfers geothermal productivity to fauna | PROPOSED |
| Salt crust microbial film → dune crawler | Detrital/microbial grazing | Low-productivity desert food web | PROPOSED |
| Frost mat → frost grazer | Sub-ice microbial production | Cold-region food web | PROPOSED |
| Tidal microbial mat → tide grazer | Benthic grazing | Water-margin productivity | PROPOSED |
| Deepsea chemosynthetic mat → shelf crawler/pressure ray | Vent-based primary production | Supports aphotic marine food web | PROPOSED |
| Hollowroot microbial/fungal network → root grazer | Feeding on root-associated biomass | Subsurface energy transfer | PROPOSED |
| Crystal biofilm/fungus → crystal crawler/prism moth | Grazing/propagule transfer | Cave community persistence | PROPOSED |

## 4. Cross-biome material flows
Candidate pathways:
- Water and dissolved nutrients move from geothermal uplands into wetlands and aquatic shelves.
- Detritus and propagules move along wind corridors from ridges/dunes to lowlands.
- Subsurface fractures connect cave moisture and microbial communities.
- Relay structures may transport signals across biomes, but must not be assumed to transport biomass or energy without evidence.
- Organism migration connects isolated habitat patches and can rescue local populations.

For every flow, define direction, transport mechanism, rate class, and persistence.

## 5. Keystone and foundation roles
Do not assign keystone status based only on rarity or visual prominence. Demonstrate disproportionate ecosystem effect through a causal network pathway. Foundation species should be identified by habitat-structuring effects; ecosystem engineers by physical/environmental modification; primary producers by energy conversion.

## 6. Population response
A change in one node may affect multiple trophic levels, but cascades are conditional. Include alternative prey, refuges, density dependence, behavioral effects, season/pulse timing, and time delays. Test whether the network recovers or shifts to another stable configuration.

## 7. Player intervention test cases
- Harvest a producer patch: does local consumer movement change?
- Remove or deter a predator: does prey behavior or abundance change?
- Damage a fungal network: do decomposition and nutrient availability shift?
- Block a water passage: do wetland and shelf habitats respond?
- Activate a Relay: does it alter signal communication only, or also local chemistry? Decide before implementation.
- Restore a depleted patch: does the actual limiting factor recover?

## References
- [Food-chain functioning and stability synthesis](https://pmc.ncbi.nlm.nih.gov/articles/PMC6379062/).
- [Habitat-selection modeling guidelines](https://pmc.ncbi.nlm.nih.gov/articles/PMC9285351/).
- [Hydrothermal vent microbiomes](https://www.nature.com/articles/s41579-019-0160-2).
- [Metapopulation dynamics](https://www.nature.com/articles/23876).
