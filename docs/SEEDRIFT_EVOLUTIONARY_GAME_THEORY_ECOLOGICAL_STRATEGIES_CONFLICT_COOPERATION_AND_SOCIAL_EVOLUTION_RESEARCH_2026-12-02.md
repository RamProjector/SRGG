# Seedrift: Evolutionary Game Theory, Ecological Strategies, Conflict, Cooperation and Social Evolution

**Research date:** 2026-12-02  
**Branch:** `feature/biome-ground-cover-instancing`  
**Status:** Research and architecture synthesis only. No runtime implementation is included or implied.

## Executive synthesis

This research examines why organisms cooperate, compete, deceive, share resources, form alliances, maintain dominance relationships, defend territories, tolerate exploiters, punish partners, switch partners, or abandon collective behavior. It connects evolutionary game theory with ecology, behavioral economics, social networks, life-history trade-offs, collective intelligence and eco-evolutionary feedback.

The central conclusion is that **there is no universal cooperation mechanism and no context-free payoff matrix**. The costs and benefits of a behavior depend on resource distribution, environmental quality, population density, relatedness, partner availability, repeated encounters, movement, information reliability, life stage, reproductive condition, spatial structure and ecological history. Strategies alter the environment and social network; those changes then alter the payoffs of future strategies.

A useful Seedrift model should therefore represent social behavior as a collection of context-dependent strategies operating within a changing ecology. It should not assign every species a fixed cooperation score, aggression score, morality, or intelligence. The same organism may cooperate with kin, compete with rivals, tolerate unrelated neighbors, exploit a resource patch, defend offspring, avoid an expensive fight, or switch partners as conditions change.

The research integrates:
1. Evolutionary game theory and the ecological meaning of payoffs.
2. Cooperation mechanisms: byproduct mutualism, kin selection, reciprocity, partner choice, assortment and network structure.
3. Social dilemmas, public goods, common-pool resources and intergenerational conflict.
4. Competition, interference, exploitation and resource-holding potential.
5. Dominance, hierarchy, coalitions, alliances and status dynamics.
6. Deception, signaling, honesty, assessment and conflict resolution.
7. Punishment, policing, reward, withdrawal and the costs of enforcement.
8. Microbial cooperation, cheating, spatial structure and public goods.
9. Eco-evolutionary feedback, environmental capacity and changing payoffs.
10. Behavioral economics: bounded rationality, state-dependent choice, risk and opportunity cost.
11. Quantitative model families, limitations and evidence boundaries.
12. Seedrift architecture, data contracts, timescales, fidelity tiers and future validation.

## 1. Evolutionary game theory: what the model actually means

### 1.1 Strategies are conditional behavioral rules

A strategy is not necessarily a conscious plan. In evolutionary models, it can be a heritable or learned rule that maps social and environmental state to behavior. Examples:
- Cooperate with familiar partners but not unknown individuals.
- Share food when satiated, but retain it when energy reserves are low.
- Escalate a contest only when resource value exceeds expected injury cost.
- Withdraw after repeated exploitation.
- Help close relatives when the cost is low.
- Recruit others to a resource and abandon the patch when depleted.
- Defend a territory during breeding but tolerate overlap at other times.

A strategy can be genetic, developmentally acquired, socially learned, physiologically constrained or a mixture. Do not assume every modeled rule is a gene or an explicit conscious calculation.

### 1.2 Payoffs are ecological consequences

A payoff should represent the consequences relevant to an organism's fitness or modeled objective. It may include:
- Survival probability.
- Energy gained or expended.
- Injury and infection risk.
- Access to food, shelter or mates.
- Offspring survival and care.
- Time lost to conflict or coordination.
- Future partner availability.
- Social status or network access.
- Environmental degradation or improvement.
- Delayed consequences to descendants.

A generic state-dependent payoff is:

[
\Pi_i(s_i,s_{-i},E_i,z_i)=B_i-C_i+R_i+F_i
]

where (B_i) is direct benefit, (C_i) cost, (R_i) indirect or social return, (F_i) future/ecological consequence, (E_i) environmental state and (z_i) individual condition. This is an accounting framework, not a universal additive law. Components can interact nonlinearly.

A game is useful only if its payoff assumptions are explicit. The same interaction can change game type when food scarcity, injury risk, partner availability or future dependence changes.

### 1.3 Fitness is not short-term reward

A behavior that yields immediate energy may reduce survival or reproduction later. Conversely, an immediate cost may improve offspring survival or future access to partners. Model the relevant time horizon.

For an organism with state (z_t), a simple lifetime value is:

[
V_i=\mathbb{E}\left[\sum_{t=0}^{T}\delta^t r_i(t)\right]
]

