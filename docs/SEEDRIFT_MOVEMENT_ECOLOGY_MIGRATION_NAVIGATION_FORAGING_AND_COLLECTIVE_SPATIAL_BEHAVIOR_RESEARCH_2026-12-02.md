# Seedrift Integrated Research: Movement Ecology, Migration, Navigation, Foraging and Collective Spatial Behavior

**Date:** 2026-12-02  
**Scope:** From locomotor biomechanics and individual spatial decisions through migration, collective movement, landscape connectivity and ecosystem engineering.  
**Status:** Research and proposed architecture only. No gameplay implementation is claimed.

## Executive synthesis

Movement is not simply a velocity vector attached to an animal. It emerges from internal state, locomotor machinery, sensory information, inherited and learned navigation, environmental resistance, resource distribution, predation risk, social context and movement history. Movement then changes the environment: animals transport nutrients and propagules, consume resources, create trails and burrows, alter soil structure and hydrology, connect habitat patches and change encounter rates in food webs.

A credible simulation should separate seven concerns: (1) whether to move, (2) where to move, (3) how to move, (4) what sensory evidence is available, (5) what the individual remembers, (6) how social partners influence movement, and (7) what ecological consequences movement creates. These concerns operate at different timescales and simulation fidelities.

The movement ecology framework links internal state, motion capacity, navigation capacity and external environment. A 2025 review emphasizes that predicting movement under rapidly changing environments remains difficult because these drivers interact and modified landscapes change both movement opportunities and the reliability of cues [1]. Seedrift should therefore avoid one universal steering rule or one fixed movement radius per species.

## 1. Movement ecology as a coupled causal system

### 1.1 Four interacting components

**Internal state:** energy reserves, hydration, oxygenation, thermal load, injury, hunger, reproductive condition, stress, age/stage, disease, social status and current goals.

**Motion capacity:** body size and shape, muscle power, limb/fin/wing geometry, gait repertoire, endurance, buoyancy, substrate interaction, turning ability and fatigue recovery.

**Navigation capacity:** sensory range and reliability, directional compass, path integration, landmark recognition, olfactory gradients, memory, route learning and social information.

**External environment:** terrain, vegetation density, water depth/current, wind, temperature, atmospheric composition, resource distribution, predators, barriers, refuges and disturbance.

A stochastic action policy can be written:
\[
P(a_i\mid s,e,m)=\frac{\exp(\beta Q(a_i\mid s,e,m))}{\sum_j\exp(\beta Q(a_j\mid s,e,m))}
\]
where state s, environment e, memory m and action value Q jointly influence choice. Candidate actions include move, remain, forage, flee, rest, shelter, investigate, follow, disperse or migrate. Q may incorporate energetic cost, expected gain, risk, information value and future consequences. This is a computational abstraction, not a claim that animals consciously optimize a scalar.

### 1.2 Nested timescales

Movement occurs from millisecond sensorimotor corrections to seasonal migrations and multigenerational range shifts. These scales should not share one timer. Fast local steering can operate while a slower goal process decides to return to a nest or seasonal refuge. Regional simulation can advance slow processes coarsely while nearby actors retain high-frequency movement.

### 1.3 Occupancy is not movement

An animal's presence can indicate attraction, slow transit, resting, territorial defense, resource handling, concealment or entrapment by a barrier. A density map alone cannot distinguish these. Path directionality, pauses, transitions among behavioral states and route choices matter. Regional population abundance should not be conflated with live actor count or player proximity.

## 2. Locomotor biomechanics and energetic cost

### 2.1 Forces, work and movement modes

A general mechanical balance is:
\[
m\frac{d\mathbf v}{dt}=\mathbf F_{prop}+\mathbf F_{support}+\mathbf F_{buoyancy}+\mathbf F_{lift}-\mathbf F_{drag}-\mathbf F_{contact}
\]
Not all terms apply to every animal. On land, substrate reaction and friction dominate support and traction. In water, buoyancy and hydrodynamic drag matter. In air, lift and induced/profile drag matter. Burrowing requires displacement and failure of granular or cohesive substrate.

Mechanical power is P = F dot v, but metabolic power exceeds external mechanical power because muscle efficiency is limited and varies with contraction type, speed, temperature and fatigue. A 2025 review synthesizes movement energetics from exercise through ecological and evolutionary timescales [2]. Travel distance alone is therefore an inadequate energy cost.

