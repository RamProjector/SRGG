# Seedrift: Collective Intelligence, Distributed Computation, Self-Organization and Emergent Ecosystem Decision-Making

**Research date:** 2026-12-02  
**Repository branch:** `feature/biome-ground-cover-instancing`  
**Scope:** research and architecture synthesis only. No gameplay implementation is included or implied.

## Executive synthesis

This research extends Seedrift's movement ecology and information ecology work into the mechanisms by which many limited agents produce coordinated, adaptive group behavior. The central subject is not simply "swarming". It is the emergence of functional group-level behavior from local sensing, interaction, feedback, memory, physical constraints and environmental coupling.

Collective intelligence should be treated as a family of mechanisms rather than a magical property granted to a group. A group may outperform isolated individuals because it pools independent information, distributes specialized competence, amplifies useful discoveries, filters noise, divides tasks, creates persistent environmental traces, or changes its own interaction topology. These mechanisms have different requirements and failure modes. A large group can also perform worse than its members: social copying can correlate errors, dominant individuals can suppress alternatives, congestion can degrade sensing, and positive feedback can lock the group into a poor choice.

The most useful design principle for Seedrift is **mechanism-first emergence**. Model a small set of interpretable local rules and state variables, then allow group patterns to emerge where their physical and ecological preconditions exist. Do not assign every species a universal intelligence score or assume that every collective is a centralized superorganism. Ant colonies, fish schools, bird flocks, microbial biofilms, fungal networks, herds, and aggregations of independent animals are structurally different systems.

