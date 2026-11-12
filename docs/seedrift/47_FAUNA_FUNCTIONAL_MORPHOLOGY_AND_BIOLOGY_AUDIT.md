# 47. Kharon Fauna: Functional Morphology, Sensory Ecology, and Source-to-Design Audit

**Status:** Research synthesis + source-grounded design audit. Candidate anatomy remains canon-candidate; this document does not approve new canon or claim new runtime functionality.
**Inspection date:** 2026-11-12.
**Scope:** Cross-check the three current creature scripts and the twenty registry-only fauna concepts against peer-reviewed research on biomechanics, locomotion, flight, sensory ecology, feeding symbiosis, biological signaling, and life-history variation.

## 1. Executive findings

The current fauna roster is rich in silhouettes and habitat associations, but most entries still lack the causal links that make an organism function:

- a defined resource and acquisition mechanism;
- anatomy capable of acquiring that resource;
- a locomotor mode compatible with body size and habitat;
- sensory structures capable of detecting the cues used by its behavior;
- an exchange/transport system suited to its environment;
- a reproductive strategy and viable life stages;
- a material and energy budget;
- an explicit relationship to the other organisms and to Kharon's geochemistry.

**The biggest design correction:** do not write creature biology as a list of attractive adaptations. Build each species from a connected functional chain:

**Habitat constraints → available resources → body plan → physiological capacities → sensory world → behavior → survival/reproduction → population role.**

A creature should be rejected or revised when one of these links cannot be explained. A visually convincing model is not proof of biological function.

### Source-to-runtime reality

The inspected source tree contains three dedicated creature scripts:

| Organism | Actual script behavior | What is not implemented by that script |
|---|---|---|
| Bloomfields grazer | CharacterBody3D; wanders around a home point; changes between forage, alert and flee states in response to player distance | Food acquisition/consumption, digestion, metabolism, reproduction, growth, stage transitions, social behavior, natural predator response |
| Lumen moth | Node3D; follows a prescribed orbit around a center (normally the FieldBeacon); procedural wing-phase animation and emissive details | Physics-based flight, lift/drag, free navigation, feeding, mate search, pollination or propagule transfer |
| Rift Stalker | CharacterBody3D; patrol/investigate/hunt/attack/retreat state machine aimed at the player; estimates player speed and modulates detection distance | Natural prey selection/capture, grazer hunting, carcass handling, digestion, population regulation and reproduction |

The registry's remaining twenty fauna entries are **concepts**, not dedicated runtime species. The current ecosystem script's spawn defaults are not ecological calibration and do not establish persistent natural populations. See documents 16, 17, 20 and 43 for the previous source inventory and population model.

## 2. Research findings that should change the design

### 2.1 Locomotion must be scaled to body size, mode and habitat

Cloyed et al. (2021) tested locomotor scaling against a phylogenetically informed dataset of 884 species. Routine and maximum speed generally increased with body mass (reported exponents 0.20 and 0.17), while turning performance changed differently; larger organisms were generally less maneuverable. Acceleration was not a simple universal function of size, and locomotor mode and habitat complexity altered performance.

**Seedrift use:** do not assign speed solely from a creature's threat tier or body size. Store at least body-size band, locomotor mode, acceleration, sustained speed, burst duration, minimum turn radius, angular turning rate, traction/adhesion and habitat obstruction. Use these as related variables, not independent sliders. The published exponents are Earth cross-species observations, not constants to paste into alien physiology.

Source: Cloyed et al. (2021), *The allometry of locomotion*, Ecology 102(7):e03369. DOI: https://doi.org/10.1002/ecy.3369

### 2.2 Flight is a coupled morphology–power–control problem

The 2024 insect-flight review synthesizes developmental origins, physiology, biomechanics, neurobiology and sensory control. Darveau (2024) finds that body mass and wing proportions jointly influence wingbeat frequency and flight energy use; larger wings relative to body size can be associated with lower wingbeat frequency. Hedrick et al. (2024) review flight stability under gusts and perturbations, emphasizing the time-varying forces produced by oscillating wings.

**Seedrift use:** a moth-like creature needs more than animated wings. Its flight model or design dossier must connect body mass, wing area, wing loading, stroke amplitude/frequency, propulsion reserve, maneuverability, passive stability, sensory feedback and disturbance response. A lightweight glider may use powered launch plus glide; a hovering flyer needs a much larger continuous power budget. Do not make every moth hover or fly identically.

