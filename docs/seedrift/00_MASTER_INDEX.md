# Seedrift Master Index

**Document state:** PROPOSED  
**Last reviewed:** 2026-11-12

## Three connected documentation products
1. **Design encyclopedia:** what the planet, biomes, organisms, ecology, and player experience are.
2. **Simulation and engineering specification:** how persistent world state and runtime systems should work in Godot.
3. **Scientific research library:** why design choices are plausible, what evidence supports them, and where uncertainty remains.

## Entry points
- [Game vision and pillars](01_GAME_VISION.md)
- [World canon and current project state](02_WORLD_CANON_AND_CURRENT_STATE.md)
- [Planetary science and habitability](03_PLANETARY_SCIENCE.md)
- [Climate, biomes, habitats, and microhabitats](04_CLIMATE_BIOMES_AND_HABITATS.md)
- [Biological foundations and evolution](05_BIOLOGICAL_FOUNDATIONS.md)
- [Organism anatomy, physiology, and life history](06_ORGANISM_SYSTEMS.md)
- [Species catalog and dossier standard](07_SPECIES_CATALOG_AND_DOSSIER.md)
- [Behavior and cognition](08_BEHAVIOR_AND_COGNITION.md)
- [Ecology and ecosystem dynamics](09_ECOLOGY_AND_ECOSYSTEMS.md)
- [Biogeochemistry](10_BIOGEOCHEMISTRY.md)
- [Gameplay and player ecological impact](11_GAMEPLAY_AND_PLAYER_ECOLOGY.md)
- [World simulation](12_WORLD_SIMULATION.md)
- [Godot 4.3 engineering architecture](13_GODOT_ARCHITECTURE.md)
- [Research and canon standard](RESEARCH_AND_CANON_STANDARD.md)
- [System dependencies](SYSTEM_DEPENDENCIES.md)
- [Validation matrix](VALIDATION_MATRIX.md)
- [Documentation definition of done](DOCUMENTATION_DEFINITION_OF_DONE.md)
- [Research library](14_RESEARCH_LIBRARY.md)

## Existing starter biome identities
1. Aurora Tundra
2. Crystal Canopy
3. Fungal Wetland
4. Tidewater Expanse
5. Saltwind Dunes
6. Hollowroot Caverns
7. Bloomfields
8. Relay Scar
9. Twilight Ridge
10. Ember Mire
11. Deepsea Shelf
12. Crystal Grotto

These names are existing project content, not proof that each biome has a complete simulated ecosystem.

## Coverage map
| Domain | Required design questions | Document |
|---|---|---|
| Planet | Physical constants, geology, atmosphere, energy | 03 |
| Climate and biomes | Why habitats occur where they do | 04 |
| Biology | Chemistry, cells, taxonomy, inheritance, evolution | 05 |
| Anatomy | Organ systems, physiology, development, energy | 06 |
| Species | Dossiers, variants, content and implementation status | 07 |
| Behavior | Needs, perception, cognition, movement, sociality | 08 |
| Ecology | Food webs, population, disturbance, recovery | 09 |
| Material cycles | Carbon, nitrogen, water, sulfur, phosphorus, iron | 10 |
| Player | Observe, scan, sample, intervene, restore | 11 |
| Runtime | Individual/proxy/aggregate/persistent state | 12–13 |
| Evidence | Research, canon, validation, traceability | Policy and validation docs |

## Change control
Existing narrative canon belongs to the narrative world bible, lore architecture, dialogue, and beats. Scientific corrections may update research interpretation, but must not silently rewrite fictional canon. Implementation status changes only after source inspection and validation.
