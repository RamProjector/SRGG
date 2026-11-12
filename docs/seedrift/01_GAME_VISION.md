# Game Vision and Design Pillars

**Status:** PROPOSED refinement of the existing direction.

## Vision
Seedrift is a science-fiction planetary exploration game about discovering, understanding, and interacting with a coherent living world. Geology shapes terrain; climate shapes habitats; organisms respond to physiology and surroundings; ecological relationships create consequences; exploration turns observation into knowledge and capability.

The repository already describes a first/third-person exploration slice with scanning, sampling, crafting/splicing, mapping, progression, and a spherical cyclic planet. This vision extends that direction; it does not assert every proposed system is implemented.

## Pillars
### 1. A coherent planet
- Planet-scale fields explain broad terrain and climate.
- Local features inherit constraints from larger regions.
- Biome transitions are spatially coherent.
- The spherical coordinate model remains authoritative.
- Terrain, map, ecology, and placement consume shared deterministic data.

### 2. Life has understandable causes
- Organisms have energy sources, environmental limits, life-history constraints, and ecological relationships.
- Behavior emerges from needs, perception, internal state, and available actions.
- Organisms are not interchangeable decoration.
- Fictional biology is allowed, but assumptions and consequences must be internally consistent.

### 3. Discovery rewards observation
- Scanning reveals meaningful information, not only a progress bar.
- Repeated observations can reveal behavior, habitat, activity, and ecological relationships.
- Samples have purpose, cost, and consequence.
- Players can form and test hypotheses.

### 4. Intervention has consequences
- Harvesting, disturbing, relocating, or protecting organisms can produce understandable local effects.
- Consequences are legible and recoverable where appropriate.
- Restoration addresses a limiting factor, not a generic biome-health meter.

### 5. Rich world, bounded simulation
- Conceptual richness does not require every organism to be a live physics actor.
- Active simulation is prioritized by relevance.
- Distant regions retain compact, deterministic, persistent summaries.
- Fidelity transitions must not duplicate or lose entities.

### 6. Readable and stable play
- Goals, hazards, and interactions are understandable.
- Presentation does not obscure traversal or scan targets.
- Performance budgets are measured.
- Expansion must not destabilize movement, scanning, saving, or map continuity.

## Experience loop
Notice → approach → observe → investigate → interpret → act → revisit. Not every discovery requires every step.

## Non-goals unless separately approved
- Full simulation of every cell, fluid, organism, or weather event.
- Unbounded active fauna.
- Random lore presented as approved canon.
- Content expansion solely to increase catalog size.
- Replacing current architecture without measured need.

## Acceptance questions
What player experience improves? Which world rule supports it? What evidence can the player observe? Which system owns state? What fidelity is necessary? How will regression be tested?