Sources:
- Treidel et al. (2024), *Insect Flight: State of the Field and Future Directions*, Integrative and Comparative Biology 64:533–555. DOI: https://doi.org/10.1093/icb/icae106
- Darveau (2024), *Insect Flight Energetics and the Evolution of Size, Form, and Function*, Integrative and Comparative Biology 64:586–597. DOI: https://doi.org/10.1093/icb/icae028
- Hedrick, Blandford & Taha (2024), *Biomechanics of Insect Flight Stability and Perturbation Response*, Integrative and Comparative Biology 64:611–618. DOI: https://doi.org/10.1093/icb/icae076

### 2.3 Aquatic locomotion needs flexibility, thrust and fluid mechanics

Fish locomotion is not adequately described by the silhouette alone. Jimenez et al. (2023) identify body flexibility as a hidden axis of biomechanical diversity: stiffness and damping influence how muscular, structural, inertial and fluid forces interact. A 44-species comparison of body-and-caudal-fin swimming found shared kinematic features across substantial morphological diversity, suggesting a continuum rather than rigid discrete swimming categories.

**Seedrift use:** for Tidewater Expanse and Deepsea Shelf organisms, specify propulsion method, body/fin flexibility, stiffness distribution, thrust direction, drag, turning authority, buoyancy/attachment, fluid density/viscosity and flow exposure. Do not label a creature “aquatic” and then use a terrestrial walk controller. First establish the biome's fluid and pressure conditions.

Sources:
- Jimenez et al. (2023), *Flexibility is a hidden axis of biomechanical diversity in fishes*, Journal of Experimental Biology 226(Suppl 1):jeb245308. DOI: https://doi.org/10.1242/jeb.245308
- *Convergence of undulatory swimming kinematics across a diversity of fishes* (2021), Proceedings of the National Academy of Sciences. https://pmc.ncbi.nlm.nih.gov/articles/PMC8670443/
- Liao (2025), *Towards the yin and yang of fish locomotion: linking energetics, ecology and mechanics through field and lab approaches*, Journal of Experimental Biology 228(Suppl 1):jeb248011. DOI: https://doi.org/10.1242/jeb.248011

### 2.4 Sensory systems must match the medium and the signal

Derby & Caprio (2024) explain that animals' chemical senses are specialized to the ecologically relevant chemicals in each species' sensory world. Aquatic chemical cues can guide food location, mate choice and danger avoidance. Substrate vibration is also a real information channel: insect vibrational signals are shaped by heterogeneous substrates, signal frequency, body coupling and the position of receptor organs. Electroreception is another possible modality, but it must be grounded in the medium and source of the electric field; aerial electroreception is a newer and still developing area of research.

**Seedrift use:** define sensor channels explicitly rather than giving every creature generic “senses.” Candidate channels include:
- visual detection: contrast, wavelength sensitivity, polarization, motion and light-pattern decoding;
- chemical detection: airborne, dissolved or substrate-bound cues, with diffusion and wind/current effects;
- mechanosensation: contact, substrate vibration, pressure gradients, water flow or air movement;
- electroreception: only where electrical fields and appropriate receptor mechanisms are justified;
- thermal sensing: local temperature/radiant gradients, not an assumed solar day/night cue.

Every AI stimulus must be detectable by that organism, through a medium in which the signal can travel, within a specified range and noise level.

Sources:
- Derby & Caprio (2024), *What are olfaction and gustation, and do all animals have them?*, Chemical Senses 49:bjae009. DOI: https://doi.org/10.1093/chemse/bjae009
- Kamio, Yambe & Fusetani (2022), *Chemical cues for intraspecific chemical communication and interspecific interactions in aquatic environments*, Fisheries Science 88:203–239. DOI: https://doi.org/10.1007/s12562-021-01563-0
- Virant-Doberlet et al. (2023), *Functional Diversity of Vibrational Signaling Systems in Insects*, Annual Review of Entomology 68:191–210. DOI: https://doi.org/10.1146/annurev-ento-120220-095459
- England & Robert (2022), *The ecology of electricity and electroreception*, Biological Reviews 97:383–413. DOI: https://doi.org/10.1111/brv.12804
- *Aerial electroreception* (2024), Current Biology 34:R1018–R1023. DOI: https://doi.org/10.1016/j.cub.2024.06.028

### 2.5 Feeding symbiosis is a mechanism, not a decorative organ

