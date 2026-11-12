# World Canon and Current Project State

**Status:** Repository facts are observations; future world details remain proposals.  
**Last source-tree inspection:** 2026-11-12.

## Kharon canon constraints

The narrative world bible establishes Kharon as a sunless rogue planet with an active interior, a bioluminescent biosphere, a four-minute pulse, and a seamless closed sphere. There is no sun or solar sunrise. Glow is communication; samples are fragments of the Chorus's memory; the Relay predates the Accord. These facts constrain planetary science, climate, species activity, and gameplay. The four-minute pulse must not be treated as a solar day or automatically as a large thermal cycle. See [Kharon planetary science](03_PLANETARY_SCIENCE.md).

## Existing direction
The operational master plan describes a seamless cyclic spherical planet, exploration, scanning, biological sampling, crafting/splicing, and planetary mapping. Narrative materials exist under docs/narrative and data/narrative; those are the current story references.

## Current source-tree evidence
The inspected repository contains:
- Planet/terrain: scripts/world/planet_sampler.gd, planetary_world.gd, cube_sphere_terrain.gd, planet_terrain_streamer.gd, planetary_clipmap.gd.
- Environment/habitat: environment_prop_field.gd, biome_asset_registry.gd, habitat_zones.gd, hazard_field.gd, weather_controller.gd.
- Organism/ecology: grazer.gd, lumen_moth.gd, predator.gd, ecosystem.gd, habitat.gd.
- Discovery: expedition_controller.gd, scannable.gd, interactable.gd, research_ledger.gd, inventory.gd.
- State/progression: game_state.gd, save_manager.gd, splice_manager.gd.
- Narrative/audio: narrative_director.gd, dialogue_manager.gd, lore_codex.gd, and audio scripts.

This is a source-tree inventory only. It does not prove every script is connected to the active scene, complete, bug-free, or covered by passing tests.

## Documentation conflict requiring reconciliation
The current master plan contains historical audit notes and older descriptions of the playable slice. IMPLEMENTATION_STATUS.md describes a broader loop including an ecosystem service, grazer, moth, predator, hazards, day/night, resource regrowth, beacon progression, and relay end state. These documents do not fully agree. Resolve conflicts by inspecting active scene wiring, source, tests, and current Godot 4.3 runtime—not by choosing whichever document sounds newer.

Until verified, disputed claims are IMPLEMENTED-UNVERIFIED or UNKNOWN.

## Canon governance
- Narrative canon remains in the narrative world bible, lore architecture, dialogue, and beats.
- Scientific principles belong in research documents and must be cited.
- New species, chemical pathways, evolutionary events, planetary constants, and history are CANON-CANDIDATE until approved.
- A design proposal must not silently change established story motives, names, or progression.
- Record conflicts and identify the authority; do not erase history without review.

## Important content caution
An image, mesh, asset catalog entry, or script file does not prove a finished species. Track art, rig, animation, physiology, AI, spawn integration, scan/sample flow, save behavior, ecosystem interactions, and tests separately.
