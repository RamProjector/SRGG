# Seedrift System Dependency and Ownership Map

**Status:** PROPOSED; verify ownership before code changes.

## 1. Causal model
stellar input + orbit + rotation + atmosphere + geology → climate/hydrology → habitat/substrate → primary production/microbial processes → resources/organism physiology → behavior/movement → population dynamics → community/ecosystem change → player observations/interventions.

This is not one-way. Organisms alter substrate, water, nutrients, atmosphere, and habitat structure, creating feedback.

## 2. Dependency table
| System | Depends on | Influences |
|---|---|---|
| Planet parameters | Approved canon | All planetary systems |
| Terrain/geology | Planet parameters, geological history | Elevation, substrate, resources, caves |
| Climate | Orbit, rotation, atmosphere, terrain, oceans | Temperature, moisture, seasons |
| Hydrology | Climate, terrain, geology | Water, wetness, salinity, habitat |
| Biome | Climate, hydrology, substrate, disturbance | Habitat profiles and visuals |
| Habitat | Biome, microclimate, resources, refuge | Species suitability and movement |
| Primary production | Energy, water, nutrients, chemistry | Biomass and food-web base |
| Microbial/fungal cycles | Substrate, organic matter, chemistry, water | Nutrients, decomposition, disease |
| Organism physiology | Anatomy, metabolism, environment | Needs, performance, life history |
| Behavior | Physiology, perception, memory | Movement and interactions |
| Population | Birth/death, habitat, dispersal, resources | Abundance and local persistence |
| Food web | Species roles and interactions | Population, biomass, behavior |
| Disturbance | Weather, hazards, player, events | Habitat and recovery |
| Player research | Sensors, samples, observations | Knowledge and progression |
| Persistence | Stable IDs and mutable state | Reloaded-world continuity |

## 3. Feedback loops
- Grazing: producer biomass → grazer resources → feeding pressure → producer biomass; include regrowth/refuges.
- Predator risk: predator presence → prey vigilance/space use → feeding/energy → condition/reproduction.
- Decomposition: dead biomass/waste → decomposers → nutrient availability → producer growth.
- Hydrology/vegetation: vegetation → shade/infiltration/evapotranspiration → moisture → habitat suitability.
- Disturbance/recovery: disturbance → mortality/habitat change → refuges/propagules → recolonization/succession.

Each loop needs mechanism, scale, delay, and update cadence.

## 4. Ownership rules
One authoritative owner per mutable state. Other systems request changes through explicit interfaces/events. Derived data is recomputed/cached, not independently mutated by multiple systems. Visual systems consume gameplay state. Stable IDs connect systems; display names do not. Cross-system events must be idempotent or guarded against duplicate delivery.

## 5. Contradiction checks
Does the habitat support the organism? Does its energy source exist? Is its food web connected? Can it reach juvenile/adult habitats? Does simulation fidelity preserve required state? Does the scanner reveal only measurable facts? Does persistence retain resulting changes?

## 6. Existing-code relationship
The operational master plan protects PlanetSampler, PlanetaryWorld, PlanetaryClipmap, HUD projection, scan layers, player recovery, and SaveManager normalization. This map does not authorize bypassing those contracts.