### 2.2 Cost of transport and scaling

\[
COT=\frac{E_{metabolic}}{m d}
\]
Cost of transport varies with speed, gait, slope, substrate, medium, current, temperature and load. Different locomotor modes have different energetic minima. A useful game approximation is:
\[
E_{move}=d\,m^\alpha c_{mode}f_{speed}f_{slope}f_{substrate}f_{load}f_{weather}
\]
The exponent and coefficients should be species-profiled, not universal. Keep energy cost separate from time cost: a slow route may save energy but increase predator exposure.

Froude number can compare dynamic similarity in legged movement:
\[
Fr=\frac{v^2}{gL}
\]
Reynolds number characterizes inertial versus viscous forces in fluid movement:
\[
Re=\frac{\rho vL}{\mu}
\]
These are explanatory dimensionless groups, not direct gameplay settings. They can guide plausible parameterization across body sizes and media.

### 2.3 Gait selection and terrain

Walking, trotting, running, hopping, bounding, climbing, crawling, swimming, flying, gliding and burrowing have different stability and energy regimes. Gait transitions depend on body size, limb geometry, speed and substrate. The creature should select a mode based on speed demand, fatigue, terrain and risk; sprint briefly at high cost; then recover. Loose scree, wet rock, dense vegetation, mud and steep gradients should change speed, stability or energy expenditure.

A 2025 swimming biomechanics chapter reviews steady swimming, body and caudal propulsion, maneuverability, vertical movement and energetic costs [3]. Water depth and current should therefore affect aquatic locomotion; water should not merely be treated as a different walkable surface.

### 2.4 Fatigue, recovery and physiology

Distinguish short-term power depletion, longer-term energy reserve loss, thermal strain, oxygen limitation, muscle damage, dehydration and recovery. A simple phenomenological state is:
\[
\frac{dF}{dt}=k_{work}P_{relative}^{p}-k_{recover}R(environment,state)F
\]
Fatigue accumulates under exertion and decays during rest, feeding, shelter and favorable conditions. This is not a complete physiological model. Seedrift's atmosphere and survival systems could contribute hypoxia or toxin exposure to locomotor capacity, but species-specific tolerance profiles are required to avoid applying player physiology to all fauna.

## 3. Foraging theory and spatial resource decisions

### 3.1 Patches are dynamic and multidimensional

Foragers respond to resource density, renewal, depletion, handling time, travel distance, competition, predation risk, digestibility and nutrient balance. Food is not a scalar pickup count. A patch may contain multiple nutrients and toxins, and its value changes as individuals feed, plants regrow, prey move and seasons change.

Gross consumption differs from assimilated energy. Digestion delay, assimilation efficiency, water and limiting nutrients matter. An animal may prioritize protein, water or minerals rather than total calories. A simple diet utility can be:
\[
U_{diet}=E_{gain}-\sum_k w_k Deficit_k-\sum_j q_j Toxin_j
\]
This is a useful abstraction, not conscious numerical optimization.

### 3.2 Marginal Value Theorem and its limits

The Marginal Value Theorem predicts when a forager should leave a depleting patch to maximize long-run average gain under specified assumptions. In simplified form:
\[
R'(t^*)=\frac{R(t^*)}{t^*+T}
\]
where T is travel time. Its classic interpretation assumes a patch structure, diminishing returns and predictable encounters. A 2025/2026 analysis of diving foragers cautions that patch residence can be influenced jointly by prey abundance and physiological aerobic capacity; diminishing returns need not be the sole driver, and habitat heterogeneity changes predictions [4]. Do not use MVT as a universal behavior script.

### 3.3 Central-place foraging

Nesting, denning and colony-forming animals face a return constraint. A trip's value includes outbound and return costs, load capacity, offspring provisioning and risk of leaving refuge unattended. Travel distance can produce a characteristic decline in patch profitability. This is useful for species with nests, burrows, breeding colonies or cached food.

### 3.4 Risk-sensitive foraging and predation landscapes