Microbial symbionts can help some herbivores access nutritionally difficult plant material, but those partnerships are lineage- and diet-dependent. Li et al. (2021) describe fungus-farming insects using microbial partners to process plant biomass. Reviews of insect–microbe interactions show that associated microbes can influence host physiology, ecology and fitness, while many microbes have no established function.

**Seedrift use:** the Grazer's proposed fermentative gut must specify:
- what substrate it eats (not just the word “grass”);
- which compounds it can digest directly;
- whether microbes are required, facultative or merely associated;
- how the symbionts are acquired and maintained;
- what products the host absorbs;
- how the host controls microbial growth;
- what happens if the symbiont is lost;
- the nutrient, water and energy cost of maintaining the partnership.

Do not give every grazer a convenient fermentation chamber. A microbial partner may be unnecessary for some diets, and the Kharon plant-like forms are not yet proven to have Earth-like cellulose or lignin.

Sources:
- Li et al. (2021), *Symbiont-Mediated Digestion of Plant Biomass in Fungus-Farming Insects*, Annual Review of Entomology 66:297–316. DOI: https://doi.org/10.1146/annurev-ento-040920-061140
- *Insect–microbe interactions and their influence on organisms and ecosystems* (2024), Ecology and Evolution 14:e11699. DOI: https://doi.org/10.1002/ece3.11699
- *Concepts and Consequences of a Core Gut Microbiota for Animal Growth and Development* (2022), Annual Review of Animal Biosciences 10:177–201. DOI: https://doi.org/10.1146/annurev-animal-013020-020412

### 2.6 Pollination is a reproductive transfer process, not simply visiting a glowing plant

A flower visitor is not automatically a pollinator. Pollination requires transfer of compatible reproductive material to a receptive structure and a resulting reproductive consequence. Plant–pollinator relationships may be mutualistic or deceptive; chemical and visual signals can attract visitors without a food reward.

**Seedrift use:** until Kharon's rooted/filamentous organisms have defined gametes, compatible reproductive structures and viable progeny, use **propagule vector** or **spore disperser** as the safer candidate role for Lumen Moth. Reserve “pollinator” for a documented transfer process. A moth can visit a fungus or reed and still fail to reproduce the host.

Source: Slavković & Bendahmane (2025), *Plants, Pollinators and Pheromones: Promises and Lies of Semiochemicals*, Plant, Cell & Environment 48:6865–6873. DOI: https://doi.org/10.1111/pce.15670

### 2.7 Kharon's light should be designed as information with costs

Oakley (2025) synthesizes how bioluminescent signals vary through wavelength, intensity, spatial pattern and temporal dynamics. Duchatelet & Dupont (2025) review marine eukaryote systems and distinguish intrinsic from symbiotic/extrinsic light sources, their organs/cells, spectral output, physiological control and proposed functions. Biological light can be used in defense, prey attraction, camouflage, recognition and courtship; it is not one universal “glow organ.”

**Seedrift use:** keep the world-bible rule that Kharon's glow is communication. At species level, still specify emitter mechanism, receiver sensitivity, signal channel, ecological function, energetic/material cost, control timing, concealment/false-signal risk and what happens when the emitter is damaged. Do not contradict the canon's symbolic color grammar (amber/alarm, cyan/calm, violet/memory) with arbitrary species meanings. Distinguish an in-world biological signal from a renderer's emissive material.

Sources:
- Oakley (2025), *Visual information in the dark: Bioluminescence and perceptual design through evolution*, Functional Ecology 39:2611–2625. DOI: https://doi.org/10.1111/1365-2435.70106
- Duchatelet & Dupont (2025), *Marine eukaryote bioluminescence: a review of species and their functional biology*, Marine Life Science & Technology 7:366–381. DOI: https://doi.org/10.1007/s42995-024-00250-0

### 2.8 Do not force a negative trade-off into every trait pair

The 2024 meta-analysis by Chang et al. found no strong overall evidence for the expected negative genetic correlations among several commonly discussed life-history traits; it instead reported a modest positive genetic correlation between survival and other life-history traits, with high heterogeneity and important caveats. Resource acquisition and environmental context can change the sign and strength of correlations.

**Seedrift use:** every adaptation needs a *mechanistic cost or constraint*, but the game should not automatically impose a universal genetic penalty. A larger organism may acquire more resources and support both growth and survival; another lineage may pay in maintenance, maneuverability or development time. Write trade-offs as conditional hypotheses and validate them against the specific physiology and environment.

