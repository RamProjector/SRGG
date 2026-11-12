# Behavior, Perception, and Cognition

**Status:** RESEARCH + PROPOSED behavioral model.

## 1. Purpose
Explain how organisms convert internal needs and environmental information into behavior. AI state names alone are insufficient: each state needs entry conditions, sensory requirements, actions, exit conditions, and failure handling.

## 2. Behavior categories
Separate reflexes, innate sequences, motivated behavior, learning, social learning, pulse-phase, long-cycle, or developmental behavior, stress responses, and disrupted behavior. Do not attribute human-like reasoning without defining sensory access, memory, and processing.

## 3. Internal state
Candidate variables: energy reserve, hydration/solvent balance, thermal condition, injury, reproductive state, stress/fear, hunger, fatigue, social affiliation, current goal, memory references, and seasonal phase. Simulate only variables that change decisions or observable outcomes.

## 4. Perception pipeline
Stimulus → sensory filtering → detection → identification/confidence → threat/resource assessment → goal selection → action.

For each modality define stimulus, range, field of view/direction, resolution, environmental attenuation, false positives/negatives, processing cost, and memory behavior. Candidate modalities include vision, chemical sensing, vibration, sound, thermal gradients, electric/magnetic fields, pressure, and contact; these are options, not universal traits.

## 5. Decision model
A utility/priority model can select actions, but preserve hard constraints. Example priority: emergency survival, immediate threat, critical physiology, offspring care/reproduction, feeding, social/territorial behavior, exploration/idle. A high-priority goal can fail if energy, sensory information, anatomy, or route access is missing.

## 6. State-machine contract
Each state documents purpose, preconditions, sensory inputs, target selection, action, update frequency, timeout, interruption, exit conditions, cooldown, failure behavior, animation/audio feedback, and persistence. Candidate states: rest, forage, travel, investigate, alert, flee, defend, court, reproduce, care, migrate, shelter, recover.

## 7. Movement ecology
Pathfinding answers how to reach a location; movement ecology explains why to choose it, when to move, and which route is worth the cost. Goals may depend on resources, thermal refuge, predation risk, breeding sites, social partners, the four-minute pulse, long-term planetary cycles, memory, terrain, and energy cost.

## 8. Social behavior
Define social unit, recognition, membership, cooperation/conflict, spacing, alarm signals, collective movement, juvenile care, social memory, and contact/disease implications. Not all creatures should be herd animals.

## 9. Learning and memory
Specify learning type (habituation, sensitization, associative, spatial, route, social, problem-solving), stored data, duration, update conditions, and persistence across unload/save. Do not label a fixed timer/state cycle as learning.

## 10. Validation
Test missing food, competition, predator presence, player approach, occlusion, ambiguous stimuli, unreachable goals, biome boundaries, pulse-phase changes, and unload/reload. Behavior must not exceed the species' sensory or physiological capabilities.

## References
- [Habitat-selection modeling guidelines](https://pmc.ncbi.nlm.nih.gov/articles/PMC9285351/).
- [Habitat selection across terrestrial mammals](https://onlinelibrary.wiley.com/doi/full/10.1111/geb.70212) (2026).
