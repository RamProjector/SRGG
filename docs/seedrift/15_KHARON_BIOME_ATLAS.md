# Kharon Biome Atlas

**Status:** Existing biome identities and registry metadata are recorded as repository evidence. Physical ecology below remains incomplete and is not approved canon.  
**Source files:** scripts/world/biome_asset_registry.gd, scripts/systems/habitat.gd, docs/narrative/world_bible.md, scripts/world/planet_sampler.gd.

## 1. Canon and interpretation constraints
Kharon is a sunless rogue planet. Its light is biological/geological, the biosphere communicates through bioluminescence, and its four-minute pulse is not a solar day. Biome explanations must therefore account for internal heat, dark primary production, chemical energy, water/ice distribution, and the pulse. Do not assign solar seasons or photosynthesis without a specific non-stellar light source and explicit mechanism.

## 2. Evidence categories
- **Canon identity:** biome name and Kharon's broad world rules.
- **Registry metadata:** current display tagline, fauna/flora labels, resource, hazard, landmark, habitat surface/reverb/density/hazard.
- **Runtime content:** actual code/assets currently used.
- **Ecological dossier:** scientific explanation, life support, species interactions, and cycles still to be designed.
Registry metadata is not proof of a complete ecosystem or an implemented species.

## 3. Registry-derived atlas

### Bloomfields
- Registry fauna labels: Bloomfields grazer; Lumen moth.
- Flora labels: veil reeds; seedgrass.
- Resource: Organic Unit.
- Hazard: seasonal pollen haze.
- Landmark: Survey meadow.
- Habitat profile: grass surface, outdoor reverb, creature density 0.55, baseline hazard 0.0.
- Runtime evidence: Bloomfields grazer and Lumen moth scripts exist; dynamic ecosystem spawning can instantiate them.
- Dossier questions: What geothermal/chemical process supports the primary producers? What is pollen biologically, and why does it become hazardous? Is the meadow a chemosynthetic mat, a fungal-producer consortium, or another dark ecosystem?

### Fungal Wetland
- Registry fauna labels: Sporeback grazer; Lumen moth.
- Flora labels: giant fungi; glow reeds.
- Resource: Spore Cluster.
- Hazard: irritant spore clouds.
- Landmark: Mycelial basin.
- Habitat profile: water surface, indoor reverb, creature density 0.7, baseline hazard 0.1.
- Runtime evidence: fungal props/resources are represented in the environment system; no verified Sporeback grazer species script was found in the inspected runtime roster.
- Dossier questions: What keeps the wetland saturated without stellar evaporation cycles? Are fungi decomposers, mutualists, producers, or several guilds? What makes spores irritant and how does exposure work?

### Relay Scar
- Registry fauna labels: Signal scavenger; Relay mite.
- Flora labels: iron lichen; wire vine.
- Resource: Signal Shard.
- Hazard: unstable relay pulse.
- Landmark: Broken relay.
- Habitat profile: metal surface, metal reverb, creature density 0.25, baseline hazard 0.35.
- Runtime evidence: Rift Stalker is tagged by the ecosystem spawn code as a Relay Scar-edge predator; this does not implement the registry's Signal scavenger or Relay mite.
- Dossier questions: What is natural versus engineered? How does the ancient Relay alter mineral chemistry, habitat, and communication? Are signal shards geological, biological, or Relay-derived?

### Twilight Ridge
- Registry fauna labels: Ridge grazer; Thermal moth.
- Flora labels: wind roots; ridge crystal.
- Resource: Signal Shard.
- Hazard: crosswind shear.
- Landmark: Ridge overlook.
- Habitat profile: stone surface, outdoor reverb, creature density 0.4, baseline hazard 0.15.
- Dossier questions: “Twilight” cannot mean solar twilight on a sunless world. Is it a dim pulse phase, shadowed topography, low-emission region, or narrative name? What atmospheric flow creates shear?

### Crystal Canopy
- Registry fauna labels: Canopy grazer; Lumen moth.
- Flora labels: lumen crystal; root arches.
- Resource: Lumen Dust.
- Hazard: resonant crystal burst.
- Landmark: Canopy heart.
- Habitat profile: stone surface, indoor reverb, creature density 0.5, baseline hazard 0.1.
- Dossier questions: Are crystals mineral structures, living biominerals, or Relay-associated materials? What forms the canopy architecture in the absence of sunlight-driven forests?

