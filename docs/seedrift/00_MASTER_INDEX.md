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
- [Kharon planetary science and habitability](03_PLANETARY_SCIENCE.md)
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
- [Kharon biome atlas](15_KHARON_BIOME_ATLAS.md)
- [Current organism catalog](16_CURRENT_ORGANISM_CATALOG.md)
- [Current species dossiers](17_CURRENT_SPECIES_DOSSIERS.md)
- [Flora, fungi, and microbial foundations](18_FLORA_FUNGI_MICROBES.md)
- [Biome candidate dossiers](19_BIOME_CANDIDATE_DOSSIERS.md)
- [Fauna roster and candidate body systems](20_FAUNA_ROSTER_AND_BODY_SYSTEMS.md)
- [Ecological interaction matrix](21_ECOLOGICAL_INTERACTION_MATRIX.md)
- [Taxonomy and kingdom-level lineage framework](22_TAXONOMY_AND_LINEAGE_FRAMEWORK.md)
- [Research and canon standard](RESEARCH_AND_CANON_STANDARD.md)
- [System dependencies](SYSTEM_DEPENDENCIES.md)
- [Validation matrix](VALIDATION_MATRIX.md)
- [Documentation definition of done](DOCUMENTATION_DEFINITION_OF_DONE.md)
- [Linux and low-spec high-quality rendering strategy](28_LINUX_AND_LOW_SPEC_HIGH_QUALITY_RENDERING.md)
- [AAA visual quality on accessible hardware](29_AAA_VISUAL_QUALITY_ON_ACCESSIBLE_HARDWARE.md)
- [Custom engine vs. Godot architecture decision](30_CUSTOM_ENGINE_VS_GODOT_DECISION.md)
- [Celestial lighting and orbital illumination](31_CELESTIAL_LIGHTING_AND_ORBITAL_ILLUMINATION.md)
- [Light transport, materials, and indirect illumination](32_LIGHT_TRANSPORT_MATERIALS_AND_INDIRECT_ILLUMINATION.md)
- [Participating media, particles, and biological light](33_PARTICIPATING_MEDIA_PARTICLES_AND_BIOLOGICAL_LIGHT.md)
- [Atmospheric, underwater, and volumetric rendering](34_ATMOSPHERIC_UNDERWATER_AND_VOLUMETRIC_RENDERING.md)
- [Peer-reviewed lighting research review](35_PEER_REVIEWED_LIGHTING_RESEARCH_REVIEW.md)
- [Runtime feasibility and simulation budgets](23_RUNTIME_FEASIBILITY_AND_SIMULATION_BUDGETS.md)
- [Cell, molecule, and atom abstraction](24_CELL_MOLECULE_AND_ATOM_ABSTRACTION.md)
- [World-scale data model and spatial hierarchy](25_WORLD_SCALE_DATA_MODEL_AND_SPATIAL_HIERARCHY.md)
- [Hardware targets and scalability test plan](26_HARDWARE_TARGETS_AND_SCALABILITY_TEST_PLAN.md)
- [Performance risk register and architecture decisions](27_PERFORMANCE_RISK_REGISTER_AND_ARCHITECTURE_DECISIONS.md)
- [Research library](14_RESEARCH_LIBRARY.md)

## Existing starter biome identities
Aurora Tundra; Crystal Canopy; Fungal Wetland; Tidewater Expanse; Saltwind Dunes; Hollowroot Caverns; Bloomfields; Relay Scar; Twilight Ridge; Ember Mire; Deepsea Shelf; Crystal Grotto.

These are existing identities, not proof that each has a complete simulated ecosystem.