A patch's expected value can be represented:
\[
V_i=E[G_i]-\lambda(s)E[C_i]-\gamma(s)Risk_i
\]
The weights depend on state: starvation may increase risk tolerance, while provisioning young may increase caution. Risk includes predator density, visibility, escape cover, acoustic exposure and distance to refuge. The landscape of fear is not a fixed predator radius; it depends on encounter probability, detection, attack success, escape capacity and predator behavior.

### 3.5 Search and prey switching

Search strategies include area-restricted search, systematic coverage, random search, ambush, pursuit and trapline foraging. No single movement distribution is a universal animal law. Search should emerge from sensory range, resource predictability, memory and locomotor constraints.

Prey switching can generate nonlinear food-web responses. A predator may switch prey as one becomes scarce; this can stabilize or destabilize populations depending on preference, handling time and alternatives. Keep encounter rate separate from capture success.

## 4. Navigation, orientation and sensory integration

### 4.1 Different navigation problems

Separate orientation, compass use, position estimation, homing, route following, goal navigation and map-like inference. A 2025 review of map-and-compass navigation distinguishes cue sources, map structure and implementation, and considers how path integration may contribute to map learning [5]. A compass heading is not a complete map.

### 4.2 Path integration

Path integration estimates displacement by integrating self-motion signals:
\[
\Delta\mathbf x_t\approx\int_{t_0}^{t}\mathbf v(\tau)d\tau
\]
Noise in speed and heading causes drift. Landmarks and familiar routes correct accumulated error. A 2025 Nature Reviews Neuroscience review describes multisensory self-motion coding through motor commands, vestibular inputs, optic flow and proprioception, including predictive state estimation and landmark-referenced correction [6].

For Seedrift, represent path integration as a noisy internal displacement estimate. It becomes less reliable under sensory disruption, turbulent movement, darkness, injury or long uncorrected travel. Landmark observations reduce drift.

### 4.3 Landmarks, odor and sound

Landmarks may be visual silhouettes, skyline features, rock formations, vegetation boundaries, water edges, odor plumes, sound sources or thermal patterns. Their reliability depends on visibility, weather, light, wind and familiarity. Route memory can store ordered landmark transitions rather than a full coordinate map.

Odor-guided movement is complicated by turbulent advection, intermittent filaments and variable wind direction. An odor gradient is not always smooth. High-level behavior can alternate between plume contact, upwind surges, crosswind casting and local search. Regional atmosphere fields can influence odor transport but cannot resolve fine plumes without a dedicated local model.

Sound can reveal conspecifics, predators, prey, water and caves. It is altered by distance, obstruction, material absorption, wind, humidity and frequency. Seedrift's bounded acoustic propagation can supply uncertain bearing/range evidence; it should not provide omniscient target coordinates.

### 4.4 Celestial cues and magnetoreception

Sun position, stars and polarized skylight provide compass information in some taxa. Reliability varies with cloud, canopy, time and latitude. Species profiles should define cue capabilities; not every creature has a celestial compass.

Magnetic orientation is documented across several migratory taxa, but sensory mechanisms remain incompletely resolved and may differ among lineages. A 2026 review emphasizes flexible, idiosyncratic use of magnetic information, including compass-like and map-like roles, and argues that some long-distance navigation may require less information than a full map [7]. A 2026 review of magnetosensation discusses magnetic map navigation and environmental cues [8]. A 2024 Scientific Reports article proposes an ion-channel oscillation mechanism, but this is a proposed mechanism, not settled consensus [9].

Implementation guidance:
- Represent magnetic field as a directional or gradient cue only for species with the relevant sensory profile.
- Permit cue conflicts, calibration, individual variation and developmental imprinting.
- Do not hard-code one universal receptor or perfect GPS.
- Model anomalies only if Seedrift's planetary field supports them.

### 4.5 Multisensory cue weighting

A reliability-weighted estimate can be:
\[
\hat x=\frac{\sum_i w_i\hat x_i}{\sum_i w_i},\qquad w_i\propto\frac{1}{\sigma_i^2}
\]
Each cue provides an estimate and uncertainty. Biological weighting can also depend on salience, motivation and learning. When cues disagree, an animal may slow, investigate, revert to a familiar route or follow a social partner. Do not average all sensory channels equally.

## 5. Spatial memory, learning and route traditions

### 5.1 Memory as a time-dependent spatial field