Source: Chang et al. (2024), *What is the meta-analytic evidence for life-history trade-offs at the genetic level?*, Ecology Letters 27:e14354. DOI: https://doi.org/10.1111/ele.14354

## 3. Source-grounded audit of the three scripted organisms

### 3.1 Bloomfields Grazer

**Observed runtime code:** scripts/creatures/grazer.gd extends CharacterBody3D. It moves toward randomly selected positions near a stored home point at walk_speed = 1.2; within alert_range = 6.0 it enters alert; within flee_range = 3.0 it flees at flee_speed = 4.2. Its state name forage does not trigger food detection, intake, digestion or resource depletion.

**Functional gaps and recommendations:**
1. Decide whether its primary resource is seedgrass tissue, root-associated microbial film, fungal material, or a mixed diet. Do not combine these without a digestibility/foraging rationale.
2. Define an acquisition structure: scrape, crop, filter, rasp, pierce or absorb. The mouth and head must match the resource.
3. Define gut processing and whether a symbiont is required. Include substrate, absorbable products, nutrient limits and symbiont acquisition.
4. Give the AI a food-site cue that its sensory anatomy can detect. Chemical gradients, visual glow patterns and substrate vibration are distinct channels.
5. Establish activity around the four-minute bright/dim pulse: the world bible says the grazer is diurnal, meaning the bright phase in this sunless world. Do not imply sunlight, solar photosynthesis or rapid global temperature change.
6. Define an anti-predator response in terms of detection range, acceleration, turning radius, refuge use and concealment—not only a distance threshold.
7. Define growth stages, juvenile food, maturation and reproduction before adding population growth.

**Code-level compatibility risks to test later:** the script uses ordinary distance_to() and direction_to() and only adjusts horizontal X/Z velocity; it does not apply its own gravity. That is consistent with the current local, world-Y-up prototype but is not evidence of complete spherical-surface locomotion. Its spatial queries also do not use SeedriftPlanetaryWorld.wrapped_distance() or a seam-aware direction helper.

### 3.2 Lumen Moth

**Observed runtime code:** scripts/creatures/lumen_moth.gd extends Node3D, not CharacterBody3D. Its _process() method writes its position along an orbit around a center node, advances a wing phase and scales wing nodes. ecosystem.gd spawns it above a position and adds a scan target, but no flight collision body. Its current behavior is a scripted beacon orbit.

**Functional gaps and recommendations:**
1. Choose its ecological job: true pollinator, spore disperser, propagule carrier, parasite vector, or a signal-following animal with no plant-reproduction role. Do not leave all roles active simultaneously.
2. If it transfers spores/propagules, define attachment site, payload mass, release cue, travel distance, germination viability and destination compatibility.
3. If it is a true pollinator, define the reproductive material, donor/recipient structures, compatibility, transfer efficiency and resulting offspring. A visual visit is not enough.
4. If it flies, specify mass, wing area, wing loading, stroke frequency/amplitude, power reserve, stability, turn response, gust tolerance and takeoff/landing. A kinematic orbit is an animation path, not aerodynamic flight.
5. Define its sensory system. Photoreception can detect a luminous pattern only if the eye/photoreceptor is sensitive to its wavelength, contrast, intensity and temporal pattern. Chemical sensing may be more reliable for close-range target confirmation.
6. The world bible calls it nocturnal: map this to the dim phase of Kharon's pulse, not to solar night. Explain whether it seeks dimness for concealment, signal contrast, reduced disturbance or another defined mechanism.
7. Its orbit around a player FieldBeacon is a gameplay placeholder until the ecology explains why a wild disperser would circle an artificial beacon.

**Visual/biological boundary:** emissive wings and antenna lights are presentation; they are not proof of a light-production organ or energy pathway. The document should specify whether its light is intrinsic, symbiotic or externally supplied.

### 3.3 Rift Stalker

**Observed runtime code:** scripts/creatures/predator.gd extends CharacterBody3D and runs patrol → investigate → hunt → attack → retreat. Its target is the player. It samples player displacement/speed, applies a weather noise multiplier if the optional controller exists, and adjusts the detection range. Default values include patrol speed 1.7, hunt speed 5.6, detection range 15.0, attack range 2.1 and attack damage 12.0. Its comments describe non-lethal player pressure; its deter() method triggers retreat.