Recent work emphasizes that collective behavior can combine robustness to noise with sensitivity to salient signals through redundancy, distributed processing, feedback and nonlinear amplification. Collective sensing and decision-making depend on who senses what, where they are located, how information propagates, and how individuals update their behavior. These are measurable mechanisms, not proof that every group possesses a unified mind. [Couzin 2025](https://www.nature.com/articles/s41467-025-65814-9); [Chase & Peleg 2025](https://www.annualreviews.org/content/journals/10.1146/annurev-biophys-061824-110733).

The research integrates:
1. Definitions and evidence standards for collective intelligence.
2. Distributed computation, local rules and emergent order.
3. Consensus, recruitment, inhibition and decision thresholds.
4. Collective sensing, signal detection and spatial information pooling.
5. Swarm motion, alignment, cohesion, separation and phase transitions.
6. Division of labor, task allocation and flexible specialization.
7. Cooperation, public goods, free-riding and conflict resolution.
8. Collective memory, stigmergy, environmental computation and construction.
9. Biological computation across cells, tissues, colonies and ecosystems.
10. Failure modes, cascades, misinformation, fragmentation and collapse.
11. Quantitative model families and their assumptions.
12. Seedrift architecture, integration boundaries, performance tiers and evidence safeguards.

## 1. What counts as collective intelligence?

### 1.1 Operational definition

For simulation purposes, define collective intelligence as a measurable improvement in a group's ability to solve a specified task, relative to an explicit baseline, arising from interactions among members or from the group's structure.

A task must be named. Examples include:
- Finding a resource patch under incomplete information.
- Detecting a predator before any single member has sufficient evidence.
- Selecting a nest site from competing alternatives.
- Moving through a changing landscape while preserving group cohesion.
- Maintaining a distributed food supply under fluctuating local availability.
- Constructing or repairing a shared nest, dam, mound or shelter.
- Coordinating reproduction, brood care or migration.
- Maintaining a microbial metabolic pathway under spatially heterogeneous conditions.

A group is not automatically intelligent because it is large, synchronized, visually complex, or difficult to predict. Group performance must be compared against suitable controls: isolated members, a non-interacting group, a group with randomized interactions, or a centralized idealized controller. The appropriate baseline depends on the claim.

### 1.2 Distinguish different sources of group performance

**Pool of competence:** the group contains members with different skills or knowledge, and the best-equipped member solves the task. This is not necessarily emergent computation.

**Wisdom of crowds:** independent estimates are aggregated. Accuracy may improve when errors are not strongly correlated and the aggregation rule is suitable.

**Social amplification:** discovery by one individual recruits others, increasing the probability that a useful option is explored or exploited.

**Distributed consensus:** individuals influence one another through local interactions until the group settles on an option or coordinated action.

**Collective sensing:** multiple agents sample different locations or times, and their information is integrated.

**Division of labor:** members perform complementary tasks, increasing throughput or reliability.

**Stigmergic coordination:** individuals modify the environment, and those modifications guide subsequent behavior without requiring direct communication.

**Collective construction:** local actions combine into a structure with functions that no single individual could produce alone.

**Multilevel biological computation:** interacting components at one organizational scale collectively regulate a higher-level process. This may occur in cell assemblies, tissues, organisms, colonies and ecosystems, but the mechanisms and meanings of "intelligence" differ across scales.

These categories can coexist. A colony might use individual specialists, recruitment signals, environmental trails and distributed construction in the same task. The model should preserve their distinct causal pathways rather than collapse them into one collective-intelligence variable.

### 1.3 A task-specific performance measure

Let task performance be (J(G)), where (G) is a group with a specified interaction structure. Define a baseline (J(B)). A simple relative gain is:

[
Delta_J = \frac{J(G)-J(B)}{\max(|J(B)|,\epsilon)}
]

For tasks where lower is better—such as search time, energy expenditure, error rate or mortality—reverse the sign or define a cost reduction explicitly. Report multiple outcomes where necessary: accuracy, latency, energy, robustness, fairness, recovery time and external ecological cost.

A group that finds food quickly but exhausts the patch, increases predation risk, or excludes dependent members is not unambiguously performing better. Task success must include ecological consequences and the time horizon of interest.

## 2. Local interactions and emergence

### 2.1 Minimal ingredients

A useful self-organizing model usually includes:
- Many agents with bounded sensing and action.
- Local or spatially limited interactions.
- A state that changes through time.
- Feedback between behavior and environment.
- Heterogeneity or noise.
- Constraints on energy, space, speed or resources.
- A mechanism that preserves or updates information.

No central controller is required. However, absence of a central controller does not mean absence of structure, hierarchy, leaders, specialized roles or strong asymmetries.

A generic agent update can be expressed as:

[
x_i(t+\Delta t)=F_i(x_i,\mathcal{N}_i,E_i,M_i,R_i,\eta_i)
]

where (x_i) is internal state, (mathcal{N}_i) is the perceived neighborhood, (E_i) is local environment, (M_i) is memory, (R_i) is resource/energy state and (eta_i) represents bounded stochasticity. The interaction neighborhood need not be a fixed-radius circle: it may be based on visibility, contact, sound, chemical concentration, social relationship or topological nearest neighbors.

The group state is an aggregate, not necessarily an independent entity:

[
X_G = \mathcal{A}(x_1, x_2,\ldots,x_N,\mathcal{E},\mathcal{G})
]

where (mathcal{E}) represents environmental traces and (mathcal{G}) the interaction graph. A group-level variable is useful only if its definition and update can be traced back to individual and environmental mechanisms.

### 2.2 Positive and negative feedback

Positive feedback amplifies deviations. Recruitment to a food source, alignment with neighbors, or repeated deposition of a chemical trail can turn a small initial difference into a dominant group pattern.

Negative feedback limits amplification. Trail evaporation, recruitment inhibition, satiation, repulsion, crowding, resource depletion and active switching prevent indefinite runaway.

Robust collective behavior often depends on both. A purely positive-feedback system can lock onto noise or overshoot. A purely negative-feedback system can suppress useful coordination and remain indecisive.

A generic environmental trace field (c(x,t)) can be modeled as:

[
\frac{\partial c}{\partial t}=D\nabla^2c-\mathbf{u}\cdot\nabla c-\lambda c+S(x,t)
]

where (D) is effective diffusion, (mathbf{u}) advection, (lambda) decay and (S) deposition or production. Agent movement may depend on the gradient (
abla c), but response should be saturating and bounded. For a game-scale model, the field may be represented by coarse regional cells or sparse trail segments rather than a continuous high-resolution grid.

### 2.3 Pattern is not proof of adaptation

A pattern can emerge from physical constraints without improving survival or reproduction. A simulation may produce attractive flocking, branching trails or synchronized oscillation that has no adaptive function. To claim functional collective behavior, compare the pattern's outcome to a counterfactual: remove alignment, randomize signals, remove environmental memory, or break a subset of interaction edges.

The system should distinguish:
- Emergent pattern: a group-level regularity.
- Functional effect: a measurable change in task outcome.
- Adaptive explanation: a plausible evolutionary process favoring the mechanism.
- Evolutionary history: evidence or modeled history that could have produced the mechanism.

These are not interchangeable.

## 3. Collective decision-making

### 3.1 Recruitment and evidence accumulation

A discovered option can recruit additional individuals. Recruitment strength may depend on source quality, distance, signal reliability, individual state and competing options.

A simple option support model is:

[
\frac{dA_k}{dt}=r_k A_k\left(1-\frac{A_k}{K}\right)-\sum_{j\ne k}\gamma_{kj}A_kA_j+I_k(t)-\mu_k A_k
]

Here (A_k) is support for option (k), (r_k) recruitment/amplification, (K) a capacity, (gamma_{kj}) cross-inhibition, (I_k) independent discovery and (mu_k) abandonment or signal decay. This is a conceptual population-level reduction; a detailed agent model would update individual beliefs and contacts.

The important features are not the exact equation but the mechanisms:
- Evidence can accumulate.
- Competing alternatives can inhibit each other.
- Individuals can remain uncommitted.
- New evidence can reverse a provisional decision.
- Recruitment can be biased by network position.
- A decision threshold can trade speed against accuracy.

### 3.2 Consensus versus accuracy

Consensus is agreement; accuracy is correspondence with the best available option. A group can reach consensus quickly and be wrong.

Thresholds create a speed–accuracy trade-off. Low thresholds produce rapid commitment but are vulnerable to weak signals. High thresholds improve confidence but may delay action until the opportunity has passed. A useful system supports task-dependent thresholds, not one universal consensus constant.

In Seedrift, a fleeing herd may need a low-latency threshold for immediate danger. Choosing a seasonal migration route can tolerate slower evidence gathering. Nest-site selection may require a quorum and repeated sampling.

### 3.3 Inhibition and dissent

Negative feedback is not merely an optimization trick. It can be a biologically plausible mechanism for preventing over-recruitment to inferior options. In honeybee nest-site selection, stop signals can reduce recruitment to less-favored sites. In mobile groups, competing preferences can also be resolved indirectly through spatial sorting and social influence. [Couzin 2025](https://www.nature.com/articles/s41467-025-65814-9).

Preserve dissent long enough for new evidence to arrive. If every minority opinion is immediately erased, the group becomes brittle and vulnerable to early errors. Model dissent as a transient distribution of preferences, not necessarily as a permanent faction.

### 3.4 Quorum and distributed thresholds

A quorum is a threshold in support, density, signal concentration or repeated evidence. It is not synonymous with a fixed number of members. A chemical quorum-sensing system uses local signal concentration as a proxy for population state, and that proxy can be distorted by diffusion, flow, degradation and geometry. Animal groups may use repeated recruitment, local interaction rates or social consensus rather than a literal count.

A quorum model should specify:
- What is measured.
- Where it is measured.
- How rapidly it changes.
- Whether signals persist.
- How local the threshold is.
- Whether members can disagree or leave.
- Whether the threshold is adaptive or fixed.

## 4. Collective sensing and information pooling

### 4.1 Spatially distributed sampling

Individuals experience different parts of the environment. A group can detect a predator, food source, weather change or navigational cue earlier than any single member if observations are distributed and integrated.

For independent observations with variances (sigma_i^2), an ideal weighted estimate has weights proportional to (1/\sigma_i^2). In real groups, errors are often correlated due to shared sensory limitations, common environmental noise or social copying. The gain from adding members therefore diminishes when observations are redundant.

A practical model should include:
- Individual sensor range and reliability.
- Occlusion and environmental noise.
- Correlation between nearby observations.
- Delay in signal transmission.
- Member attention and vigilance state.
- False-positive and false-negative costs.
- Whether a signal is independently verified.

### 4.2 Correlated errors and social copying

Copying an informed individual can be efficient, but it reduces independence. If all members follow one early observer, the group may act as though it has many observations while actually relying on one.

A group information model should track provenance classes: direct observation, social report, environmental trace, memory and inferred state. A report copied through several members should not be counted as several independent confirmations.

A lightweight representation can store confidence, age, source category and correlation group rather than full belief histories. This preserves the key statistical property without requiring an expensive cognitive simulation.

### 4.3 Spatial position and network structure

Who is connected to whom changes information flow. Central individuals can accelerate propagation, but they can also become single points of failure. Peripheral observers may detect novel information that central members have not encountered. Redundant paths improve resilience but can create echo chambers if the network is segregated.

The 2025 review of animal-group sensing and decision-making emphasizes the importance of individual knowledge, spatial position, information propagation and temporal dynamics. [Chase & Peleg 2025](https://www.annualreviews.org/content/journals/10.1146/annurev-biophys-061824-110733).

## 5. Collective motion as a physical computation

### 5.1 Interaction rules

A common self-driven particle abstraction separates:
- Separation: avoid collision or excessive proximity.
- Alignment: match local direction or velocity.
- Cohesion: remain near the group.
- Goal attraction: move toward a destination or resource.
- Environmental response: avoid hazards and follow terrain or flow.
- Social response: react to alarm, leadership or neighbor state.

A generic desired velocity is:

[
\mathbf{v}_i^*=w_s\mathbf{v}_{sep}+w_a\mathbf{v}_{align}+w_c\mathbf{v}_{cohesion}+w_g\mathbf{v}_{goal}+w_e\mathbf{v}_{environment}
]

The result must be clamped by species-specific acceleration, speed, turning rate, energy and locomotor constraints. Weights should depend on state and context; fixed weights can produce implausible universal flocking.

### 5.2 Metric and topological neighborhoods

A metric interaction rule uses all neighbors within a physical radius. A topological rule uses a limited number of nearest or most visible neighbors. These produce different behavior under density changes and occlusion. A topological neighborhood can preserve coordination as group density changes, whereas a fixed metric radius may suddenly include too many or too few neighbors.

The simulation should not assume that one neighborhood definition fits all taxa. Visual predators, tactile aggregations, acoustic groups and chemically interacting microbes have different interaction graphs.

### 5.3 Physical phase changes

Collective systems can change state as density, noise, speed or interaction strength changes. A dispersed set of agents may become a coherent moving cluster, a milling group, a jammed aggregate or a fragmented set of subgroups. These transitions are not merely cosmetic; they affect collision risk, sensing, predation, transport and access to resources.

The 2025 motile active matter roadmap emphasizes that living active systems consume energy continuously and are generally out of equilibrium; interactions can be non-additive and non-reciprocal. [Gompper et al. 2025](https://pmc.ncbi.nlm.nih.gov/articles/PMC11836640/). A Seedrift model should therefore avoid treating animal groups as passive particles relaxing toward equilibrium.

### 5.4 Avoiding the perfect flock

Real groups have imperfect sensing, delays, heterogeneous speeds, injuries, fatigue, variable motivation and environmental barriers. These produce lag, waves, temporary fragmentation and rejoining. Such imperfections are important sources of behavior, not merely defects to eliminate.

For Seedrift, group motion should be a bounded overlay on existing individual locomotion and route planning. The group model supplies desired heading, cohesion and coordination signals; each creature still obeys its own movement capabilities, terrain collision and local hazard avoidance.

## 6. Division of labor and task allocation

### 6.1 Flexible roles

Task allocation can emerge from response thresholds, individual condition, experience, age, body morphology, proximity, social context or resource availability. A role need not be a permanent class. Flexible allocation allows the group to respond when members become unavailable or task demand changes.

A response-threshold abstraction assigns each individual a threshold (	heta_i) for a task stimulus (s). The probability of engaging may be:

[
P_i(engage)=\frac{1}{1+e^{-\beta_i(s-\theta_i)}}
]

Thresholds may change with experience, fatigue, energy reserves, reproductive stage or recent task history. This is more expressive than assigning a fixed worker type, while still computationally inexpensive.

### 6.2 Task demand and queueing

Task allocation can be framed as a set of demands with service rates. For example: brood care, foraging, nest repair, defense and waste removal. If task arrival rate exceeds service capacity, backlog grows and the colony becomes vulnerable.

A simplified queue evolves as:

[
Q_k(t+\Delta t)=\max(0,Q_k(t)+D_k(t)-S_k(t))
]

where (Q_k) is backlog, (D_k) new demand and (S_k) completed service. This can model maintenance debt or unmet care without simulating every action continuously.

### 6.3 Specialization costs

Specialization can increase efficiency but creates dependencies and vulnerabilities. A group with narrow specialists may fail if a key role is lost. Generalists can provide redundancy at lower peak efficiency. A resilient colony may maintain reserve capacity or switch tasks under stress.

The model should track role capacity, role demand, switching cost and recovery time—not merely the number of workers in each role.

## 7. Cooperation, conflict and public goods

### 7.1 Cooperation is conditional

Cooperation can be favored when benefits are relatedness-weighted, reciprocal, spatially structured, partner-controlled, reputation-mediated or necessary for shared reproduction. But these mechanisms differ across organisms. Avoid applying human-like moral motives to nonhuman agents.

A generic cooperative interaction payoff may be represented as:

[
\Pi_i=B_i(C_{neighbors})-C_i(a_i)+R_i
]

where benefits depend on neighbors' contributions, costs depend on the individual's action, and (R_i) represents relatedness or partner-contingent return where biologically appropriate. This is a conceptual accounting device, not a universal biological law.

### 7.2 Public goods and cheating

A public good benefits multiple members while individual contributions may be costly. Producers and non-producers can coexist. Cheating can spread if it gains short-term advantage, but overexploitation can collapse the shared resource and harm all members.

For microbial systems, public goods may include extracellular enzymes, siderophores, protective matrix and shared metabolites. Spatial structure changes who receives benefits and can stabilize local cooperation. The 2025 mathematical review of quorum sensing highlights the importance of modeling signaling and community dynamics from individual cells to population scales. [From single cells to communities 2025](https://www.sciencedirect.com/science/article/pii/S2001037025003903).

### 7.3 Conflict suppression and policing

Some collectives limit internal conflict through reproductive control, aggression, policing, task regulation or partner choice. These are costly and can fail. Seedrift should model only the mechanisms supported by the species' ecology and social organization.

### 7.4 Cooperation–competition continuum

A group may cooperate internally while competing externally. Individuals can also compete over food, mates, rank or access to shelter while jointly avoiding predators. The model should allow simultaneous cooperative and competitive edges rather than assigning each species a single sociality label.

## 8. Stigmergy and environmental computation

### 8.1 Environment as shared memory

Stigmergy occurs when an action modifies the environment and that modification influences subsequent actions. Examples include trails, nest construction, excavation, vegetation cutting, scent marking, cached resources and microbial matrix.

The environment becomes an external memory medium:
- A trail records past successful movement.
- A nest records construction history and current structural state.
- A burrow network records repeated excavation and use.
- A cache records stored resources and retrieval opportunities.
- A microbial matrix changes diffusion, adhesion and protection.
- A dam or mound changes water flow and local habitat.

The trace need not encode a symbolic message. Its physical presence changes the future probability of actions.

### 8.2 Persistence, decay and competition

An environmental memory should have production, transport, decay, saturation and removal rules. A trail that never fades can become permanently misleading. A structure that is never maintained should degrade. A cache can be stolen, spoiled or forgotten. A burrow can collapse or flood.

A generic trace update is:

[
T_{t+1}=\operatorname{clamp}(T_t+P_t-D_t-R_t,0,T_{max})
]

where (P) is deposition, (D) natural decay and (R) removal by disturbance, consumption or maintenance failure.

### 8.3 Construction as distributed computation

A colony's nest can encode ventilation, temperature buffering, drainage, defense and brood placement. The architecture emerges through local construction decisions and feedback from the evolving structure. The structure is therefore both an outcome and an input to future behavior.

This provides a strong Seedrift design opportunity: ecosystem engineers can create persistent changes that affect hydrology, soil, acoustics, microclimate and habitat suitability. Those effects should be computed from structure geometry and material properties, not assigned as arbitrary global buffs.

## 9. Biological computation across scales

### 9.1 Cells, tissues and organisms

Biological systems process information through receptor networks, biochemical reactions, gene regulation, membrane potentials, mechanical forces and feedback. Collective behavior can arise from the interactions of components that have limited local information.

A 2024 perspective proposes collective intelligence as a cross-scale framework for studying problem-solving in biological systems from molecular and cellular assemblies to organisms and swarms. It is a useful conceptual bridge, but broad terminology should not erase differences in mechanism or evidence. [McMillen & Levin 2024](https://www.nature.com/articles/s42003-024-06037-4).

### 9.2 Microbial communities

Microbes coordinate through diffusible signals, contact-dependent systems, metabolic exchange, spatial gradients and biofilm structure. Quorum sensing is only one mechanism. Population density is inferred through local signal accumulation, which depends on transport and degradation. A well-mixed assumption can fail in structured habitats.

Spatially distributed bacterial colonies have also been engineered to implement simple digital logic using diffusible signals. This demonstrates that spatial chemical communication can support computation under designed conditions; it does not imply that natural microbial communities execute arbitrary digital programs. [Emergent digital bio-computation 2024](https://www.nature.com/articles/s41467-024-49264-3).

### 9.3 Ecosystems as coupled networks

Ecosystems contain interacting networks of organisms, resources, materials and signals. The system can exhibit feedback, memory, resilience and regime shifts without possessing a single decision-making center.

It is more rigorous to describe ecosystem-level information processing as distributed regulation and feedback unless a specific task, information pathway and performance measure justify the stronger term "collective intelligence".

### 9.4 Self-organization is not goal-directed by default

Self-organization can produce stable patterns without foresight. A reaction-diffusion pattern, flocking cluster or branching colony may emerge because local dynamics reinforce some configurations and suppress others. The resulting pattern may be useful, neutral or harmful.

A 2025 review of self-organizing systems emphasizes the breadth of the concept across physics, biology, ecology, communication networks and engineering. Seedrift should use self-organization as a mechanism description, not as an explanation that replaces causal analysis. [Gershenson 2025](https://www.nature.com/articles/s44260-025-00031-5).

## 10. Failure modes and loss of collective function

### 10.1 Correlated misinformation

A false alarm can spread through social copying. If recipients do not independently verify it, the group can produce a large coordinated response to a nonexistent threat. The cost may include wasted energy, abandoned offspring, injury or missed feeding.

### 10.2 Cascade and lock-in

Positive feedback can amplify an early random choice. A cascade may be useful when the initial signal is reliable, but harmful when evidence is weak. Reversibility, exploration and negative feedback determine whether the system can recover.

### 10.3 Fragmentation and network failure

Loss of bridges between subgroups can prevent information from spreading. Conversely, excessive connectivity can synchronize errors and increase contagion. Robustness is not maximized by simply maximizing network density.

### 10.4 Overcrowding and congestion

At high density, local avoidance, collisions, resource competition and sensory occlusion can overwhelm coordination. Collective motion may transition into milling, jamming or fragmentation. The simulation must distinguish coherent aggregation from harmful crowding.

### 10.5 Specialist loss and role bottlenecks

A colony may have enough total biomass but lack the workers or individuals capable of a critical task. This is a functional bottleneck. Redundant capacity and flexible role switching improve resilience but may incur costs.

### 10.6 Environmental memory becomes misleading

A trail may persist after a resource is exhausted. A burrow may be flooded. A migration route may be blocked. A structure may be damaged by disturbance. Memory should be updated by new evidence and physical degradation.

### 10.7 Regime shifts

A collective can maintain a stable pattern until environmental conditions cross a threshold. The group may then reorganize abruptly, fragment or collapse. Hysteresis means recovery may require conditions to return beyond the original transition point.

### 10.8 The cost of coordination

Communication, aggregation, travel, maintenance and conflict suppression consume energy and time. A group should not coordinate when the expected benefit is smaller than the cost. Small or low-risk tasks may be better solved individually.

## 11. Quantitative model families and their limits

### 11.1 Self-driven particle models

Useful for motion, alignment, cohesion and group shape. They are inexpensive and interpretable but do not automatically model cognition, social learning, task allocation or ecology.

### 11.2 Interaction graphs and consensus dynamics

Represent individuals as nodes and interactions as edges. A simple consensus process is:

[
\dot{z}_i=\sum_j a_{ij}(z_j-z_i)
]

where (a_{ij}) is the interaction weight. This converges under particular connectivity and stability conditions, but the result may not be accurate or adaptive. Directed, time-varying and state-dependent networks require more care.

### 11.3 Excitation–inhibition models

Represent competing alternatives, recruitment and suppression. These are useful for nest choice, route choice or group commitment. They should include independent evidence and the possibility of no decision.

### 11.4 Agent-based task allocation

Represent individual thresholds, task queues, role switching and service rates. This is useful for colonies and social groups but can become expensive if every agent continuously evaluates every task.

### 11.5 Reaction–diffusion and field models

Represent chemical trails, quorum signals, alarm substances and environmental memory. These are appropriate when spatial transport matters. A field model must conserve or account for source, sink, transport and boundary conditions.

### 11.6 Network diffusion and contagion

Represent information or behavior spreading through social links. Distinguish simple contagion, which may transmit after one exposure, from complex contagion, which may require reinforcement from multiple contacts. The distinction affects thresholds, clustering and propagation.

### 11.7 Active matter and hydrodynamic descriptions

At large group sizes, continuum or coarse-grained models may capture density, polarization, flow and collective modes. These are not substitutes for individual interactions at small scales. The 2025 active-matter roadmap stresses the nonequilibrium nature of self-propelled living systems and the role of sensing and adaptive motion. [Gompper et al. 2025](https://pmc.ncbi.nlm.nih.gov/articles/PMC11836640/).

### 11.8 Model selection

Choose the simplest model that preserves the mechanism relevant to the player's observation. A handful of animals may need individual sensory and memory state. A distant herd may need only population size, mean location, heading, cohesion, resource pressure and a few event states. A microbial mat may be represented by regional biomass, chemical fields and interaction coefficients.

## 12. Seedrift integration: what exists and what is proposed

### 12.1 Existing foundations

The project already has relevant but limited foundations:
- Regional deterministic simulation and bounded update scheduling.
- Dormant-fauna state for distant creatures, including coarse physiology and movement.
- Creature scheduling and actor residency controls.
- Acoustic event propagation with bounded queues and obstruction budgets.
- Atmospheric and weather approximations with wind and gas transport.
- Fungal ecology and regional biological state.
- Hydrological and ecological regional state.
- Existing creature movement and AI, with AI and movement still coupled in creature physics processing.

These foundations are useful integration points. They do **not** establish that Seedrift currently implements collective intelligence, swarm consensus, social learning, role allocation, collective memory or ecosystem-level decision-making.

### 12.2 Proposed mechanism layers

**Individual capability layer**
- Sensory channels and reliability.
- Internal energy, hunger, fear, fatigue and reproductive state.
- Memory confidence and evidence provenance.
- Individual movement limits and task competence.

**Interaction layer**
- Perceived neighbors and social relationships.
- Acoustic, visual, chemical, tactile and environmental cues.
- Interaction range, delay, directionality and attention.
- Trust or familiarity only where species behavior justifies it.

**Group process layer**
- Group membership and temporary subgroup identity.
- Collective heading, cohesion, dispersion and activity.
- Candidate options, support, inhibition and quorum state.
- Task demand, role capacity and backlog.
- Group-level confidence and unresolved disagreement.

**Environmental memory layer**
- Trails and scent deposits.
- Nest, burrow, mound and cache state.
- Resource depletion and recovery marks.
- Structural effects on hydrology, microclimate, soil and habitat.
- Decay, disturbance and maintenance.

**Regional ecological consequence layer**
- Changes to resource access and consumption.
- Predation exposure and prey encounter rates.
- Dispersal and migration connectivity.
- Nutrient transport and ecosystem engineering.
- Habitat creation, degradation and succession.

### 12.3 Suggested data contracts

These are proposed conceptual contracts, not existing scripts or committed runtime APIs.

- `CollectiveProfile`: species/group eligibility, typical group-size range, interaction modality, cohesion, fission–fusion tendency, coordination style, evidence reliability and ecological purpose.
- `IndividualSocialState`: current group, social links, familiarity, role threshold, information provenance, contribution history and temporary preference.
- `CollectiveState`: stable identifier, member or population references, centroid, extent, heading, cohesion, polarization, subgroup count, task state, candidate options and last update.
- `CollectiveDecisionState`: option identifiers, independent evidence, social support, inhibition, quorum threshold, confidence, commitment and reconsideration conditions.
- `CollectiveSensingProfile`: sensory channel, range, reliability, false-positive/negative rates, noise sensitivity, latency and environmental attenuation.
- `TaskAllocationState`: task demands, service capacity, response thresholds, active roles, switching cost and backlog.
- `EnvironmentalTraceState`: trace type, location or region, intensity, source, production rate, decay, transport, age, confidence and disturbance sensitivity.
- `CollectiveStructureState`: structure type, geometry or coarse footprint, material, integrity, maintenance demand and environmental effects.
- `CollectiveEcologicalFlux`: resource extraction, waste, nutrient movement, disturbance, habitat modification and energy cost.
- `CollectiveHistoryRecord`: bounded events such as formation, fission, recruitment, route choice, structure completion, failure and recovery.

### 12.4 Group identity and membership

Do not equate a group with a permanent list of actor nodes. Groups can form, split, merge and exchange members. A persistent collective identifier should survive routine member turnover where continuity is meaningful, but should not force unrelated aggregations to share identity.

For distant fauna, store aggregate group state and a bounded member summary rather than individual full-detail agents. On reactivation, reconstruct plausible local individuals from the regional population record while preserving important history such as route familiarity, injuries, role shortages or a recent alarm event.

### 12.5 Determinism and update order

The existing regional simulation uses deterministic fixed-step updates. Collective simulation should preserve this:
1. Advance environmental fields and external hazards for the regional step.
2. Gather bounded individual observations or population summaries.
3. Update evidence and information provenance.
4. Resolve local interaction and social transmission.
5. Update group decisions and task allocation.
6. Produce movement intent and environmental actions.
7. Apply resource, energy and ecological consequences.
8. Persist a compact snapshot.

Use stable sorting by identifiers and deterministic random streams keyed by region, collective and event. Avoid dependence on scene-tree iteration order, node creation order or frame timing.

### 12.6 Avoid duplicate simulation

A creature should not be independently moved by its AI, a group controller and the regional dormant simulator at the same time. Define clear ownership:
- Resident individual actor: detailed movement and local interactions.
- Distant active population: coarse group state and bounded regional movement.
- Dormant biological state: metabolism, reproduction, survival and environmental response at reduced fidelity.
- Reactivation: reconcile aggregate state with individual actor state exactly once.

This is especially important because current creature AI and movement are coupled in `_physics_process`; a future implementation should not assume that disabling one subsystem automatically disables the other.

## 13. Fidelity tiers and scalability

### Tier 0 — no explicit collective model

Independent agents react to local conditions. Appropriate for solitary species and baseline comparisons.

### Tier 1 — local group cohesion

Bounded neighbor sampling, separation, alignment, cohesion and alarm response. Suitable for small visible herds, flocks or schools.

### Tier 2 — distributed decision

Add option support, recruitment, inhibition, evidence provenance and consensus thresholds. Suitable for migration route choice, nest-site choice and shared resource selection.

### Tier 3 — task allocation and social learning

Add role thresholds, task queues, experience and bounded social transmission. Suitable for eusocial insects and strongly cooperative vertebrates where evidence supports it.

### Tier 4 — stigmergy and ecosystem engineering

Add persistent traces, structures, maintenance and physical environmental feedback. Suitable for trail networks, burrows, nests, dams, mounds and microbial mats.

### Tier 5 — multiscale biological computation

Couple microbial, organismal, population and ecosystem feedbacks with explicit timescale separation. This is a research target, not a near-term requirement for a real-time game.

### 13.1 Bounded work budgets

Use:
- Local spatial queries rather than all-pairs comparisons.
- Topological neighbor caps where biologically appropriate.
- Event-driven group updates for distant populations.
- Coarse fields for persistent environmental traces.
- Sparse social graphs with decay and pruning.
- Group-level summaries for large populations.
- Explicit maximum group size and per-region work budgets.
- Deterministic aggregation of dormant and resident populations.

A simulation's visual complexity should not determine its computational cost. The same ecological group can be represented by individual actors nearby and a regional aggregate at distance.

## 14. Interaction with existing Seedrift systems

### Acoustics

Acoustic events can recruit, alarm, coordinate or reveal predator presence. The existing bounded acoustic event queue and ray budget are useful constraints. Do not add unbounded per-creature hearing graphs. Collective interpretation should consume already bounded events or a compact regional signal summary.

### Atmosphere and chemical ecology

Wind, diffusion, humidity and precipitation affect chemical signals and odor trails. Existing atmosphere approximation can provide transport modifiers, but it is not a calibrated fluid-chemistry solver. Signal fields should remain explicit abstractions and avoid double-counting transport already represented by the atmosphere controller.

### Hydrology and terrain

Trails, burrows, dams and mounds can alter runoff, infiltration, erosion and habitat. Initially, use coarse regional modifiers; do not rebuild terrain collision or mesh geometry for every ecological trace.

### Fauna residency and navigation

Group intent should influence movement without bypassing terrain collision, navigation constraints or individual locomotor capability. Distant groups can update route segments and group state without simulating every footstep.

### Fungal ecology and microbial communities

Chemical communication, biofilm formation and resource exchange may be represented at regional scales. Do not infer that current fungal ecology already supports microbial quorum sensing or interspecies digital communication.

### Weather and disturbance

Storms, fire, drought, flooding and temperature extremes can change group cohesion, migration, task demand and structure integrity. A group can reorganize under stress; do not assume the same social rules remain optimal in all environmental states.

## 15. Calibration, testing concepts and falsifiable questions

This section defines future research and validation targets; it does not claim tests were run.

For each species or guild, ask:
- Does group size change detection latency or accuracy?
- How correlated are individual observations?
- Does social information improve search or merely accelerate copying?
- What is the interaction neighborhood: metric, topological, contact, acoustic or chemical?
- How quickly does the group reverse a poor decision?
- What proportion of members must be informed for stable coordination?
- How do energy cost and predation risk change with aggregation?
- Does task allocation adapt when specialists disappear?
- How long do environmental traces remain useful?
- Which disturbances fragment the group or destroy its external memory?
- Does the group-level model outperform an independent-agent baseline for the intended task?

Calibration should use empirical distributions and ranges, not a single exact parameter imported from a different species or environment. Sensitivity analysis should identify which conclusions depend strongly on uncertain parameters. If evidence is weak, use a conservative abstraction and label it as such.

## 16. Evidence boundaries and common conceptual errors

1. Collective behavior does not always imply collective intelligence.
2. Group-level performance can arise from pooling, specialist selection or social amplification rather than self-organized computation.
3. Consensus does not guarantee accuracy.
4. High connectivity can improve information flow but also spread correlated error.
5. Not all animal groups use the same interaction rule.
6. Not every collective has a leader; not every collective is leaderless.
7. Division of labor can be flexible, age-based, morphology-based or state-dependent.
8. Cooperation is not free of conflict or exploitation.
9. Stigmergy does not require symbolic communication.
10. Environmental pattern formation does not imply foresight or intention.
11. Microbial quorum sensing is not a universal population counter; geometry and transport matter.
12. Cross-scale "intelligence" frameworks are useful but should not erase mechanistic differences between cells, animals and ecosystems.
13. Biological active matter is energy-consuming and out of equilibrium; equilibrium assumptions may fail.
14. A model that creates a visually convincing swarm has not thereby reproduced the ecology of a real species.
15. Ecosystem-level feedback is not automatically ecosystem-level cognition.

## 17. Recommended research-to-implementation sequence

This is an architectural ordering, not authorization to implement.

1. Define species-specific group eligibility and explicit solitary/group-living baselines.
2. Separate group intent from individual locomotor execution.
3. Add bounded group membership, centroid, extent and cohesion summaries.
4. Add local alarm and information provenance using existing acoustic/event infrastructure.
5. Add a simple evidence-accumulation and reconsideration model for one well-defined group task.
6. Add task allocation only for species with a documented division of labor.
7. Add environmental traces only where the trace has a clear production, transport, decay and behavioral-response mechanism.
8. Couple structures to coarse hydrology, soil or habitat state only after material and spatial contracts are defined.
9. Add dormant population aggregation and deterministic reactivation reconciliation.
10. Calibrate against task-specific performance and ecological costs before broadening to more species.

## 18. Research conclusions

The strongest opportunity for Seedrift is not a universal swarm brain. It is a hierarchy of small, causal mechanisms:
- Individuals have incomplete information and limited capabilities.
- Local interactions transmit some information and distort other information.
- Feedback amplifies or suppresses group tendencies.
- Group structure changes the path and reliability of information.
- Tasks and resources create pressures for cooperation, specialization and conflict.
- Environmental traces store the consequences of previous actions.
- Physical and ecological feedback reshape the next round of decisions.
- Group patterns emerge, adapt, fail and recover according to their mechanisms.

This architecture creates meaningful differences between solitary fauna, temporary aggregations, coordinated herds, eusocial colonies, microbial communities and ecosystem engineers. It also fits Seedrift's bounded regional simulation better than keeping every organism fully active at all times.

The critical engineering constraint is to preserve causal ownership and bounded computation. Group simulation must not duplicate individual movement, bypass terrain physics, create unbounded social graphs, or imply that current runtime systems already implement the proposed behaviors. The research establishes a framework and an evidence-informed design space; implementation and empirical validation remain separate future work.

## Selected references

- Couzin, I. D. (2025). **Collective intelligence in animals and robots.** *Nature Communications*, 16, 9574. https://www.nature.com/articles/s41467-025-65814-9
- Chase, D. L., & Peleg, O. (2025). **The Physics of Sensing and Decision-Making by Animal Groups.** *Annual Review of Biophysics*, 54, 329–351. https://doi.org/10.1146/annurev-biophys-061824-110733
- Gershenson, C. (2025). **Self-organizing systems: what, how, and why?** *npj Complexity*, 2, 10. https://www.nature.com/articles/s44260-025-00031-5
- McMillen, P., & Levin, M. (2024). **Collective intelligence: A unifying concept for integrating biology across scales and substrates.** *Communications Biology*, 7, 378. https://www.nature.com/articles/s42003-024-06037-4
- Gompper, G. et al. (2025). **The 2025 motile active matter roadmap.** *Journal of Physics: Condensed Matter*. https://pmc.ncbi.nlm.nih.gov/articles/PMC11836640/
- Kameda, T., Toyokawa, W., & Tindale, R. S. (2022). **Information aggregation and collective intelligence beyond the wisdom of crowds.** *Nature Reviews Psychology*, 1, 345–357. https://www.nature.com/articles/s44159-022-00054-y
- **Swarm intelligence: A survey of model classification and applications.** (2025). *Chinese Journal of Aeronautics*, 38(3), 102982. https://doi.org/10.1016/j.cja.2024.03.019
- **From single cells to communities: Mathematical perspectives on bacterial quorum sensing.** (2025). *Computational and Structural Biotechnology Journal*, 27, 4340–4351. https://doi.org/10.1016/j.csbj.2025.09.030
- **Emergent digital bio-computation through spatial diffusion and engineered bacteria.** (2024). *Nature Communications*, 15, 4896. https://www.nature.com/articles/s41467-024-49264-3
- Traniello, J. F. A., & Avarguès-Weber, A. (2023; corrected 2024). **Individual and collective cognition in social insects: what's in a name?** *Behavioral Ecology and Sociobiology*, 77, 119. https://doi.org/10.1007/s00265-023-03392-w

---
**Status:** Research synthesis only. No runtime code, gameplay systems, tests, audits, performance benchmarks or validation results are claimed.