Memory can be represented by familiarity values over cells, landmarks or route edges:
\[
M(x,t)=\sum_k w_k\exp[-(t-t_k)/\tau]K(d(x,x_k))
\]
Visits contribute strength, decay timescale and spatial influence. Separate memory channels can encode food, danger, refuge, route cost, social encounters and seasonal timing.

A 2024 review proposes approaches to identify memory effects in movement data using spatial and spatiotemporal familiarity covariates, including how often and how recently animals visited places [10]. Familiarity should be measurable history, not an arbitrary intelligence bonus.

### 5.2 Cognitive maps and learning tiers

A cognitive map supports novel inferences among previously experienced places, rather than only memorized coordinates. Capacities vary by taxon and context. A 2024 Nature study reports mental navigation-related activity in primate entorhinal cortex [11]. For simulation, use capability tiers:
- reactive: local cues and obstacle avoidance;
- route learner: remembers successful path sequences;
- place learner: stores refuge, food and danger locations;
- relational navigator: infers routes among known landmarks;
- social learner: acquires route information from experienced partners.

These are engineering tiers, not a universal biological ladder.

### 5.3 Memory failure and migration traditions

Memory can mislead when water sources dry, trails become exposed or stopovers disappear. Store confidence and observation recency separately; an old remembered resource should trigger investigation, not guarantee success.

Migration may be inherited, individually learned, socially transmitted or produced by combinations. A 2024 review describes how populations can transition from resident to migratory through inherited predispositions, spatial learning, resource tracking and social information [12]. Juveniles may inherit broad timing or direction and learn detailed route segments from experienced individuals. Cultural route fidelity can persist even after environmental conditions change.

## 6. Migration, nomadism and seasonal movement

### 6.1 Distinct strategies

- Obligate migration: regular movement between seasonal ranges.
- Partial migration: only some individuals migrate.
- Facultative migration: movement depends on current conditions.
- Nomadism: irregular tracking of variable resources.
- Irruptive movement: episodic large-scale movement after resource or population change.
- Altitudinal/latitudinal migration: seasonal movement along climatic gradients.
- Dispersal: movement away from natal/current breeding location with demographic consequences.
- Range shift: population distribution changes across generations; not individual migration.

Do not make every species migrate on a calendar. Endogenous state, photoperiod, temperature, rainfall, resource pulses, crowding, reproductive stage and learned cues can jointly trigger departure.

### 6.2 Migration as a state sequence

A migration state machine may include preparation, departure decision, route initiation, travel, stopover, refueling/recovery, barrier negotiation, arrival, settlement/reproduction and return/onward migration. Each transition has conditions and failure probabilities. Stopovers can be critical feeding, molt, rest, social or orientation locations, not merely pauses.

Route choice should account for cumulative energy and risk, not just geometric distance. Migrants balance fuel accumulation against the risk and opportunity cost of remaining at a site. Wind can reduce cost in one direction while increasing drift or complicating navigation.

### 6.3 Barriers and functional connectivity

A corridor is useful only if organisms use it and it supports successful movement between suitable habitats. Structural connectivity (map-based proximity) differs from functional connectivity (organism-specific movement). A 2025 review emphasizes movement connectivity as foundational for ecological function and persistence [13]. A 2024 review describes more realistic connectivity models incorporating behavior, directional movement, population parameters and climate change [14]. A 2025 field study tested corridor use with high-resolution tracking and translocation rather than relying only on land-cover assumptions [15].

Route cost should include slope, substrate, vegetation, water, predator exposure, weather, resources, sensory cue availability, barriers and destination capacity. Climate change can make a route physically traversable but ecologically unprofitable when migration timing no longer matches resource phenology.

## 7. Home ranges, territoriality and spacing

Home range is the area an animal uses; territory is an area actively defended or controlled. Home ranges can overlap, and territories may be defended only during breeding or around a specific resource. Neither should be a simple circular radius.

Territorial defense has costs: patrol time, aggression, injury, missed feeding and energetic expenditure. Benefits depend on resource density, renewal, monopolizability, intruder pressure and defense capacity. A resource-rich patch may be too diffuse to defend profitably.

Boundaries can be communicated through scent marks, vocalizations, visual displays, scraping or patrol. Signals differ in persistence and transmission: rain redistributes scent, wind masks calls and vegetation blocks sight. Existing acoustics can support vocal signaling; scent persistence needs a separate material/decay abstraction.