**Functional gaps and recommendations:**
1. Separate the existing player-pressure system from ecological predation. Preserve the non-lethal player design unless a separate explicit design decision changes it.
2. Choose natural prey. The Grazer is a candidate, not an established prey relationship. Include prey age/size, habitat overlap, encounter rate, capture difficulty and defensive response.
3. Choose a hunting mode: ambush, pursuit, flush-and-capture, trap, lunge or scavenging. The body plan, forelimbs, jaw/feeding apparatus and energy budget must follow that mode.
4. Define the sensory mechanism. Current code uses player movement speed as a noise proxy; it does not implement visual line-of-sight, olfaction, chemical trail tracking, vibration sensing or electroreception. Give the animal a sensory world and make AI decisions use those channels.
5. Define prey capture success, failed-hunt cost, injury risk, handling time, feeding rate, digestion, satiation and carrion/decomposition consequences. A predator cannot generate energy merely because an attack animation occurred.
6. Define territory and prey-density feedback. A predator's reproduction/recruitment must not exceed the prey-energy supply indefinitely.
7. If Relay Scar electrical sensing is retained, specify the physical field, conductive medium, receptor structure and signal-to-noise range. Electroreception is a plausible analogue, not a free “special power.”

**Code-level compatibility risks to test later:** like the Grazer, it uses ordinary Euclidean distance and X/Z steering, not wrap-aware displacement. It also has no explicit gravity integration. Its current hunt state means hunt the player, not hunt wildlife.

## 4. Audit of the twenty registry-only fauna concepts

All twenty below remain design concepts, not scripted/implemented fauna. The recommendations are constraints and unanswered dossier questions, not approved final anatomy.

| Concept | Current candidate role/body | Main functional question to resolve |
|---|---|---|
| Sporeback grazer | Wetland filter-feeding detritivore with dorsal plates | Is it filtering suspended particles or scraping attached fungal film? These require different feeding structures, water/flow conditions and behavior. Define the captured food and the medium that carries it. |
| Signal scavenger | Relay Scar scavenger with conductive sensory appendages | Separate signal detection from nutrition. Mineralized signal debris is not automatically edible or an energy source. Define an organic food source and the actual electrical/chemical cue. |
| Relay mite | Tiny segmented crawler; currently described as detritivore, parasite or mutualist | Choose one primary ecological relationship. A parasite needs a host and transmission route; a mutualist needs a reciprocal benefit; a detritivore needs a defined detrital substrate. Do not leave all three roles unresolved. |
| Ridge grazer | Flattened rock-surface mat grazer with adhesive pads | Define adhesion chemistry/physics on dry, dusty, wet or mineral surfaces; feeding-site access; wind exposure; and how the creature detaches without damaging itself. |
| Thermal moth | Warm-seam pollinator/glider using thermal gradients | Specify whether it powers flight or glides after launch. Thermal sensing, atmospheric density and stable updrafts must be justified; local vent heat is not the four-minute pulse. |
| Canopy grazer | Six-limbed climber with gripping toes and counterbalance tail | Set body mass, load per contact, grip/release mechanism and substrate limits. A climbing specialization should have a clear ground-locomotion penalty only if mechanics produce it. |
| Ember grazer | Heat-tolerant consumer of warm microbial/fungal mats | Define the actual thermal range, refuge temperature, water activity, heat-damage and recovery rates. Heat tolerance is not simply more armor; avoid assuming evaporative cooling is available. |
| Cinder moth | Broad-wing flyer with heat-resistant scales near thermal fungi | Link wing area and body mass to flight power; define a non-solar source of thermal gradients and the sensory/behavioral reason for vent-margin activity. Do not use cooler night unless local measured temperatures support it. |
| Dune crawler | Low segmented burrower/detritivore with broad feet | Define the grain size, cohesion, burial depth, compaction and moisture gradients. Broad feet, lateral paddles and burrowing claws have different locomotor functions. Specify salt and water balance separately. |
| Saltwing moth | Narrow-wing glider and drought-reed propagule disperser | Gliding still requires lift and a viable launch/landing envelope. Define flight versus glide phases, propagule payload, water-retention surface and gas-exchange route. |
| Frost grazer | Compact cold-adapted mat grazer near geothermal fractures | Distinguish freeze avoidance, supercooling and freeze tolerance. Define body-fluid/solvent conditions and viable temperature ranges before assigning antifreeze-like compounds. |
| Aurora moth | Compact flyer/propagule vector with large photoreceptive structures | Define what biological signal it detects and the receiver's spectral/temporal sensitivity. A signal relay role requires an actual information-transfer behavior, not just following a light source. |
| Tide grazer | Benthic grazer with anchoring appendages and exchange surfaces | Resolve the Tidewater Expanse's fluid movement first. The world bible has not established a moon/companion tide driver. Define current, flow, salinity, pressure, exchange chemistry and the mat resource. |
| Glow skimmer | Buoyant surface/subsurface consumer with fins or membrane paddles | Choose body/caudal undulation, fin propulsion or rowing/paddling. Define buoyancy control, hydrodynamic stability, dissolved reactant exchange and the luminous bloom it follows. Do not assume oxygen unless Kharon's aquatic chemistry supports it. |
| Shelf crawler | Deep benthic grazer/scavenger with load-bearing limbs and armor | Define pressure range, fluid chemistry, substrate, food flux and movement cost. Slow metabolism cannot be inferred from deep habitat alone; it needs an energy budget and life-history rationale. |
| Pressure ray | Flattened finned swimmer; role unresolved between predator and filter feeder | Choose predator or filter feeder before anatomy is locked. Predation needs capture structures and prey; filter feeding needs a flow path, particle-size selectivity and filtration surface. Both require different energy and sensory models. |
| Root grazer | Cave crawler consuming root-associated microbial/fungal biomass | Specify which root-associated guild it consumes and how it detects it in the cave. Chemical/tactile navigation is a candidate; do not assume visual independence without a sensory dossier. |
| Cave moth | Confined-space flyer with candidate echo/vibration/chemical senses | Select and justify each modality. Echolocation needs a generated signal, receiving structures, bandwidth, range and useful propagation medium; vibration sensing needs contact/substrate coupling. These are not interchangeable. |
| Crystal crawler | Multi-limbed mineral-biofilm grazer with abrasion-resistant plates | Define the food film and mouth/tool geometry, crystal hardness/roughness, adhesion and wear/repair. Mineral resistance does not imply the animal metabolizes the crystal. |
| Prism moth | Reflective-cave signal vector with polarized-light-sensitive eyes | Polarization detection requires a polarized signal field and specialized photoreception; reflections alone do not guarantee a stable cue. Test whether crystal optics improve or confuse detection. |

