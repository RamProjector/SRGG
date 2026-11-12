# Climate, Biomes, Habitats, and Microhabitats

**Status:** RESEARCH + PROPOSED framework.

## 1. Terms
- Climate: long-term statistical pattern of environmental conditions.
- Weather: short-term atmospheric state/events.
- Biome: broad ecological region characterized by climate and recurring ecological structure.
- Habitat: specific place/resources used by an organism or population.
- Microhabitat: fine-scale local condition such as shaded crevice, warm rock, root mat, or pool.
- Ecotone: transition zone between ecological communities or environmental regions.
- Niche: ecological role and conditions/resources under which an organism persists; not merely map location.

## 2. Climate fields
The shared planet sampler is the intended authoritative deterministic source for terrain and biome signals. Future climate design should use coherent sphere-space fields, not independent random values per tile. Candidate fields for Kharon: internal heat flux, temperature, moisture/water availability, elevation, slope, wind exposure, substrate chemistry, ocean/brine influence, atmospheric pressure, pulse-phase signal intensity, disturbance exposure, and cave/geothermal influence. Do not introduce a solar-insolation field: Kharon has no sun. Confirm actual implementation in source before claiming any field exists.

## 3. Biome classification
A biome should derive from multiple environmental suitability scores, such as temperature, moisture, elevation, substrate, hydrology, and disturbance. Use continuous scores for visual blending where appropriate, but do not confuse blended colors with biological viability. Organisms may have hard lethal thresholds.

Each biome needs a climate envelope, substrate/hydrology profile, dominant primary energy base, habitat structures, functional guilds, seasonal/disturbance regime, resources, hazards, and transition conditions.

## 4. Twelve starter identities — unresolved environmental dossiers
| Identity | Questions requiring answers |
|---|---|
| Aurora Tundra | What limits liquid water and growth? What is the seasonal light regime? |
| Crystal Canopy | Are crystals geological, biological, or engineered? What supports canopy structure? |
| Fungal Wetland | What maintains saturation? Who are dominant producers and decomposers? |
| Tidewater Expanse | What drives tides/currents? Is the water marine, brackish, or alien chemistry? |
| Saltwind Dunes | Where do salts originate? How do wind and osmotic stress shape life? |
| Hollowroot Caverns | What is the energy base without sunlight? How do air and water circulate? |
| Bloomfields | What drives productivity and seasonal bloom events? |
| Relay Scar | What is natural versus artificial? How do structures alter habitat? |
| Twilight Ridge | What causes low light: latitude, topography, atmosphere, or another mechanism? |
| Ember Mire | What causes heat and prevents the wetland from drying or burning? |
| Deepsea Shelf | What are depth, pressure, light, oxidant, and nutrient constraints? |
| Crystal Grotto | What formed the crystals/cave and what energy source supports its food web? |

Names are existing content; answers are CANON-CANDIDATE until approved.

## 5. Habitat hierarchy
planet → climate region → biome region → habitat patch → microhabitat → organism-use site.

Each patch should have stable spatial ID, environmental measurements, substrate, resources, refuge/exposure, connectivity, seasonal state, disturbance state, species/guild suitability, and carrying-capacity inputs.

## 6. Habitat suitability
Avoid a binary “species belongs to biome” flag. Define tolerance and resource needs across multiple variables. Use hard viability gates for lethal conditions, then preference scores among viable sites. A weighted average must not allow abundant food to compensate for lethal temperature.

## 7. Microhabitat and niche partitioning
For each important species identify feeding site, refuge, reproductive site, juvenile habitat, seasonal shelter, movement corridor, substrate, and moisture/temperature envelope. Species may partition space, time, height, depth, or resource type.

## 8. Ecotones
Record transition width, environmental gradient, overlapping species, species turnover, resource change, movement permeability, and pulse-linked, long-cycle, or stable status. Ecotones are not merely color interpolation.

## 9. Completion test
Kharon has no solar seasons. Any recurring environmental cycle must be tied to the four-minute pulse, internal heat/geology, hydrology, or another explicitly approved mechanism. A biome is not complete until climate, water, substrate, producer/decomposer base, at least one resource pathway, species viability, neighboring transitions, deterministic generation, and gameplay representation are documented.

## References
- [Habitat-selection modeling guidelines](https://pmc.ncbi.nlm.nih.gov/articles/PMC9285351/), Ecological Applications (2022).
- [Habitat selection across terrestrial mammals](https://onlinelibrary.wiley.com/doi/full/10.1111/geb.70212) (2026).
- [Seedrift Planet Generation Research](../SEEDRIFT_PLANET_GENERATION_RESEARCH_2026-11-05.md).