### Ember Mire
- Registry fauna labels: Ember grazer; Cinder moth.
- Flora labels: thermal fungus; ash reeds.
- Resource: Spore Cluster.
- Hazard: hot vent pockets.
- Landmark: Ember vent.
- Habitat profile: water surface, outdoor reverb, creature density 0.45, baseline hazard 0.4.
- Dossier questions: What geothermal source heats the mire? How is water retained? What chemistry produces ash-like substrate? How do organisms avoid thermal damage?

### Saltwind Dunes
- Registry fauna labels: Dune crawler; Saltwing moth.
- Flora labels: salt crystal; drought reed.
- Resource: Signal Shard.
- Hazard: low-visibility saltwind.
- Landmark: Buried relay.
- Habitat profile: stone surface, outdoor reverb, creature density 0.2, baseline hazard 0.2.
- Dossier questions: Where do salts originate and accumulate? What atmospheric pressure and wind regime permit abrasive transport? How do organisms manage osmotic stress?

### Aurora Tundra
- Registry fauna labels: Frost grazer; Aurora moth.
- Flora labels: frost reed; charged crystal.
- Resource: Lumen Dust.
- Hazard: cryogenic gust.
- Landmark: Aurora spire.
- Habitat profile: stone surface, outdoor reverb, creature density 0.25, baseline hazard 0.2.
- Dossier questions: What produces the aurora-like emission without a star? A magnetosphere, charged particles, core/Relay discharge, or biological display is only a hypothesis until specified. What is the thermal boundary between exposed surface and geothermal refuges?

### Tidewater Expanse
- Registry fauna labels: Tide grazer; Glow skimmer.
- Flora labels: tidal reeds; luminous algae.
- Resource: Lumen Dust.
- Hazard: rising tide.
- Landmark: Tide pool.
- Habitat profile: water surface, outdoor reverb, creature density 0.6, baseline hazard 0.25.
- Dossier questions: What drives tides on a rogue planet: a moon/companion, crustal flexure, pressure cycles, or an engineered mechanism? What is the water chemistry and source of periodic movement?

### Deepsea Shelf
- Registry fauna labels: Shelf crawler; Pressure ray.
- Flora labels: deep kelp; blue crystal.
- Resource: Signal Shard.
- Hazard: pressure surge.
- Landmark: Shelf trench.
- Habitat profile: water surface, cave reverb, creature density 0.35, baseline hazard 0.45.
- Dossier questions: What is the depth and pressure profile? Is there a liquid ocean under ice? What redox gradients feed primary production? “Kelp” should be treated as a visual/function label until its evolutionary and energy basis is defined.

### Hollowroot Caverns
- Registry fauna labels: Root grazer; Cave moth.
- Flora labels: hollow roots; spore caps.
- Resource: Spore Cluster.
- Hazard: cave-in resonance.
- Landmark: Root cathedral.
- Habitat profile: metal surface, cave reverb, creature density 0.3, baseline hazard 0.5.
- Dossier questions: What forms the roots and how do they cross cave spaces? Is the network biological, mineral, or symbiotic? What ventilation, water, and chemical energy maintain the cave food web?

### Crystal Grotto
- Registry fauna labels: Crystal crawler; Prism moth.
- Flora labels: prism crystal; cave fungus.
- Resource: Lumen Dust.
- Hazard: refracted flash.
- Landmark: Prism chamber.
- Habitat profile: metal surface, cave reverb, creature density 0.4, baseline hazard 0.3.
- Dossier questions: What geological process forms the crystal chamber? Does crystal fluorescence/luminescence originate biologically or geologically? What energy base supports cave fungi and consumers?

## 4. Cross-biome rules
- The world bible requires continuous transitions between the twelve biome palettes.
- The planet sampler currently derives biome scores from temperature, moisture, elevation, ocean depth, and cave signal. Those fields are implementation inputs, not a complete Kharon climate/energy model.
- Habitat profiles currently provide surface type, reverb, creature palette, ambient call density/interval, and baseline hazard. These are gameplay/audio parameters, not ecological carrying capacities.
- BiomeAssetRegistry contains visual categories, profiles, and ecology labels. It does not prove the listed species or flora have dedicated biological simulation.

## 5. Required biome dossier completion
For each biome, add a separate approved record of:
1. physical origin and geology;
2. heat/water/chemical energy budget;
3. atmosphere and hydrology;
4. substrate and nutrient limitation;
5. producer/decomposer guilds;
6. food web and interaction network;
7. species life stages and microhabitats;
8. pulse-phase response;
9. hazards and physiological effects;
10. seasonal or long-term disturbance (if any);
11. player observation, sampling, and restoration;
12. runtime and performance representation;
13. scientific/canon validation.

No biome should be marked complete until all thirteen sections are answered or explicitly deferred.