## 5. Cross-species consistency rules

### 5.1 Keep function separate from ancestry

“Grazer,” “moth,” “crawler,” “ray” and “mite” are human-facing analogies or functional labels, not proof that all members share a Kharon lineage. Document 22 remains the taxonomy authority. Similar locomotion or diet may be convergent.

### 5.2 Do not give every species the same sensory package

Examples of plausible specialization:
- surface crawlers may detect substrate vibration through contact structures;
- aquatic organisms can track dissolved chemical cues and flow;
- flyers can use visual, chemical, mechanosensory and possibly electrical cues, but every channel needs receptor anatomy and a physical signal;
- cave dwellers may emphasize tactile, chemical, acoustic or vibrational information depending on habitat geometry;
- a signal-following moth requires appropriate photoreceptors and signal parsing; a grazer may use chemical gradients to locate a feeding patch.

No animal should react to invisible stimuli simply because the game AI needs a convenient target.

### 5.3 Keep energy and material flows explicit

For every feeding relationship, document the source organism/resource, edible fraction, acquisition cost, processing mechanism, assimilation efficiency, waste products and replenishment rate. Symbiosis can supply capabilities or nutrients, but it also needs partner maintenance, transmission and failure behavior.

### 5.4 Treat light as both ecology and performance cost

Every visible biological light source should have:
- intrinsic, symbiotic or other justified source;
- emitting tissue/organelle/partner;
- controllable wavelength/intensity/pattern/duty cycle;
- receiver and behavioral consequence;
- energetic/material cost;
- environmental transmission and occlusion;
- vulnerability, concealment or predation consequence.

The Kharon world-bible color grammar remains authoritative. A renderer emissive shader does not implement this physiology.

### 5.5 Avoid universal penalties

Do not make every strong trait slow, hungry, short-lived or infertile by default. Require an actual causal limitation and allow environmental resource acquisition to alter trait correlations. Record whether a trade-off is a physical constraint, allocation choice, genetic covariance, or merely a gameplay balance rule.

## 6. Runtime/source discrepancies and future verification