where (r_i(t)) is a time-dependent reproductive/survival contribution and (delta) is a discount factor. In biological systems, the discount factor is not necessarily a psychological preference; it can summarize survival probability, uncertainty and future opportunity.

## 2. Cooperation is not one phenomenon

### 2.1 Byproduct mutualism

An action benefits another individual as a side effect while directly benefiting the actor. Group hunting, coordinated predator defense or collective movement may sometimes produce such benefits. Cooperation can arise without kin selection, reputation or reciprocal bookkeeping if the actor gains enough directly.

### 2.2 Kin selection and inclusive fitness

Helping relatives can increase the propagation of shared heritable variants. A classic heuristic is Hamilton's rule:

[
rB>C
]

where (r) is relatedness, (B) the recipient benefit and (C) the actor cost, expressed in comparable fitness units. This is a useful explanatory condition under particular assumptions, not a universal decision algorithm. Real systems can include nonlinear effects, multiple recipients, local competition, reproductive skew and ecological feedback.

Do not make organisms calculate genetic relatedness unless the species has a plausible recognition mechanism. Relatedness can instead influence evolved tendencies, family structure or population-level outcomes.

### 2.3 Direct reciprocity

Repeated interaction can make future partner behavior matter. A simple conditional strategy cooperates after cooperation and withdraws after defection. However, reciprocity requires sufficient partner recognition, memory, repeated encounter probability and the ability to alter future interaction.

A common repeated-game condition compares the immediate temptation to defect with the discounted future cost of losing cooperation. But ecology changes the terms: mobile organisms may never meet again; resource patches may be too transient; a partner may die; or the shared good may be too essential to withhold.

### 2.4 Partner choice and biological markets

Individuals can select partners based on quality, compatibility, reliability or contribution. Partner choice can stabilize cooperation by allowing cooperators to preferentially associate with other cooperators, while low-quality partners lose access to benefits.