Spacing can arise without explicit combat through aggression, displacement, social hierarchy, monopolization or disease avoidance. Distinguish attraction, cohesion, avoidance and active defense.

## 8. Collective movement, leadership and group migration

### 8.1 Local interactions and emergent patterns

Flocking and schooling models often use local rules: separation, alignment, cohesion, goal attraction, obstacle avoidance and threat response. A generic acceleration is:
\[
\mathbf a_i=w_s\mathbf a_{sep}+w_a\mathbf a_{align}+w_c\mathbf a_{cohesion}+w_g\mathbf a_{goal}+w_o\mathbf a_{obstacle}+w_r\mathbf a_{risk}
\]
This is an engineering model, not a literal neural mechanism. Weights depend on species, context and sensory range.

### 8.2 Benefits and costs

Groups can improve predator detection, confuse predators, dilute individual risk, share information and reduce navigation uncertainty. They can also increase competition, disease transmission, conspicuousness, resource depletion and coordination costs. Group size is not universally beneficial.

### 8.3 Dynamic leadership and collective sensing

Leaders may emerge from experience, knowledge, motivation, position or social status. Followers can influence leaders; leadership can rotate; multiple individuals can hold partial route information. A 2025 model distinguishes indifferent, observant and persuadable leaders, demonstrating that leadership is not one fixed parameter [16]. A 2025 synthesis of social animal migrations highlights the need to study social structure and migration together [17].

Individuals sample different parts of the environment; movement and signals transmit partial information. Groups can integrate distributed knowledge but may amplify errors when individuals copy without independent assessment. For simulation, each individual has local observations, social cues carry confidence/source identity, and consensus remains noisy and reversible.

### 8.4 Synchrony and fission-fusion

Collective movement and temporal synchronization share mathematical structures but are not identical. A 2025 review discusses the role of movement-induced mixing in linking collective motion and synchrony [18]. This matters for coordinated calling, mass emergence, breeding and migration. Groups should split and rejoin under predation, storms, narrow passages or resource discovery. Rejoining depends on acoustic/visual contact, social bonds, memory and urgency.

## 9. Ecosystem engineering through movement

### 9.1 Trails and paths

Repeated movement creates trails through trampling, compaction, litter displacement and preferential flow. Trails can reduce travel cost for later individuals, creating positive feedback and stable networks. They can also increase erosion, concentrate runoff and aid predator access.

A bounded trail field can accumulate traffic and decay:
\[
\frac{dT(x)}{dt}=\alpha Traffic(x)-\delta T(x)
\]
Effects may include reduced vegetation, altered compaction, increased local movement preference and changed runoff. The sign and magnitude depend on substrate and climate.

### 9.2 Burrows and tunnels

Burrowing changes porosity, bulk density, aggregation, aeration, drainage, infiltration and sediment redistribution. Burrows create refuges and microclimates and alter plant recruitment and microbial activity. A 2026 Earth-Science Reviews synthesis notes that burrowing fauna remain poorly represented in many soil hydro-physical models. It distinguishes surface transport, soil mixing, infiltration and structural change, and highlights inconsistent measurements and underrepresented collapse/mound processes [19].

This is a valuable Seedrift opportunity but requires caution: burrowing effects can be beneficial, neutral or erosive depending on soil texture, slope, rainfall and architecture. Do not apply a universal soil-improvement modifier.

### 9.3 Caches, nests, dams and nutrient transport

Animals move materials. Food caches redistribute seeds and nutrients; nests concentrate organic matter; dams alter water retention and sediment; midden sites create nutrient hotspots. Structures can outlast their builders. Animals mix soil and sediments, transport organic matter vertically/horizontally and connect nutrient pools. These effects influence decomposition, oxygen availability, microbial metabolism and plant growth.

Movement networks also alter predator-prey encounters, pollination, seed dispersal, disease transmission, gene flow, recolonization, nutrient redistribution, fire pathways and hydrology. Movement is therefore a cross-cutting ecosystem process.

## 10. Movement under environmental stress

Heat and cold affect muscle performance, endurance, activity windows, refuge selection and migration timing. Heat may shift activity to night and shorten bouts; cold may increase energetic demand or reduce activity. Water availability constrains routes and creates congregation points.