The current local world is a bounded X/Z playable patch with world-Y-up movement and coordinate wrapping. SeedriftPlanetaryWorld wraps the player's X and Z coordinates and exposes wrapped_distance(). The inspected creature scripts steer in X/Z and use ordinary distance_to()/direction_to() calls; ecosystem.gd also uses ordinary Euclidean distance in _despawn_far(). Thus the player can wrap across an edge while an NPC or despawn check still measures the long straight distance. This is a source-level seam-correctness risk; it has not been validated as a live reproduced defect in this iteration.

The scripts for Grazer and Rift Stalker do not integrate gravity in their own physics loops. Lumen Moth sets its position kinematically. This may be sufficient for the current flat prototype, but it is not a completed locomotion model for a fully curved planetary surface, underwater movement or free flight.

The current scene/runtime must be treated as a local playable slice, not a complete spherical physics environment. Future swimming, flight and curved-surface mechanics must be designed against actual implemented world geometry and tested independently.

**Do not fix these items in this research iteration.** The master plan's active stability/visual-continuity work remains the runtime priority. When that work permits, create narrow tests for: seam-crossing detection, seam-aware despawning, NPC gravity/floor contact, moth target/landing behavior, flight perturbation response, aquatic force direction, and actor-to-population ledger reconciliation.

## 7. Recommended species-dossier completion order

1. **Bloomfields Grazer:** choose food source and feeding method; close its energy/resource loop; then add growth/reproduction only after resource supply is known.
2. **Lumen Moth:** decide true pollinator versus propagule/spore vector; define the plant/fungal reproductive process; then specify flight mechanics and sensory channels.
3. **Rift Stalker:** retain player-pressure gameplay separately; decide natural prey and hunting mode; define capture/digestion/energy closure before connecting it to population dynamics.
4. **Tidewater and Deepsea forms:** resolve fluid chemistry, flow, pressure and resource flux before finalizing swimming, filtration or exchange organs.
5. **Relay-associated fauna:** define Relay signal/field properties and distinguish signal-following from nutrition, parasitism and mutualism.
6. **Remaining terrestrial forms:** define each substrate, food patch, sensory world and movement cost; share developmental grammar only when ancestry or a deliberate design constraint supports it.

## 8. Visual reference policy

This document uses **links to source papers and their published figures**, not re-hosted copies of copyrighted journal images. Useful figure-rich starting points include:
- Cloyed et al. (2021), allometric locomotion data across 884 species: https://doi.org/10.1002/ecy.3369
- Darveau (2024), body mass, wing area, wingbeat frequency and energetic figures: https://doi.org/10.1093/icb/icae028
- Treidel et al. (2024), insect flight machinery, sensory control and development: https://doi.org/10.1093/icb/icae106
- Jimenez et al. (2023), body flexibility and fish locomotor mechanics: https://doi.org/10.1242/jeb.245308
- Duchatelet & Dupont (2025), documented marine light organs, emission spectra and functions: https://doi.org/10.1007/s42995-024-00250-0

Use these as scientific visual references, not as assets to copy directly. If Seedrift later needs original creature concept sheets or in-game anatomy plates, create original illustrations informed by the functional constraints and clearly label them as fictional.

## 9. Validation checklist for every future species

A species dossier is not ready for implementation until it answers:

- What exact resource does it acquire, and from what habitat patch?
- How does its anatomy acquire, process and assimilate that resource?
- What are its primary energy source, limiting nutrients, water/solvent needs and waste products?
- What locomotor mode is used, and how do size, acceleration, turning, endurance and terrain affect it?
- Which sensory structures detect which physical/chemical signals, through what medium and at what range?
- What is its body-support/exchange/transport design?
- How does it reproduce, disperse, develop, mature and die?
- Which traits are heritable, plastic, acclimatory, symbiotic or condition-dependent?
- How does it interact with other species and the biome's resource network?
- What is the light-emission mechanism and cost, if it glows?
- Can the population persist without unbounded energy/resource creation?
- What can be tested offline before any scene or actor is added?

## 10. Evidence boundary and open decisions

Earth animal biomechanics, insect flight, fish swimming, sensory ecology and microbial symbioses provide comparative mechanisms. They do not prove that Kharon uses DNA, animal-style organs, conventional flowers, oxygen breathing, insect wings, Earth's water chemistry or Earth's phylogenetic lineages.