Partner choice is not equivalent to punishment. It changes who receives future opportunities. A 2025 theoretical study comparing partner choice, direct reciprocity and indirect reciprocity found partner choice could evolve across a wider range of modeled social-dilemma conditions than the other mechanisms, while also identifying cases where reciprocity was harmful when shared goods were highly essential. These are model-specific results, not a universal ranking. [García 2025](https://pmc.ncbi.nlm.nih.gov/articles/PMC11805957/).

### 2.5 Indirect reciprocity and reputation

An individual may help another because observers can later use the action to assess the helper. This requires:
- Observability of behavior.
- Attribution to the correct actor.
- Some persistence of reputation.
- A social rule for interpreting actions.
- Future partner or resource consequences.

Reputation systems are vulnerable to mistaken identity, biased observation, strategic signaling, misinformation and unequal visibility. Avoid giving every animal a perfect global ledger of every other animal's behavior.

### 2.6 Assortment and population structure

Cooperators interacting disproportionately with cooperators can support cooperation. Assortment may arise from kinship, habitat preference, limited dispersal, partner choice, repeated local contact or social network structure.

Spatial clustering can also intensify local competition among relatives, offsetting some benefits of kin assortment. Spatial structure does not automatically promote cooperation.

### 2.7 Division of labor and mutual dependence

Specialization can create complementary returns. Individuals may become dependent on other roles, making cooperation advantageous even among non-kin. But specialization creates bottlenecks, switching costs and exploitation opportunities.

### 2.8 No single mechanism should be treated as sufficient

Mechanisms can reinforce or undermine one another. Partner choice may make reciprocity more reliable; kin structure may interact with policing; group benefits may arise through byproduct mutualism while individuals still compete over reproduction. A 2026 review emphasizes the importance of integrating mechanisms that initiate group living with those that sustain cooperation, including byproduct benefits, mutualism, population structure, reciprocity, division of labor, policing and punishment. [Pavez-Fox & Schweinfurth 2026/2027 publication record](https://pubmed.ncbi.nlm.nih.gov/42863776/). Because the indexed issue date is 2027, treat this as an online-ahead-of-print 2026 record rather than a 2025 publication.

## 3. Social dilemmas and collective resources

### 3.1 Public goods

A public good is costly to produce but benefits multiple recipients. Examples include extracellular enzymes, protective biofilm matrix, alarm calling, group defense, nest maintenance and shared infrastructure.

A simplified group contribution model is:

[
G=\sum_i c_i,\qquad B_i=\alpha(G)-c_i
]

where (c_i) is individual contribution and (alpha(G)) is the group benefit. This simple form hides distribution: who receives the benefit, where it diffuses, how long it persists and whether non-contributors can access it.

### 3.2 Free-riding

A free-rider gains benefits without paying the full production cost. Free-riding is not always a stable personality trait. It may be a temporary state, a developmental stage, a consequence of low energy, a spatially protected position or a strategy that changes when enforcement and resource access change.

The relevant question is whether the system can distinguish non-contribution from inability to contribute. A sick or injured individual may be unable to help, but may later contribute or provide another benefit.

### 3.3 Common-pool resources

Common-pool resources are difficult to exclude individuals from using, but consumption by one user reduces availability to others. Examples include grazing patches, waterholes, prey populations, nesting sites and shared nutrient pools.

A resource stock (R) may evolve as:

[
\frac{dR}{dt}=g(R,E)-\sum_i h_i(R,a_i)-D(R,E)
]

where (g) is renewal, (h_i) individual extraction and (D) non-consumptive loss or disturbance. When extraction exceeds regeneration, the resource declines. Individual optimal extraction can create collective depletion.

### 3.4 Collective-risk dilemmas

A group may need to contribute enough to avoid a shared catastrophe. Individuals differ in contribution costs, risk exposure, resource reserves and confidence that others will contribute. A threshold model can represent a group needing total effort (Ggeq G^*), but actual ecological thresholds can be probabilistic and spatially heterogeneous.

### 3.5 Intergenerational conflict

Current individuals may receive benefits from extraction while future cohorts bear depleted resources, degraded habitat or lower carrying capacity. The generations are not necessarily interacting directly, but their payoffs are coupled through persistent environmental state.

This is especially relevant to Seedrift: local organisms may alter soil, vegetation, hydrology or nutrient pools in ways that affect later populations. A social dilemma can become an eco-evolutionary dilemma across generations.

## 4. Spatial structure and ecological feedback

### 4.1 Why fixed payoff matrices are often inadequate

Classical games often hold payoffs constant. In real ecosystems, behavior changes the environment, and the environment changes the incentives.

A cooperative microbial colony may construct a matrix that changes diffusion and protection. Grazers may reduce vegetation and expose soil. Burrowing animals may increase infiltration or destabilize slopes. A territorial population may deplete prey, making defense less valuable. The payoff matrix should respond to ecological state where the mechanism supports it.

Research on public-goods games with environmental feedback explores how strategy composition changes environmental quality and, in turn, future payoffs. Some modeled systems produce counterintuitive results: environmental improvement by cooperators does not guarantee that cooperation increases, because spatial cracks and invasion dynamics can undermine cooperative clusters. [Spatial public-goods eco-evolutionary dynamics](https://pubmed.ncbi.nlm.nih.gov/39652889/). A 2025 review of microbial spatial patterning further emphasizes that multiple interacting feedback loops shape community organization. [Henderson et al. 2025](https://www.nature.com/articles/s41522-025-00666-1).

### 4.2 Population viscosity

Limited dispersal can increase repeated local interaction and assortment, but it can also intensify local competition and reduce access to partners. The direction of effect depends on the life cycle, interaction scale, resource distribution and demographic processes.

### 4.3 Network reciprocity

Social network topology changes who interacts and how strategies spread. Clustering can support cooperative neighborhoods under some conditions, but bridge nodes, degree heterogeneity and network turnover can alter outcomes. Do not assume that dense connectivity or high clustering always increases cooperation.

### 4.4 Mobility and strategic escape

Movement is itself a social strategy. Individuals can:
- Leave exploitative partners.
- Avoid costly dominance interactions.
- Switch resource patches.
- Join more productive groups.
- Escape local competition.
- Track kin or mates.
- Become isolated and lose social support.

This connects directly to Seedrift's movement ecology. A social strategy that ignores movement may be unrealistic for mobile species.

### 4.5 Environmental carrying capacity and free space

Habitat capacity, unoccupied space and resource renewal can alter the relative benefit of cooperation and exploitation. Recent work on environment-dependent evolutionary games studies how environmental capacity can change payoffs and produce coexistence or oscillatory dynamics. These findings are model-specific and should motivate testing rather than a universal rule. [Environmental capacity feedback, PNAS Nexus 2026](https://doi.org/10.1093/pnasnexus/pgag358).

## 5. Competition, conflict and contest economics

### 5.1 Exploitative versus interference competition

Exploitative competition occurs when individuals consume a shared limiting resource, reducing availability to others. Interference competition occurs when individuals directly obstruct, threaten, displace or injure competitors.

Both may occur simultaneously. Grazers can deplete a patch and displace one another. Predators can compete through prey depletion and direct aggression. Plants compete through resource capture and chemical interference.

### 5.2 Resource-holding potential and resource value

Contest outcome depends on more than body size. Relevant variables can include:
- Strength, mass, weaponry and condition.
- Experience and prior contest outcomes.
- Motivation and reproductive state.
- Resource value to each contestant.
- Injury risk and escape options.
- Presence of allies.
- Familiarity and assessment ability.
- Environmental constraints.

A contest decision should compare expected value with expected cost, not trigger combat whenever two agents meet.

### 5.3 Assessment strategies

Individuals may assess opponents through signals, displays, past encounters or brief contests. Assessment itself can be costly and imperfect. Self-assessment, mutual assessment and cumulative assessment predict different contest patterns.

A simple escalation probability could depend on value difference and risk:

[
P(\text{escalate})=\sigma(\beta[V_i-C_i]-\gamma\,\widehat{P}_{loss})
]

where (V_i) is resource value, (C_i) expected cost, (widehat{P}_{loss}) estimated loss probability and (sigma) a bounded response function. This is a conceptual control law, not a universal biological formula.

### 5.4 Conflict can be limited

Many contests end without severe injury through assessment, display, retreat, ritualized behavior or dominance signals. This is not because organisms are peaceful; it can be cheaper to settle access without risking death.

### 5.5 Asymmetry and exploitation

Power asymmetry changes reciprocity and bargaining. A 2025 theoretical and agent-based study found that power asymmetry destabilized reciprocal cooperation in the modeled prisoner's dilemma and snowdrift games. This is a useful warning against assuming that unequal partners can always sustain fair reciprocity. [Power asymmetry study](https://doi.org/10.1016/j.jtbi.2025.112106).

## 6. Dominance, hierarchy and alliance systems

### 6.1 Hierarchies are diverse

Social hierarchies can emerge from residency, age, body condition, fighting outcomes, reproductive status, alliances or social relationships. A linear rank order is not always present. Some groups contain unstable, context-specific or relationship-dependent dominance.

A 2026 review across species describes differences between residency-based, fighting-based and alliance-based hierarchies, and links social status to resource access and social influence. It also reviews neural and endocrine mechanisms, which should not be generalized as identical across taxa. [Yan & Lin 2026](https://www.nature.com/articles/s41583-026-01047-z).

### 6.2 Rank is not a universal scalar

A single rank value may hide:
- Feeding priority.
- Mating access.
- Nest access.
- Leadership influence.
- Coalition support.
- Tolerance and affiliative relationships.
- Context-dependent deference.

For Seedrift, use separate relationship dimensions when the ecology requires them. A dominant feeder need not be the migration leader or reproductive monopolist.

### 6.3 Coalitions and alliances

Alliances can change contest outcomes and status. They require memory of partners, repeated interaction or reliable social cues. Alliance behavior may involve reciprocal support, kinship, shared interests or temporary coordination.

A group should not form alliances solely because two actors are nearby. Include relationship history, compatible interests, opportunity and costs.

### 6.4 Hierarchy stability and turnover

Rank can change after injury, aging, migration, reproductive transitions, arrival of newcomers, coalition changes or environmental stress. A rigid hierarchy system will miss social reorganization and can produce implausible permanent dominance.

### 6.5 Costs of hierarchy

Dominance may reduce repeated fighting but can also create chronic stress, unequal resource access, reproductive suppression and social instability. Effects vary by species and social structure.

## 7. Deception, signaling and honesty

### 7.1 Signals versus cues

A signal is a trait shaped by selection because it affects receivers. A cue provides information to a receiver but may not have evolved for communication. A scent trail can be an informative cue even when not produced to inform others. This distinction matters for Seedrift's acoustic, chemical and environmental traces.

### 7.2 Honest signaling mechanisms

Signals can remain informative when:
- Production cost depends on underlying condition.
- Receiver responses are calibrated to signal reliability.
- Dishonest signals are punished or ignored.
- Signal design is constrained by physiology.
- Multiple independent cues cross-check one another.

Honesty is not guaranteed. Signal reliability can vary by context, age, condition or social environment.

### 7.3 Deception and manipulation

Individuals may exploit receiver biases, mimic signals, conceal condition or provide misleading information. Deception can be costly and may fail when receivers learn or cross-check evidence. Do not give every organism sophisticated strategic deception; model it only where cognitive, sensory and social prerequisites exist.

### 7.4 Conflict over information

Signals can be contested resources. Alarm calls may reveal the caller's location; mating signals can attract rivals; chemical markers can be overwritten; territorial signals can be counter-marked. Information itself has costs, risks and strategic value.

## 8. Punishment, policing, reward and withdrawal

### 8.1 Punishment is not free

Punishment requires detection, attribution and enforcement. It can consume energy, create retaliation risk, damage relationships and misclassify inability as unwillingness. A system that punishes every non-contributor may destroy resilience by excluding injured or dependent members.

### 8.2 Policing and reproductive conflict

In some social insects and other cooperative breeders, individuals may suppress reproductive competition or enforce colony-level organization. Policing mechanisms differ among taxa and may target reproduction, behavior or access to resources. They should not be generalized to all social species.

### 8.3 Reward and positive incentives

Rewards can increase contributions but require a resource source and a way to target recipients. Rewarding contribution can create stable mixtures of producers and free-riders under some modeled conditions. It can also create costly enforcement institutions or distort effort toward measurable tasks.

### 8.4 Withdrawal and partner switching

Leaving an interaction can be more effective than punishing a partner. Partner switching changes the opportunity structure and can reward reliable partners. It depends on mobility, alternative partners, switching costs and the essentiality of the shared good.

### 8.5 Punishment versus tolerance

A robust social system may tolerate some non-contribution, especially when members are sick, immature, injured, pregnant or temporarily resource-depleted. Contribution should be evaluated against ability and context.

## 9. Microbial cooperation, cheating and spatial ecology

### 9.1 Public goods in microbes

Microbial public goods include extracellular enzymes, siderophores, protective matrix, detoxification and secreted metabolites. Producers pay a cost; nearby non-producers may benefit.

### 9.2 Spatial structure changes access

Diffusion distance, local density, matrix structure, flow and resource gradients determine who receives benefits. Spatially structured microbial communities can support cooperation when benefits remain local, but spatial structure can also protect exploiters or create competitive exclusion.

### 9.3 Quorum sensing is not a universal cooperation switch

Quorum sensing can regulate group behaviors, but its effects depend on signal production, receptor response, environmental transport and the metabolic costs of signaling. Density alone may not be a reliable proxy for group benefit or ecological need.

### 9.4 Host and environment influence microbial strategy

A 2025 study proposes that gut microbes may regulate costly public-good traits in response to spatial cues related to proximity to the host epithelium. This highlights that microbial cooperation can be spatially conditional and shaped by host-secreted molecules, not simply by local cell count. [Hashem & Zhang 2025](https://academic.oup.com/ismej/article/19/1/wrae233/7908812).

### 9.5 Biofilms and feedback

Biofilms alter diffusion, adhesion, stress tolerance and local resource gradients. Cooperative and competitive traits can reshape the physical environment, which then changes the fitness of those traits. A 2025 review of microbial spatial structure emphasizes feedback between cell-level interactions, population structure and community-scale dynamics. [Spatial structure review](https://academic.oup.com/femsre/article/doi/10.1093/femsre/fuaf067/8469368).

## 10. Behavioral economics and bounded decision-making

### 10.1 Organisms do not need perfect optimization

Behavior often uses heuristics shaped by sensory limits, energy constraints, development and evolutionary history. A model that gives each creature perfect knowledge of all payoffs and all partners will erase important ecological behavior.

### 10.2 State-dependent decisions

The same resource or conflict can have different value depending on hunger, fatigue, injury, reproductive stage, offspring dependence, season and future risk.

A simple utility representation is:

[
U_i(a)=w_E(z_i)E(a)+w_S(z_i)S(a)+w_R(z_i)R(a)-C(a)
]

where the weights depend on internal state (z_i). This should be implemented as interpretable state dependencies, not an opaque universal utility score.

### 10.3 Risk sensitivity

When reserves are low, an organism may accept risky opportunities; when reserves are high, it may prefer safer returns. The direction can depend on the shape of the fitness function and the consequences of starvation or failure. Avoid a universal "hungry means risk-taking" rule.

### 10.4 Opportunity cost and time budgets

Time spent fighting, grooming, signaling, defending territory, caring for offspring or traveling is time unavailable for other activities. Behavioral economics should include opportunity costs and competing time budgets.

### 10.5 Learning and strategy switching

Experience can change partner choice, threat assessment, resource valuation and conflict thresholds. Learning may be individual, social or inherited through developmental programs. Learning rate and memory should be bounded by species capability and ecological timescale.

## 11. Eco-evolutionary dynamics and strategy cycles

### 11.1 Strategy changes ecology

A population dominated by grazers can reduce vegetation. Predators can alter prey behavior and density. Cooperative engineers can create habitat. Exploiters can deplete resources. These ecological changes alter the payoff of each strategy.

### 11.2 Ecology changes strategy success

Resource abundance, free space, disturbance, predation, climate and habitat structure change which strategy is viable. This can generate oscillations, coexistence, replacement or collapse.

### 11.3 Cyclic dominance

In some systems, strategy A can invade B, B can invade C, and C can invade A. Such cycles can maintain diversity or produce spatial patterns. The existence of cyclic dominance is model- and system-dependent; do not invent cycles merely to create variety.

### 11.4 Evolutionary change versus behavioral plasticity

A population can change behavior within an individual's lifetime without genetic evolution. It can also evolve strategy frequencies across generations. These processes have different timescales and should be represented separately.

### 11.5 Strategy polymorphism

A population need not converge to one strategy. Stable mixtures can arise from frequency dependence, spatial heterogeneity, state differences, mutation, migration or trade-offs. This is often more realistic than universal optimization.

## 12. Quantitative model families

### 12.1 Matrix games

A payoff matrix is useful for a narrowly defined interaction, such as cooperation versus defection. Its assumptions must specify encounter frequency, group size, payoff units, mutation, population structure and time horizon.

### 12.2 Replicator dynamics

For strategy frequencies (x_i) and fitness (f_i):

[
\dot{x_i}=x_i(f_i-\bar f)
]

where (ar f=\sum_jx_jf_j). This describes frequency change under idealized assumptions. It does not automatically model individual learning, demography, resource limitation or spatial movement.

### 12.3 Replicator–mutator dynamics

Mutation or strategy exploration can be added through a transition matrix. This helps avoid absorbing states where a lost strategy can never reappear, but mutation rates must be biologically interpretable.

### 12.4 Agent-based repeated games

Useful for memory, partner choice, reciprocity, reputation and local interactions. They can become expensive and are vulnerable to arbitrary behavioral rule design. Keep interaction neighborhoods bounded.

### 12.5 Spatial evolutionary games

Individuals occupy cells or locations and interact locally. Strategy spread depends on reproduction, imitation, migration and vacancy. Spatial models must define how births, deaths, dispersal and resource renewal interact.

### 12.6 Eco-evolutionary resource models

Couple strategy frequencies to resource stocks, environmental quality, habitat capacity or public-good fields. These models are especially relevant to Seedrift because regional ecology is already stateful.

### 12.7 Contest and dominance models

Use state-dependent contest decisions, assessment, escalation, retreat and injury risk. Avoid deterministic winner-takes-all combat where displays and withdrawal are plausible.

### 12.8 Network games

Represent social ties, repeated interactions, partner choice and information. Networks should change through births, deaths, migration, fission, fusion and relationship turnover.

### 12.9 Model selection and falsifiability

Choose the smallest model that captures the relevant ecological mechanism. Compare outcomes against baselines and test sensitivity to uncertain parameters. A model should make predictions that can fail, not merely generate plausible stories.

## 13. Seedrift: current foundations versus proposed systems

### 13.1 Existing relevant foundations

The project has:
- Deterministic bounded regional simulation.
- Regional ecological and hydrological state.
- Dormant-fauna records and coarse physiological/movement simulation.
- Creature AI and movement, currently coupled in creature physics processing.
- Acoustic event propagation with bounded queues and obstruction budgets.
- Atmospheric and weather approximations, including wind and gas transport.
- Fungal ecology and environmental emitters.
- Resource and environmental state that can support future ecological feedback.

These are integration points, not proof that evolutionary game theory, reputation, social hierarchy or adaptive strategy evolution already exists.

### 13.2 Proposed architecture layers

**Individual state**
- Energy, hunger, fatigue, injury, age and reproductive condition.
- Risk tolerance as a context-dependent response, not a fixed personality.
- Relationship memory and evidence confidence where supported.
- Strategy profile and learning capacity.

**Interaction state**
- Partner identity and familiarity.
- Relatedness estimate only where biologically plausible.
- Recent cooperation, exploitation, conflict and exchange.
- Resource ownership, access and contest state.
- Social network edges with bounded persistence.

**Ecological payoff state**
- Resource abundance and renewal.
- Local carrying capacity and available space.
- Habitat quality and disturbance.
- Predation risk and competition.
- Public-good production and spatial access.
- Delayed environmental consequences.

**Social process state**
- Cooperation/defection/withdrawal tendencies.
- Partner choice and switching.
- Dominance relationships and context-specific access.
- Coalition support and conflict assessment.
- Punishment or policing only for supported taxa.
- Reproductive skew and division-of-labor demand.

**Population/evolution layer**
- Strategy frequencies or trait distributions.
- Birth, death, migration and inheritance.
- Mutation/variation only at an appropriate evolutionary timescale.
- Plasticity and social learning tracked separately from genetic change.

### 13.3 Proposed data contracts

These are conceptual contracts, not existing runtime APIs.

- `SocialStrategyProfile`: interaction types, conditional cooperation rules, partner-choice capability, withdrawal response, contest threshold, learning capacity and evidence grade.
- `IndividualConditionState`: energy reserves, injury, age/stage, reproductive state, offspring dependence, fatigue and current risk.
- `RelationshipRecord`: partner ID, interaction count, recent outcomes, familiarity, confidence, relationship decay and context tags.
- `PartnerChoiceState`: candidate partners, expected benefit, switching cost, compatibility, availability and choice cooldown.
- `SocialDilemmaState`: shared resource/good, contributors, beneficiaries, production cost, distribution, persistence and depletion.
- `ResourceGovernanceState`: resource stock, renewal, access, extraction, local rules and enforcement cost.
- `ContestState`: contestants, resource value, assessment cues, escalation probability, injury risk, allies and retreat conditions.
- `DominanceRelation`: direction, context, confidence, recent challenge, stability and evidence basis.
- `CoalitionState`: members, shared objective, support commitments, benefit distribution and dissolution conditions.
- `SocialNetworkState`: bounded edges, relationship type, interaction weight, trust/familiarity evidence and turnover.
- `StrategyPopulationState`: strategy frequencies, trait variation, births/deaths, migration, inheritance and update epoch.
- `EcoEvolutionaryFeedbackState`: environment state, strategy-dependent effects, payoff modifiers, lag and recovery dynamics.

### 13.4 Avoid false precision

Do not invent genetic relatedness, reputation, rank, personality or strategic intent from proximity alone. If a species lacks the sensory and cognitive mechanisms to recognize partners, use population-level assortment or local interaction structure instead of individual reputation.

### 13.5 Distant simulation

Distant populations do not need full social histories. Maintain compact regional statistics: strategy proportions, group size, resource extraction, dominant interaction modes, conflict rate, reproduction and migration. Retain detailed individual relationship records only for resident actors and a bounded set of important social ties.

When actors become resident again, reconcile individual state with regional aggregate state exactly once. Avoid duplicating resource extraction, social interactions or movement between live and dormant simulation.

## 14. Determinism, performance and update cadence

The existing regional system is deterministic and bounded. Proposed social and evolutionary processes should preserve those constraints.

Recommended update sequence:
1. Update environment and resource availability.
2. Update individual condition and life stage.
3. Generate a bounded set of potential interactions.
4. Evaluate partner choice, cooperation, conflict or withdrawal.
5. Apply resource transfers, injuries, public-good production and ecological effects.
6. Update relationship evidence and social network.
7. Update group/population aggregates.
8. Apply births, deaths, migration and long-timescale strategy changes at separate cadences.
9. Persist compact snapshots.

Use stable identifiers, deterministic random streams and explicit update order. Do not rely on scene-tree order or frame timing. Avoid all-to-all social comparisons; use spatial neighborhoods, bounded relationship caches and event-driven updates.

Timescales should be separated:
- Seconds/minutes: immediate contest, feeding and alarm response.
- Minutes/hours: partner interaction, cooperation and resource sharing.
- Hours/days: territory use, relationship change, group organization.
- Seasons: reproduction, dispersal and resource regimes.
- Generations: strategy frequency, inherited traits and evolutionary change.

A game can compress time, but it should not collapse all these processes into one frame-based update.

## 15. Fidelity tiers

**Tier 0 — ecological competition only:** shared resource depletion and interference without explicit social strategy.

**Tier 1 — conditional behavior:** state-dependent cooperation, avoidance, sharing and contest thresholds.

**Tier 2 — repeated relationships:** bounded partner memory, reciprocity, withdrawal and partner choice.

**Tier 3 — social organization:** context-specific dominance, coalition support, reproductive skew and task dependencies for suitable taxa.

**Tier 4 — eco-evolutionary feedback:** strategy-dependent environmental change, resource renewal and population response.

**Tier 5 — evolutionary dynamics:** heritable strategy variation, migration, mutation and selection across generations.

Do not implement all tiers for all species. Solitary species may need Tier 0–1. A social vertebrate may use Tier 2–3. A microbial community may require spatial public goods and chemical feedback rather than animal-like relationships.

## 16. Validation questions and calibration targets

Future validation should ask:
- Does cooperation increase when direct mutual benefits rise?
- Does kin structure matter only when kin recognition or local assortment is plausible?
- Does partner choice outperform reciprocity in the relevant ecological setting?
- Does mobility allow exploited individuals to leave?
- Do shared resources recover at realistic rates?
- Can exploitation cause local depletion without forcing every population into collapse?
- Do contest decisions respond to resource value and injury risk?
- Can dominance relationships change after injury, aging or coalition turnover?
- Are reputation errors and social information incomplete?
- Does punishment cost the enforcer?
- Can injured or immature individuals receive tolerance?
- Does environmental feedback alter payoffs in a measurable way?
- Are strategy changes separated from within-lifetime learning?
- Do group-level outcomes differ from independent-agent baselines?

Use empirical ranges, sensitivity analysis and explicit uncertainty. Do not tune every species to maximize cooperation, conflict or social complexity.

## 17. Common modeling errors

1. Treating cooperation as a single trait.
2. Assuming kin selection is required for all cooperation.
3. Assuming repeated reciprocity works when partners rarely meet again.
4. Assuming partner choice is available when mobility or alternatives are absent.
5. Treating reputation as perfect global knowledge.
6. Assuming spatial structure always helps cooperation.
7. Treating every non-contributor as a cheater rather than accounting for inability.
8. Making punishment costless and perfectly accurate.
9. Treating hierarchy as one permanent linear rank.
10. Equating aggression with dominance or status.
11. Assuming contests always escalate to injury.
12. Ignoring movement and partner switching.
13. Holding ecological payoffs constant while organisms alter their environment.
14. Treating within-lifetime plasticity as genetic evolution.
15. Assuming populations must converge to one strategy.
16. Treating short-term reward as lifetime fitness.
17. Assigning strategic deception to species without the required cognitive and sensory capabilities.
18. Using human moral language as if it were a biological mechanism.
19. Confusing a plausible simulation narrative with empirical validation.
20. Applying one social model to microbes, insects, birds and mammals without accounting for their distinct mechanisms.

## 18. Recommended research-to-implementation sequence

This is a future architecture order, not authorization to modify runtime code.

1. Define species-specific interaction types and ecological payoffs.
2. Add state-dependent competition and contest avoidance only where required.
3. Add resource sharing and public-good production for species with clear mechanisms.
4. Add bounded partner records only for species capable of partner recognition.
5. Add partner choice and withdrawal before complex reputation or punishment.
6. Add context-specific dominance and coalition systems only where supported.
7. Couple strategies to resource stocks, habitat quality and environmental feedback.
8. Separate behavioral plasticity from heritable strategy evolution.
9. Add long-timescale population strategy dynamics only after demographic and inheritance contracts are established.
10. Validate against independent-agent baselines and ecological costs before expanding scope.

## 19. Research conclusions

Seedrift's social ecology should be driven by changing ecological incentives and bounded organismal capabilities. Cooperation can arise from direct benefits, kin structure, reciprocity, partner choice, assortment, mutual dependence, or environmental construction. Competition can occur through resource depletion, interference, contests, hierarchy and reproductive conflict. These processes coexist and change as the environment changes.

The most important architecture principle is **state-dependent strategy under eco-evolutionary feedback**. Organisms do not need perfect rationality or a universal social personality. They need bounded response rules, condition-dependent costs, limited information, movement options and consequences that persist in the environment.

The next level of realism comes from linking social choices to resource renewal, life history, movement, collective information and habitat modification. This yields populations that can cooperate, exploit, fragment, recover or reorganize for mechanistic reasons rather than scripted moral categories.

The research does not establish that current Seedrift runtime systems implement these proposed mechanisms. It provides a documented design space and evidence boundaries for future work.

## Selected references

- Tarnita, C. E., & Traulsen, A. (2025). **Reconciling ecology and evolutionary game theory or “When not to think cooperation”.** *PNAS*. https://pmc.ncbi.nlm.nih.gov/articles/PMC12002174/
- Rossetti, C. S. L., Hauser, O. P., & Hilbe, C. (2025). **Dynamics of cooperation in concurrent games.** *Nature Communications*, 16, 1524. https://www.nature.com/articles/s41467-025-56083-7
- Salahshour, M., & Couzin, I. D. (2025). **Evolution of altruistic rationality provides a solution to social dilemmas via rational reciprocity.** *Physical Review Research*, 7, 033211. https://doi.org/10.1103/sz5b-j75y
- **Power asymmetry destabilizes reciprocal cooperation in social dilemmas.** (2025). *Journal of Theoretical Biology*, 606, 112106. https://doi.org/10.1016/j.jtbi.2025.112106
- García, J. (2025). **Ecology and the evolution of cooperation by partner choice and reciprocity.** https://pmc.ncbi.nlm.nih.gov/articles/PMC11805957/
- Henderson, A. et al. (2025). **Disentangling the feedback loops driving spatial patterning in microbial communities.** *npj Biofilms and Microbiomes*, 11, 32. https://www.nature.com/articles/s41522-025-00666-1
- Hashem, I., & Zhang, A. (2025). **Spatial sensing as a strategy for public goods regulation by gut microbes.** *The ISME Journal*, 19, wrae233. https://academic.oup.com/ismej/article/19/1/wrae233/7908812
- Yan, R., & Lin, D. (2026). **Neural basis of social hierarchy across species.** *Nature Reviews Neuroscience*, 27, 494–512. https://www.nature.com/articles/s41583-026-01047-z
- **Evolutionary dynamics in spatial public goods games with environmental feedbacks.** (2025 publication record). https://pubmed.ncbi.nlm.nih.gov/39652889/
- **Spatial structure: shaping the ecology and evolution of microbial communities.** (2026 online review record). https://academic.oup.com/femsre/article/doi/10.1093/femsre/fuaf067/8469368
- **Environmental capacity feedback reshapes eco-evolutionary game dynamics.** (2026). *PNAS Nexus*. https://doi.org/10.1093/pnasnexus/pgag358

---
**Research status:** Synthesis only. No runtime code, gameplay implementation, tests, audits, performance benchmarks or validation results are claimed.