## Coverage map
| Domain | Required questions | Document |
|---|---|---|
| Planet | Physical constants, internal heat, geology, atmosphere, water | 03 |
| Climate/biomes | Why habitats occur where they do; microbial and chemical resource foundations | 04, 15, 45 |
| Biology | Chemistry, cells, taxonomy, inheritance, evolution, development and morphogenesis | 05, 22, 24, 43, 46, 47 |
| Anatomy | Organ systems, physiology, life history, developmental constraints, biomechanics and sensory ecology | 06, 20, 46–47 |
| Species | Dossiers, variants, content and implementation status | 07, 16, 17 |
| Behavior | Needs, perception, cognition, movement, sociality and species-specific sensory worlds | 08, 47 |
| Ecology | Food webs, population, disturbance, recovery, eco-evolution, species interactions and natural populations | 09, 18, 43–45, 47 |
| Material cycles | Carbon, nitrogen, water, sulfur, phosphorus, iron, microbial primary production, and patch-level energy/material ledgers | 10, 18, 45, 49 |
| Player | Observe, scan, sample, intervene, restore | 11 |
| Runtime | Multiscale causal simulation, individual/proxy/aggregate/persistent state, clipmap lifecycle, creature controller limits, engine diagnostics, chemotrophic patch model, and sensor/reconstruction budgets | 12–13, 23–27, 30, 38–39, 43–50 |
| Lighting | Celestial illumination, material response, indirect light, particle/media scattering, atmospheric and underwater rendering, peer-reviewed research | 31–35 |
| Patent landscape | Procedural terrain, population rules, multiscale LOD, GPU particle-grid simulation, ecosystem graphs and lighting prior art | 36 |
| Modder engineering | Community renderer optimization, paging, asynchronous builds, region ownership, event-driven simulation and practical prototypes | 37 |
| Evidence | Research, canon, validation, traceability, instrument physics, and cross-sensor provenance | 14, 23–30, 36, 38–50, policy and validation docs |

## Change control
Narrative canon belongs to the narrative world bible, lore architecture, dialogue, and beats. Scientific corrections may update research interpretation but must not silently rewrite canon. Implementation status changes only after source inspection and validation.


- [Runtime codebase mapping and modder-technique fit](38_RUNTIME_CODEBASE_MAPPING_AND_MODDER_TECHNIQUE_FIT.md)
- [Godot 4.3 dummy-renderer mesh-lifetime diagnostic](39_GODOT_43_DUMMY_RENDERER_MESH_LIFETIME_DIAGNOSTIC.md)
- [Kharon energy, heat, and biosphere feasibility research](40_KHARON_ENERGY_HEAT_AND_BIOSPHERE_FEASIBILITY.md)
- [Embodied first-person camera and bodycam research](41_EMBODIED_FIRST_PERSON_AND_BODYCAM_RESEARCH.md)
- [Open-world modder case studies and patent leads](42_OPEN_WORLD_MODDER_CASE_STUDIES_AND_PATENT_LEADS.md)
- [Eco-evolutionary simulation and natural populations](43_ECO_EVOLUTIONARY_SIMULATION_AND_NATURAL_POPULATIONS.md)
- [Eco-evolution open-source implementations and patent landscape](44_ECO_EVOLUTION_OPEN_SOURCE_AND_PATENT_LANDSCAPE.md)
- [Kharon microbial foundations and biome resource networks](45_KHARON_MICROBIAL_FOUNDATIONS_AND_BIOME_RESOURCE_NETWORKS.md)
- [Organism development, physiology, and morphogenesis](46_ORGANISM_DEVELOPMENT_PHYSIOLOGY_AND_MORPHOGENESIS.md)
- [Fauna functional morphology and sensory ecology audit](47_FAUNA_FUNCTIONAL_MORPHOLOGY_AND_BIOLOGY_AUDIT.md)
- [Multiscale reality simulation architecture](48_MULTISCALE_REALITY_SIMULATION_ARCHITECTURE.md)\n- [Chemotrophic habitat reference model: thermodynamics, resource limits, and ledgers](49_CHEMOTROPHIC_HABITAT_REFERENCE_MODEL.md)

- [Planetary observation, geology, and multisensor reconstruction](50_PLANETARY_OBSERVATION_GEOLOGY_AND_MULTISENSOR_RECONSTRUCTION.md)