Wind changes flight cost, odor transport, acoustic propagation, propagule drift and surface-water movement. Strong wind may assist a migrant in one direction while increasing drift. Rain changes scent persistence, visibility, traction, water availability and burrow flooding. Seedrift's regional atmosphere can provide wind/weather states but not fine-scale gusts or turbulent plumes.

Oxygen partial pressure and toxic gases can reduce endurance, alter route choice and increase refuge seeking. Species need distinct tolerances and metabolic strategies. Player survival systems are not automatically creature physiology.

Fire, flood, eruption, landslide, drought and abrupt habitat change can cause escape, displacement, range shifts or mortality. Responses depend on speed, sensory capacity, life stage, refuge and connectivity. A fleeing animal can encounter a second hazard; disturbances should propagate through spatial networks rather than teleport populations to safety.

## 11. Proposed Seedrift architecture

The following is proposed, not currently implemented.

### 11.1 Data profiles

**MovementEcologyProfile:** locomotor modes/transitions, speed, acceleration, turning, endurance, energetic coefficients, substrate/medium preferences, activity and rest.

**NavigationProfile:** sensory channels, range/uncertainty, compass/orientation, path-integration drift, landmarks, route learning and cue-conflict behavior.

**ForagingProfile:** diet/nutrient targets, patch depletion/renewal, handling, assimilation, search strategy, risk sensitivity and central-place constraints.

**MigrationProfile:** migration class, triggers, departure windows, seasonal destinations, stopovers, route fidelity, social learning, fuel and survival constraints.

**SpatialMemoryProfile:** memory channels, decay, spatial resolution, confidence, learning rate and failure rules.

**SocialMovementProfile:** group membership, cohesion/separation, alignment, information transfer, leadership, fission-fusion and threat response.

**TerritorialProfile:** home-range preference, defended resources, signals, patrol costs, intrusion response and seasonal variation.

**EcosystemEngineeringProfile:** trail formation, burrow excavation/collapse, cache/nest deposition, soil mixing, sediment and nutrient transport.

### 11.2 Runtime responsibilities

1. Intent scheduler selects behavior from needs and events.
2. Candidate destination generator proposes food, refuge, water, nest, route or social targets.
3. Cost/risk estimator estimates time, energy, hazard and uncertainty.
4. Route planner selects a coarse route through a regional graph.
5. Local locomotion controller executes movement and obstacle avoidance.
6. Sensory system generates noisy observations.
7. Memory service records familiarity, successes, failures and routes.
8. Group coordinator updates social influence.
9. Ecological consequence queue batches trails, caches, burrows, dispersal and nutrient transport.
10. Regional reconciliation advances dormant populations without live actor nodes.

This separation avoids entangling AI decisions with physics callbacks and permits distant ecological movement without a Node3D for every animal.

### 11.3 Route graph and resistance

Represent the world as habitat nodes and traversable edges. Each edge has:
\[
C_e=\alpha_t T_e+\alpha_E E_e+\alpha_R R_e+\alpha_U U_e
\]
Travel time, energy, risk and uncertainty remain separate. Coefficients vary by individual state and species. Update edges when fire, flooding, vegetation, snow, burrowing or other changes alter passability.

Use local steering for nearby movement and region-graph planning for migration. Do not run global pathfinding for every creature every frame.

### 11.4 Multi-fidelity tiers

- **Tier 0 — population flux:** regional counts and migration/dispersal estimates; no individual trajectories.
- **Tier 1 — representative agents:** a few abstract individuals with state, goals, energy, route and memory summaries.
- **Tier 2 — dormant individuals:** persistent identity and physiology, coarse movement/foraging/social updates; no live node required.
- **Tier 3 — active actors:** local sensory processing, animation, collision, navigation and detailed interactions near the player.

Transitions preserve identity, state, position, route progress, memory summaries and ecological consequences. Visual LOD remains separate from simulation fidelity and physics residency.

### 11.5 Bounded scheduling and persistence

Use fixed-step regional updates, event queues and deterministic budgets. Bound route replans, social-neighbor checks, memory cells, trail/burrow events and candidate evaluations. Use stable seeds derived from world seed, individual ID, region ID and simulation step. Avoid random behavior dependent on actor processing order.