The world bible establishes Kharon as a sunless rogue planet, the bright/dim four-minute pulse, biological light and communication, the Relay and the Chorus. It does not establish the exact chemistry, reproductive systems, prey relationships, pressure ranges, fluid properties or detailed anatomy for most registry fauna. The Tidewater Expanse's ordinary tidal driver remains unresolved; do not invent a moon or companion.

No new fauna is canon-approved by this document. No new behavior is implemented by this document.

## 11. References

1. Cloyed, C.S. et al. (2021). *The allometry of locomotion*. Ecology 102(7):e03369. https://doi.org/10.1002/ecy.3369
2. Treidel, L.A. et al. (2024). *Insect Flight: State of the Field and Future Directions*. Integrative and Comparative Biology 64(2):533–555. https://doi.org/10.1093/icb/icae106
3. Darveau, C.-A. (2024). *Insect Flight Energetics and the Evolution of Size, Form, and Function*. Integrative and Comparative Biology 64(2):586–597. https://doi.org/10.1093/icb/icae028
4. Hedrick, T.L., Blandford, E. & Taha, H.E. (2024). *Biomechanics of Insect Flight Stability and Perturbation Response*. Integrative and Comparative Biology 64(2):611–618. https://doi.org/10.1093/icb/icae076
5. Jimenez, Y.E. et al. (2023). *Flexibility is a hidden axis of biomechanical diversity in fishes*. Journal of Experimental Biology 226(Suppl 1):jeb245308. https://doi.org/10.1242/jeb.245308
6. Di Santo, V. et al. (2021). *Convergence of undulatory swimming kinematics across a diversity of fishes*. Proceedings of the National Academy of Sciences 118(49):e2113206118. DOI: https://doi.org/10.1073/pnas.2113206118
7. Liao, J.C. (2025). *Towards the yin and yang of fish locomotion: linking energetics, ecology and mechanics through field and lab approaches*. Journal of Experimental Biology 228(Suppl 1):jeb248011. https://doi.org/10.1242/jeb.248011
8. Derby, C.D. & Caprio, J. (2024). *What are olfaction and gustation, and do all animals have them?* Chemical Senses 49:bjae009. https://doi.org/10.1093/chemse/bjae009
9. Kamio, M., Yambe, H. & Fusetani, N. (2022). *Chemical cues for intraspecific chemical communication and interspecific interactions in aquatic environments*. Fisheries Science 88:203–239. https://doi.org/10.1007/s12562-021-01563-0
10. Virant-Doberlet, M. et al. (2023). *Functional Diversity of Vibrational Signaling Systems in Insects*. Annual Review of Entomology 68:191–210. https://doi.org/10.1146/annurev-ento-120220-095459
11. England, S.J. & Robert, D. (2022). *The ecology of electricity and electroreception*. Biological Reviews 97(1):383–413. https://doi.org/10.1111/brv.12804
12. *Aerial electroreception* (2024). Current Biology 34(20):R1018–R1023. https://doi.org/10.1016/j.cub.2024.06.028
13. Li, H. et al. (2021). *Symbiont-Mediated Digestion of Plant Biomass in Fungus-Farming Insects*. Annual Review of Entomology 66:297–316. https://doi.org/10.1146/annurev-ento-040920-061140
14. *Insect–microbe interactions and their influence on organisms and ecosystems* (2024). Ecology and Evolution 14(7):e11699. https://doi.org/10.1002/ece3.11699
15. *Concepts and Consequences of a Core Gut Microbiota for Animal Growth and Development* (2022). Annual Review of Animal Biosciences 10:177–201. https://doi.org/10.1146/annurev-animal-013020-020412
16. Slavković, F. & Bendahmane, A. (2025). *Plants, Pollinators and Pheromones: Promises and Lies of Semiochemicals*. Plant, Cell & Environment 48(9):6865–6873. https://doi.org/10.1111/pce.15670
17. Oakley, T.H. (2025). *Visual information in the dark: Bioluminescence and perceptual design through evolution*. Functional Ecology 39(10):2611–2625. https://doi.org/10.1111/1365-2435.70106
18. Duchatelet, L. & Dupont, S. (2025). *Marine eukaryote bioluminescence: a review of species and their functional biology*. Marine Life Science & Technology 7:366–381. https://doi.org/10.1007/s42995-024-00250-0
19. Chang, C. et al. (2024). *What is the meta-analytic evidence for life-history trade-offs at the genetic level?* Ecology Letters 27:e14354. https://doi.org/10.1111/ele.14354