Persist current movement state/goal, regional position, route progress, energy/fatigue, migration phase, memory summaries, group identifiers, territory summaries and pending engineering events. Do not persist huge per-frame trajectories; use compressed route history, visit-frequency maps or significant events. Save/load must not alter a migration decision.

## 12. Integration with existing Seedrift systems

**RegionSimulation:** natural home for slow movement ecology, dormant fauna, migration and population flux. Extend only through bounded deterministic transitions.

**CreatureSimulationManager:** keep movement intent separate from actor residency. A creature can be dormant yet continue coarse route progress. Existing coupling of AI and movement in physics callbacks means future work should separate decision updates from physics execution first.

**Acoustics:** use bounded sound events as uncertain evidence for calls, predators, prey and cohesion. Hearing should provide noisy bearing/range, not omniscient coordinates.

**Atmosphere/weather:** wind affects odor, sound, flight cost and thermal exposure; rain affects scent, visibility, traction, water and burrows. Regional atmosphere does not resolve local plumes.

**Terrain/collision/navigation:** use stable coarse collision and region graph for long-range movement; detailed collision only for nearby active actors. Visual terrain LOD should not continuously rebuild ecological routes.

**Hydrology/soil:** trail compaction, burrow infiltration, dams, caches and sediment movement feed existing systems as aggregated fluxes. Avoid double-counting infiltration.

**Life history/evolution:** movement depends on age, reproduction, dispersal, dormancy, senescence and social strategy. Movement changes gene flow, mate encounters, resource access, survival and selection. Reference shared traits rather than duplicating them.

## 13. Calibration, validation and scientific limits

Calibration targets include speed distributions by gait/substrate, relative transport cost, home-range area/overlap, patch residence/intake, route fidelity, path tortuosity, migration timing, stopover duration, group cohesion/fission, dispersal kernels, trail density, burrow density and soil effects. Use distributions and ranges, not one canonical value.

Validation questions:
- Does movement cost rise plausibly with load, slope, substrate and speed?
- Do reserves constrain travel and recovery?
- Do animals prefer profitable patches without always selecting the global optimum?
- Does memory improve routes while sometimes causing outdated-route errors?
- Do migrations depend on stopovers, weather and physiological reserves?
- Can groups split and rejoin under disturbance?
- Does corridor use depend on species-specific capacity and cues?
- Do trails and burrows have context-dependent effects?
- Do population movement flows follow from individual rules?

Magnetoreception mechanisms remain unsettled; cognitive maps vary among taxa and tasks; collective behavior is not reducible to one universal rule; MVT assumptions may fail; burrowing effects are context-dependent and empirical parameterization inconsistent. Represent uncertainty and lineage-specific capabilities rather than contested hypotheses as facts.

## 14. Recommended future implementation order

1. Define movement profiles and separate intent from execution.
2. Add energy-aware locomotion for a small representative set of species.
3. Add resource patches, depletion/renewal, handling and risk.
4. Add route familiarity and memory before advanced cognitive maps.
5. Add a coarse regional route graph with barriers and stopovers.
6. Add a migration state machine for one well-defined species.
7. Add group cohesion, then leadership and information sharing.
8. Add territoriality after home-range movement is credible.
9. Add trails, burrows, caches and nutrient transport as aggregated ecological fluxes.
10. Calibrate determinism, save/load continuity, budgets and cross-system coupling.

This is a dependency order for possible future implementation, not an instruction to implement now.

## 15. Research-derived design principles

1. Movement is an organism-environment feedback, not merely steering.
2. Keep internal state, motion capacity, navigation and environment distinct.
3. Separate intent, route choice, execution, sensing, memory and ecological consequences.
4. Keep energy cost and travel time separate.
5. Treat patches as dynamic and multidimensional.
6. Apply optimal-foraging models conditionally.
7. Make sensory cues noisy, species-specific and context-dependent.
8. Let path integration drift and landmarks correct it.
9. Treat memory as time-dependent familiarity with confidence and failure.
10. Distinguish migration, nomadism, dispersal and range shift.
11. Model stopovers as resources and physiological necessities.
12. Distinguish structural from functional connectivity.
13. Let leadership emerge or vary.
14. Allow groups to split, merge and lose information.
15. Model territorial defense as a cost-benefit strategy.
16. Let trails and burrows alter environmental states through bounded fluxes.
17. Keep regional movement independent of active actor nodes.
18. Preserve identity and state across fidelity transitions.
19. Allow environmental change to invalidate routes and memories.
20. Track evidence strength for contested mechanisms.

## 16. Sources

[1] *Understanding and predicting animal movements and distributions in the Anthropocene* (2025), Journal of Animal Ecology. https://doi.org/10.1111/1365-2656.70040

[2] Pontzer, H. (2025). *The energetics of movement, from exercise to ecology and evolution*. Journal of Experimental Biology. https://doi.org/10.1242/jeb.247988

[3] *Biomechanics and energetics of swimming* (2025), Fish Physiology, vol. 41. https://doi.org/10.1016/bs.fp.2025.06.003

[4] Houston, A. I., Fayet, A. & McNamara, J. M. (2026). *Optimal diving: patch quality, depth, and marginal value*. Behavioral Ecology. https://doi.org/10.1093/beheco/araf141

[5] *Map and compass navigation: the mechanism and ontogeny of animal maps* (2025), Animal Behaviour. https://doi.org/10.1016/j.anbehav.2025.123272

[6] Mao, D. & Gu, Y. (2025). *Multisensory coding of self-motion and its contribution to navigation*. Nature Reviews Neuroscience. https://doi.org/10.1038/s41583-025-00970-x

[7] Lohmann, K. J. et al. (2026). *Magnetoreception, flexible use of cues and low-information navigation in animals*. Journal of Experimental Biology. https://doi.org/10.1242/jeb.252932

[8] *Magnetosensation: the unsolved mystery* (2026), Physiological Reviews. https://doi.org/10.1152/physrev.00032.2025

[9] Panagopoulos, D. J., Karabarbounis, A. & Chrousos, G. P. (2024). *Biophysical mechanism of animal magnetoreception, orientation and navigation*. Scientific Reports. https://doi.org/10.1038/s41598-024-77883-9

[10] Kim, D. et al. (2024). *Identifying signals of memory from observations of animal movements*. Movement Ecology. https://doi.org/10.1186/s40462-024-00510-9

[11] Neupane, S., Fiete, I. & Jazayeri, M. (2024). *Mental navigation in the primate entorhinal cortex*. Nature. https://doi.org/10.1038/s41586-024-07557-z

[12] *Origin stories: how does learned migratory behaviour arise in populations?* (2024/2025), Biological Reviews. https://doi.org/10.1111/brv.13171

[13] Brodie, J. F. et al. (2025). *A well-connected Earth: The science and conservation of organismal movement*. Review. https://www.fs.usda.gov/rm/pubs_journals/2025/rmrs_2025_brodie_j001.pdf

[14] *Advances and challenges in ecological connectivity science* (2024), Ecology and Evolution. https://doi.org/10.1002/ece3.70231

[15] *Field margins as ecological corridors: Uncovering connectivity in agricultural landscapes using high-resolution tracking data and translocation experiments* (2025), Journal of Applied Ecology. https://doi.org/10.1111/1365-2664.70120

[16] Bernardi, S. & Painter, K. J. (2025). *The Impact of Different Degrees of Leadership on Collective Navigation in Follower-Leader Systems*. Bulletin of Mathematical Biology. https://doi.org/10.1007/s11538-025-01435-z

[17] Bontekoe, I. D. et al. (2025). *The study of social animal migrations: a synthesis of the past and guidelines for future research*. Proceedings of the Royal Society B. https://doi.org/10.1098/rspb.2024.2726

[18] Guy, A. (2025). *On the integration of collective motion and temporal synchrony in animal collectives*. Movement Ecology. https://doi.org/10.1186/s40462-025-00573-2

[19] *The inclusion of burrowing animals in soil hydro-physical equations and models: A review* (2026), Earth-Science Reviews, vol. 281. https://doi.org/10.1016/j.earscirev.2026.105591

[20] *On aims and methods of collective animal behaviour* (2024), Animal Behaviour. https://doi.org/10.1016/j.anbehav.2024.01.024

[21] *Research advances on spatial memory on animal movement* (2024), Acta Theriologica Sinica. https://doi.org/10.16829/j.slxb.150787

---
**Project boundary:** Research and proposed architecture only. No gameplay scripts, scenes, resources, tests, parser checks, audits, pull requests, merges or main-branch changes were made.
