# Seedrift Integrated Research: Information Ecology, Communication Networks, Social Learning and Cultural Evolution

**Date:** 2026-12-02  
**Scope:** Signal production and reception across animals, plants, fungi and microbes; social networks; learning; traditions; cultural evolution; ecological information flows and computational architecture.  
**Status:** Research and proposed architecture only. No gameplay implementation is claimed.

## Executive synthesis

Ecosystems are not only networks of energy, matter and organisms. They are also networks of information. Organisms detect environmental changes, produce signals, alter the behavior of receivers, learn from others, store experience in memory and modify environments in ways that change what later organisms can detect. These processes operate across acoustic, visual, chemical, tactile, electrical, vibrational and sometimes magnetic channels.

A useful distinction is between **information**, **signal**, **cue**, **communication**, **social learning**, **tradition** and **culture**:
- Information is a reduction in uncertainty about a state or event for a particular observer.
- A cue is a detectable feature that provides information, whether or not it evolved to do so.
- A signal is a feature shaped by selection because it affects receiver behavior.
- Communication is an interaction in which signal production and reception have evolved or developed to influence one another.
- Social learning occurs when observing or interacting with others changes an individual's behavior or knowledge.
- A tradition is a socially transmitted behavior that persists within a group over time.
- Culture is a broader population-level pattern sustained by social learning; cumulative cultural evolution involves iterative modification and retention of innovations.

The distinctions matter. Predator odor can inform prey without being a signal intended for prey. A bird call can coordinate group cohesion while also revealing the caller to predators. A microbial quorum-sensing molecule can regulate gene expression without carrying a message in the human linguistic sense. A plant volatile can induce neighbor defenses without implying deliberate warning. Seedrift should model these mechanisms as causal ecological processes, not anthropomorphic dialogue.

The central architecture recommendation is to treat information as **a bounded, noisy, costly, channel-specific field or event that changes receiver belief and behavior**. Social networks then determine who can observe whom, who influences whom, and how knowledge persists. Cultural change emerges from repeated transmission, innovation, loss, bias and selection rather than from a universal “culture” toggle.

## 1. Information theory for ecology

### 1.1 Information depends on an observer

Shannon information for an event with probability p is:
\[
I(x)=-\log_2 p(x)
\]
A rare event carries more surprisal than a common event. However, this does not mean a receiver understands the event or that it is biologically useful. Information depends on a model of possible states and the observer's uncertainty.

The information provided by an observation Y about an environmental state X can be expressed as mutual information:
\[
I(X;Y)=\sum_{x,y}p(x,y)\log_2\frac{p(x,y)}{p(x)p(y)}
\]
This provides a conceptual bridge between sensory ecology and communication. A signal is useful when it changes the receiver's uncertainty about a relevant state, but the receiver's sensory system, prior experience and current needs determine what information is extracted.

For Seedrift, do not assign a signal a universal “information value.” Its value depends on receiver species, sensory capacity, distance, noise, state and context.

### 1.2 Information is not the same as meaning

Physical signal structure, receiver interpretation and behavioral consequence are separate layers:
1. A source emits a physical event.
2. A channel transforms it through distance, obstruction, degradation and interference.
3. A receiver detects a subset of the event.
4. The receiver interprets it using priors, memory and context.
5. The interpretation changes a decision only if behavior is affected.

A call can be detected but not recognized; recognized but ignored; or interpreted incorrectly. A chemical cue may be present but below threshold. A receiver can respond to an incidental cue without any sender-receiver coevolution.

### 1.3 Signal detection and decision thresholds

Detection can be modeled with signal-detection theory. The receiver must distinguish signal from background noise, balancing misses against false alarms. A simple threshold policy is:
\[
P(\text{respond})=\sigma\left(\frac{SNR-\theta(state)}{\tau}\right)
\]
where SNR is signal-to-noise ratio, threshold theta varies with state and context, tau controls stochasticity, and sigma is a logistic function. Hungry, frightened or reproductively motivated individuals may use different thresholds.

The optimal threshold depends on error costs. Missing a predator cue may be catastrophic; falsely responding to a harmless rustle may waste energy. Seedrift can make receiver decisions context-sensitive without implementing a complete neural model.

### 1.4 Information has costs and tradeoffs

Signals can cost energy, time, exposure, material, predation risk or opportunity. Receivers pay attention costs and may be manipulated or misled. Signal reliability depends on sender condition, environmental transmission and incentives. A model should not assume that all signals are honest or that all receivers benefit.

## 2. Communication as a multidimensional process

### 2.1 Sender, signal, channel, receiver and noise

The classical sender–signal–channel–receiver model is a useful starting point, but contemporary work emphasizes that each part is multidimensional. A 2026 Annual Review revisits signal, sender, receiver, medium and noise, highlighting complex and multimodal communication rather than a simple one-sender/one-receiver dyad [1].

A Seedrift communication event should carry:
- source identity or anonymous source class;
- signal modality and subtype;
- physical intensity, duration, spectrum or concentration;
- intended and incidental receiver classes;
- emission cost and exposure risk;
- channel-specific propagation parameters;
- environmental context;
- receiver detection confidence;
- optional learned interpretation and behavioral consequence.

The event should not store a single omniscient meaning. The receiver constructs an interpretation.

### 2.2 Multimodal signaling

Organisms combine acoustic, visual, chemical, tactile and vibrational signals. Multiple channels can:
- reinforce the same information;
- provide complementary information;
- operate at different distances;
- compensate for channel failure;
- increase conspicuousness;
- create ambiguity when cues conflict.

A display might pair color with sound, odor with posture, or vibration with chemical release. The channels have different propagation times and persistence. The receiver may integrate them or prioritize one depending on environmental conditions.

A practical abstraction is a set of modality-specific observations with uncertainty. Do not collapse them into one “awareness radius.”

### 2.3 Communication networks exceed dyads

Real communication can involve multiple senders, receivers, overhearers, eavesdroppers, signal relays, audience effects and environmental modification. A 2026 review explicitly argues for a multidimensional view beyond the sender–receiver dyad [1]. This is directly relevant to Seedrift: a predator call may be heard by prey, rival predators, mates and scavengers, each interpreting it differently.

### 2.4 Signal evolution and reliability

Signals evolve under selection on both sender and receiver. Reliability can arise from:
- production costs that correlate with condition;
- common interests between sender and receiver;
- shared genetic or social interests;
- repeated interactions and reputation;
- receiver skepticism and cross-checking;
- physical constraints that limit deception.

Signals can also be deceptive, coercive, exploitative or incidental. Seedrift should support variation in signal reliability rather than making every signal truthful.

## 3. Acoustic communication and social organization

### 3.1 Calls have multiple ecological functions

Calls can support mate attraction, territorial defense, alarm, group cohesion, parent-offspring contact, coordination, individual recognition, food discovery and social negotiation. The same vocalization can have different functions in different contexts.

A 2025 systematic review of corvid vocal communication synthesizes 130 studies. It reports vocal learning in nine corvid species and evidence that calls can convey environmental information such as predators and food, as well as social information relevant to group cohesion [2]. This illustrates the diversity of acoustic functions and the importance of lineage-specific profiles.

### 3.2 Vocal networks and group dynamics

A 2024 review of vocalizations and group dynamics considers collective movement, separation risk, cohesion maintenance, fission-fusion and social networks. It notes that short- and long-range calls can serve different within-group functions and that important aspects remain poorly understood [3].

For Seedrift:
- close-range contact calls can maintain pair or family cohesion;
- long-range calls can recruit, advertise territory or reveal danger;
- alarm calls can change vigilance and movement;
- contact loss can trigger search or regrouping;
- calls can propagate beyond intended receivers and create eavesdropping risk.

The existing acoustic propagation system can provide physical audibility. A separate communication interpretation layer should determine whether an actor recognizes a call and what behavior follows.

### 3.3 Acoustic structure and information

Frequency, amplitude, duration, modulation, repetition and timing can carry different information. Environmental filtering changes which components survive. Low-frequency sounds may propagate farther in some contexts; high-frequency components may provide localization or identity cues but attenuate more rapidly. Terrain, material, wind, humidity and background sound all matter.

Avoid assigning fixed semantic labels to every sound event. Use species-specific call repertoires and probabilistic interpretation. A creature may distinguish a familiar individual's contact call from a generic alarm while another species only detects a broad sound event.

### 3.4 Eavesdropping and information leakage

Signals are rarely private. Predators can exploit prey calls; prey can use predator vocalizations; rivals can monitor territorial displays; parasites can exploit host signals. A signal's benefit must be balanced against unintended receivers. This creates an information arms race in which signal structure, timing and channel choice evolve.

## 4. Chemical, vibrational and electrical communication

### 4.1 Chemical information

Chemical cues and signals can persist after the sender leaves. Their transport depends on diffusion, advection, adsorption, degradation, temperature, moisture, substrate and biological uptake. Chemical channels include:
- pheromones and reproductive signals;
- alarm and aggregation compounds;
- trail-following chemicals;
- territorial scent marks;
- kairomones and host cues;
- microbial metabolites and quorum-sensing molecules;
- plant volatile organic compounds and root exudates.

The same compound may be a signal for one receiver and a cue for another. Chemical identity alone does not define meaning.

### 4.2 Pheromone trails and stigmergy

Trail-following organisms can deposit chemicals whose concentration influences later movement. This is a form of environmental coordination: the environment stores a trace of previous activity. Insects can use pheromone trails to recruit nestmates, coordinate foraging and reinforce successful paths.

A simple trail field:
\[
\frac{dC(x,t)}{dt}=D\nabla^2C-\mathbf u\cdot\nabla C-\lambda C+Q(x,t)
\]
where D is effective diffusion, u is transport velocity, lambda is degradation/uptake and Q is deposition. Real substrates require more complex sorption and volatility, but this equation is a useful starting abstraction.

Stigmergy is coordination through modifications left in the environment. It is not limited to pheromones: trails, nest structures, excavations and resource caches can guide later activity. This connects information ecology to Seedrift's ecosystem engineering research.

### 4.3 Microbial quorum sensing

Quorum sensing is a chemical communication/regulatory system in which microbial cells produce, release and detect signaling molecules; accumulated signal can regulate gene expression and collective behavior. A 2026 review surveys signaling molecules, mechanisms, influencing factors and quorum quenching, including relevance in extreme environments [4].

Quorum sensing should not be simplified to “count nearby microbes.” Signal concentration depends on production, diffusion, degradation, flow, compartment geometry, receptor sensitivity and population physiology. Local concentration can differ from global population density. Cells can respond to signals from other species, and signal interference can alter outcomes.

A 2025 review of ocean quorum sensing examines interactions between bacterial signaling molecules and marine eukaryotes, including development, disease and microbiome regulation [5]. This shows that information can cross kingdom boundaries, not just coordinate members of one species.

### 4.4 Quorum quenching and signal interference

Organisms can degrade, bind, mimic or block signaling molecules. Environmental chemistry can alter signal stability. Signal interference is an ecological strategy, not merely noise. Seedrift can represent signal degradation or antagonistic interference as local reaction terms rather than simulate every molecular pathway.

### 4.5 Plant signaling and common mycorrhizal networks

Plants use internal electrical, hydraulic, hormonal and chemical signaling, and can affect neighbors through volatile organic compounds and shared biological or soil pathways. However, claims that common mycorrhizal networks act as precise, directed information-routing systems are debated.

A 2024 systematic mapping of common mycorrhizal network experiments identifies major evidence gaps, including a lack of field studies and ecosystem-process data, and notes that few studies meet stringent experimental criteria [6]. A 2026 review discusses plant-to-plant signaling through volatiles, exudates and common mycorrhizal networks, while presenting molecular mechanisms and ecological significance as an emerging field [7]. A 2026 information-theory perspective explicitly notes that effects attributed to fungal network routing may sometimes be explained by shared soil conditions, diffusion or experimental limitations [8].

Seedrift should therefore:
- model well-established within-plant signaling and volatile-mediated neighbor effects with appropriate confidence;
- model mycorrhizal networks primarily as nutrient, water and interaction networks where supported;
- represent possible signal transfer as uncertain, context-dependent and experimentally provisional;
- avoid a universal underground “plant internet” with precise messages.

### 4.6 Vibrational and substrate-borne communication

Vibrations travel through soil, stems, leaves, water surfaces and structures. They can be generated by movement, stridulation, drumming or environmental events. Substrate properties and contact geometry shape transmission. Vibrational communication is distinct from airborne sound and should use its own channel model where it matters.

### 4.7 Electrical communication

Some aquatic animals use electric fields for electrolocation or communication. Electric signals can encode species, identity, sex, status or behavioral state in certain taxa. Water conductivity and geometry strongly affect propagation. This is a specialist capability, not a universal sensory channel.

## 5. Social learning: how individuals acquire information from others

### 5.1 Forms of social learning

Social learning occurs when observing or interacting with others changes learning or behavior. Mechanisms include:
- local or stimulus enhancement;
- observational conditioning;
- imitation;
- emulation of outcomes;
- response facilitation;
- social facilitation;
- teaching or active information provision;
- copying of action sequences;
- socially guided exploration.

These mechanisms differ in cognitive demands and fidelity. Copying a location is not the same as copying an action; copying an outcome is not the same as reproducing a motor sequence.

A 2025 review describes a growing methodological toolkit for identifying social learning and culture in nonhuman animals, including controlled experiments, seeded diffusion studies, group comparisons, cross-generational transmission, camera traps, passive acoustics, tags, AI-assisted analysis and simulations [9].

### 5.2 Learning from whom?

Social learning strategies can be biased by:
- familiarity or kinship;
- age and experience;
- success or payoff;
- prestige/status;
- majority frequency;
- demonstrator reliability;
- similarity or similarity of needs;
- spatial proximity;
- direct interaction history.

A 2025 review of payoff-biased and prestige-biased learning argues that indirect biases may sometimes lead animals to adopt maladaptive information, and that how nonhuman species mitigate these risks remains unclear [10]. Therefore copying the most successful-looking individual is not always optimal.

### 5.3 Copying versus individual learning

Individual learning can be costly and risky. Social learning can reduce search costs but can transmit errors. A 2024 experimental synthesis reports diverse taxa acquiring copies of novel actions from others that were not achieved through individual learning, challenging claims that such copying is uniquely human [11].

A model should compare:
\[
V_{social}=E[benefit]-C_{observation}-C_{copying}-R_{error}
\]
with:
\[
V_{individual}=E[benefit]-C_{exploration}-C_{trial}-R_{failure}
\]
The learner may use both routes, depending on uncertainty and opportunity.

### 5.4 Teaching and active information transfer

Teaching requires more than an observer learning in the presence of an expert. Operational definitions typically require the knowledgeable individual to modify behavior in a way that incurs a cost or provides a benefit, and the learner to acquire knowledge faster or more effectively. Teaching is not widespread or equally established across taxa. Seedrift should not label all parental guidance as teaching.

### 5.5 Developmental windows and sensitive periods

Some behaviors are learned most effectively during specific developmental windows. Song learning in birds is a prominent example, with sensory exposure, practice, feedback and social context. Juvenile route learning, prey recognition and social conventions may also be age-sensitive. Profiles should define learning rates and windows rather than assume lifelong equal plasticity.

## 6. Traditions, culture and cultural evolution

### 6.1 Operational definition of animal culture

A useful operational definition is group-variable behavior patterns maintained over time by social learning. Cultural traits can include foraging techniques, vocal dialects, migration routes, tool use, prey handling, social customs and habitat use.

A 2024 Oxford reference describes animal culture as behavior learned from others and repeatedly transmitted within or across generations, while emphasizing comparative caution about how nonhuman culture relates to human cultural systems [12]. Culture need not require language or symbolic institutions.

### 6.2 Evidence and inference

Behavioral variation between populations does not by itself prove culture. Differences may arise from genetics, ecology, individual learning or sampling. Stronger inference combines:
- controlled social-learning experiments;
- diffusion experiments;
- longitudinal observation;
- cross-population comparisons;
- genetic and environmental controls;
- developmental transmission studies;
- network-aware statistical analysis.

The 2025 methodological review highlights diffusion analysis, group-level behavioral variation, cross-generational transmission and emerging remote-sensing methods [9].

### 6.3 Cumulative culture and open-endedness

Cumulative cultural evolution involves iterative modification and retention of innovations, producing solutions that exceed what individuals could readily invent alone. The extent of cumulative culture in nonhuman animals remains debated, partly because experimental criteria are demanding.

A 2026 review argues that simpler mechanisms in social animals, including collective insect systems, may support cumulative improvements, while noting that few experiments meet all strict criteria for demonstrating cumulative cultural evolution [13]. A 2025 perspective argues that cumulative change and high-fidelity transmission are not uniquely human; it proposes that human cultural distinctiveness may lie more in open-ended scope than in cumulative change alone [14].

For Seedrift, cultural sophistication should be a continuum of capabilities and network dynamics, not a binary human/nonhuman switch. A colony may improve nest construction through repeated local feedback without any individual possessing a complete representation of the structure.

### 6.4 Cultural drift, innovation and loss

Traditions can spread, stabilize, fragment, mutate, disappear or be reinvented. Their dynamics depend on:
- innovation rate;
- copying fidelity;
- network connectivity;
- population size and turnover;
- demonstrator availability;
- environmental payoff;
- demographic bottlenecks;
- group fission and migration;
- memory and developmental learning.

A tradition can persist even when maladaptive, especially if social conformity or limited alternatives sustain it. Conversely, a beneficial practice can disappear if knowledgeable individuals die or a group fragments.

### 6.5 Gene-culture coevolution

Socially transmitted behavior changes selection pressures. Genetic traits can influence learning capacity, sensory systems, life history and social tolerance; cultural practices can alter diet, habitat use, mating and survival. These reciprocal effects create gene-culture coevolution. The direction is not predetermined and can vary across populations and time.

Seedrift's evolutionary systems should treat culturally transmitted behavior as an additional inheritance pathway, distinct from genes and epigenetic state, while allowing interactions among them.

## 7. Information networks and social structure

### 7.1 Social graphs

Represent individuals as nodes and relationships as weighted, typed edges. Edges can encode affiliation, kinship, grooming, aggression, co-foraging, vocal contact, teaching, route-following or information transfer. These are not interchangeable relations.

A simple adjacency matrix A can represent whether a relation exists, while edge weights W represent interaction strength, frequency, recency or trust. Directed edges are needed when information flows asymmetrically.

### 7.2 Network topology matters

Network structure affects:
- speed and reach of information spread;
- robustness to loss of individuals;
- exposure to misinformation;
- maintenance of group-specific traditions;
- innovation diffusion;
- disease transmission;
- coordination and leadership.

Highly connected individuals can act as bridges between groups. Strong modularity can preserve local traditions but impede diffusion. A network can be resilient to random loss but vulnerable to targeted removal of central individuals.

### 7.3 Social centrality is not universal authority

Degree, betweenness, eigenvector centrality and other measures describe different network properties. A highly connected animal is not necessarily a leader or the most knowledgeable. Leadership can be domain-specific: one individual knows migration routes, another knows food sources, another mediates conflict.

### 7.4 Fission-fusion and network rewiring

Social groups change membership over time. Individuals join, leave, split, reunite and form temporary associations. Networks must therefore be temporal. Static group IDs cannot represent fission-fusion systems adequately. Relationships should decay or strengthen with interaction and may persist after physical separation.

### 7.5 Information cascades and conformity

An information cascade occurs when individuals infer what to do partly from others' actions, potentially ignoring private evidence. This can spread useful discoveries rapidly but also amplify errors. Conformity can stabilize group traditions and reduce costly individual exploration, but may lock a population into maladaptive behavior.

## 8. Ecological information beyond animals

### 8.1 Environmental memory and extended phenotypes

Organisms leave traces that influence future behavior: scent marks, trails, nests, burrows, webs, alarm compounds, feeding scars, caches and altered vegetation. The environment stores information outside the organism. These traces are often called stigmergic or extended environmental memory.

This connects to Seedrift's prior research on ecological memory, environmental DNA, trails and ecosystem engineering. A persistent trace should have an emitter, channel, spatial footprint, decay, receiver set and ecological effect.

### 8.2 Microbiomes as information-mediated communities

Microbes exchange metabolites, signaling compounds, genetic material and environmental modifications. Chemical signaling can regulate biofilm formation, virulence, competence, motility and interspecies interactions. Microbial communities can also respond to gradients and shared metabolic products without direct communication. Do not infer signaling where passive chemistry is sufficient.

### 8.3 Plant and fungal information channels

Plants detect light quality, volatile compounds, touch, herbivory, pathogens, water stress and nutrient status through internal signaling networks. Fungi sense chemical gradients, contact, nutrients and environmental conditions; hyphae connect resource patches and organisms. Shared networks can move resources and potentially signals, but the specificity and ecological generality of interplant signal routing remain uncertain [6–8].

### 8.4 Information in ecological succession

Disturbance leaves legacies: surviving organisms, seed banks, soil chemistry, microbial communities, structural refuges, trails, chemical residues and learned route memories. These legacies influence recolonization and succession. Information can therefore persist across the death of the organism that produced it.

## 9. Information, deception, conflict and manipulation

### 9.1 Deceptive signals

Signals can be deceptive when sender benefits from receiver responding inaccurately. Examples across nature include mimicry, false alarms, deceptive displays and exploitation of receiver biases. Deception can be constrained by repeated interaction, costs, signal verification and receiver skepticism.

### 9.2 Mimicry and signal exploitation

Batesian and Müllerian mimicry illustrate different payoff structures. In Batesian mimicry, a harmless species resembles a harmful one; in Müllerian mimicry, multiple harmful species converge on warning signals. Signal systems can therefore shape community-level recognition and predation.

### 9.3 Eavesdropping and parasitism

Predators, parasites and competitors can exploit communication channels. A signal that benefits its sender and intended receiver may impose costs on third parties. Signal masking, cryptic communication, temporal shifts and channel switching can evolve in response.

### 9.4 Information conflict in social learning

Social learners may copy unreliable or maladaptive demonstrators. Prestige, majority and payoff biases can conflict. A robust learner may combine social evidence with direct observation, but this requires cognitive and sensory capacity. Simpler organisms can use local chemical feedback rather than explicit evaluation.

## 10. Modeling information dynamics in Seedrift

The following architecture is proposed, not currently implemented.

### 10.1 Signal and cue profiles

**SignalProfile**
- modality and physical parameters;
- emission triggers and cost;
- target receiver classes;
- persistence and degradation;
- reliability and context dependence;
- intended and unintended audiences.

**SensoryChannelProfile**
- detection threshold;
- bandwidth/range;
- noise tolerance;
- localization accuracy;
- channel-specific environmental modifiers;
- developmental and state-dependent sensitivity.

**InterpretationProfile**
- recognized signal categories;
- confidence and false-alarm rates;
- state-dependent response thresholds;
- learned associations;
- ambiguity and cue-conflict handling.

### 10.2 Communication event pipeline

1. Source behavior creates an emission event.
2. Channel propagation modifies intensity, spectrum, concentration or vibration.
3. Environmental noise and interference modify detectability.
4. Potential receivers are selected using spatial and modality indexes.
5. Each receiver obtains a noisy observation.
6. Receiver interpretation uses species profile, memory, state and context.
7. Behavior may change: approach, flee, aggregate, call back, ignore, investigate or learn.
8. Social and ecological histories update.

This pipeline prevents the source from directly writing target behavior and avoids omniscient communication.

### 10.3 Chemical and environmental signal fields

Use bounded regional or local fields for persistent chemical cues. Avoid one global high-resolution grid for all compounds. Each field should define diffusion/advection scale, degradation, adsorption, emission sources and receiver sensitivity. Fast local signals may use events; persistent trails and scent marks may use sparse spatial deposits.

### 10.4 Social learning engine

A learner selects a demonstrator or observed behavior based on visibility, network connection, familiarity, payoff, prestige or majority frequency. It then updates a behavioral preference or skill with a fidelity parameter. Learning may be partial, biased or erroneous.

An abstract update:
\[
\theta_i(t+1)=(1-\eta)\theta_i(t)+\eta\,T(\theta_j,context)+\epsilon
\]
where theta is a learned behavior parameter, eta is learning rate, T is a transmission transformation and epsilon is innovation/noise. This supports variation without copying every action exactly.

### 10.5 Tradition and cultural state

Track candidate traditions as:
- behavior identifier;
- group/population scope;
- origin or earliest known adoption;
- current prevalence;
- transmission route;
- confidence/evidence class;
- environmental payoff;
- age and persistence;
- mutation or variant lineage.

Avoid treating every shared behavior as culture. A tradition record should require persistence and plausible social transmission, with evidence class distinguishing direct observation, model inference and emergent approximation.

### 10.6 Network update and boundedness

Maintain sparse local social graphs rather than all-pairs global relations. Update edges from observed interactions, proximity, calls and repeated co-occurrence. Use decay to remove stale low-value edges. Keep separate edge types. Limit graph degree or candidate checks per step for distant populations.

### 10.7 Multi-fidelity information simulation

- **Tier 0:** population-level prevalence of traditions and aggregate signal activity.
- **Tier 1:** representative agents with learned behavior categories and social influence.
- **Tier 2:** dormant individuals retain social relationships, memory and learned strategies in coarse form.
- **Tier 3:** active actors perform detailed sensing, calling, recognition, learning and interaction.

Transitions preserve knowledge and social history summaries. Do not require live nodes for every social connection.

## 11. Integration with existing Seedrift systems

**Acoustics:** current bounded acoustic propagation can supply audibility and obstruction. Add signal repertoires and probabilistic interpretation above it; do not replace the propagation layer.

**Atmosphere:** wind, humidity and gas transport can influence volatile signals. Current regional atmosphere is too coarse for fine turbulent plumes, so local scent effects should be approximated or represented as sparse deposits.

**Fungal ecology and microbial communities:** existing fungal biomass and regional ecological state can become sources/receivers of chemical signaling abstractions. Quorum sensing should remain a local concentration-and-threshold process, not a global population counter.

**Plant and soil systems:** volatile cues, root exudates and mycorrhizal interactions can be modeled with explicit evidence tiers. Do not overstate debated common-network signaling.

**Movement ecology:** calls, scent trails and social observations can influence route choice, group cohesion, foraging and migration. Preserve the separation between cue detection and navigation decision.

**Spatial memory and environmental archives:** learned routes, scent marks, nests, trails and persistent environmental traces should interact, but biological memory and external environmental memory are distinct stores.

**Evolution and life history:** learning capacity, signal production, sensory range, lifespan and social structure can evolve or vary by lineage. Cultural traditions can affect survival and reproductive success and therefore create gene-culture feedback.

**Save/persistence:** persist only significant learned strategies, social ties and tradition summaries; avoid per-frame signal histories. Expire transient events and use deterministic identifiers.

## 12. Calibration and validation

Potential empirical targets:
- call rate, duration, frequency range and propagation distance;
- detection and false-alarm rates under noise;
- group cohesion and response latency;
- signal degradation under wind, humidity and obstruction;
- chemical trail persistence and recruitment response;
- quorum threshold behavior under varying flow and population density;
- social-learning diffusion rate;
- tradition persistence through turnover and group fission;
- network modularity and bridge-node effects;
- frequency of innovation, copying error and tradition loss.

Validation questions:
- Can a receiver detect a signal without recognizing it?
- Can different species interpret the same event differently?
- Do noisy channels create false alarms and missed detections?
- Do signals create costs and eavesdropping risks?
- Can social learning spread both useful and maladaptive behavior?
- Can traditions persist without every individual knowing their origin?
- Do group splits interrupt some information pathways but preserve others?
- Does quorum response depend on local signal concentration rather than only cell count?
- Are plant/fungal communication claims represented with appropriate uncertainty?
- Does the system remain deterministic and bounded at regional scale?

## 13. Evidence boundaries and scientific cautions

1. Animal communication is multimodal and context dependent; avoid reducing it to a one-to-one dictionary.
2. Vocalizations can coordinate group dynamics, but functions and mechanisms remain incompletely known across taxa [2, 3].
3. Social learning is widespread, but identifying its exact mechanism in the wild is methodologically difficult [9].
4. Cultural traditions are not equivalent to cumulative culture; cumulative improvement requires stronger evidence [13, 14].
5. Quorum sensing is well-established microbial signaling, but its ecological outcomes vary with chemistry and context [4, 5].
6. Common mycorrhizal network signal-routing claims are contested; shared soil conditions and diffusion can confound inference [6, 8].
7. Information theory measures statistical information, not semantic understanding or intention.
8. A signal can be honest, deceptive, incidental or exploited.
9. Social networks are temporal and relation-specific, not just group membership lists.
10. Learning and culture are not universal intelligence multipliers; they have costs, biases and failure modes.

## 14. Recommended future implementation sequence

1. Add explicit signal metadata and receiver-side interpretation to existing acoustic events.
2. Add a small set of species-specific call repertoires and social responses.
3. Add persistent chemical trail/scent abstractions with bounded transport and decay.
4. Add social graph summaries for a few representative species.
5. Add simple social learning of foraging or route preferences.
6. Add tradition prevalence and transmission tracking at population level.
7. Add microbial quorum-sensing abstractions only where ecological function justifies them.
8. Add plant volatile neighbor responses with explicit confidence tiers.
9. Add group fission, network rewiring and tradition fragmentation.
10. Calibrate signal budgets, persistence, determinism and ecological consequences.

This is a future dependency sequence, not an instruction to implement now.

## 15. Research-derived design principles

1. Information is observer-relative; do not assign universal meaning to an emission.
2. Separate cue, signal, communication, interpretation and behavior.
3. Model sender, channel, receiver and noise independently.
4. Make signal production and reception costly where biologically appropriate.
5. Support multiple senders, receivers, overhearers and eavesdroppers.
6. Use modality-specific propagation and degradation.
7. Distinguish airborne sound, chemical, substrate vibration and electrical channels.
8. Treat quorum sensing as local signal chemistry, not simple headcount.
9. Keep debated plant/fungal network claims provisional.
10. Model social learning mechanisms separately from the resulting tradition.
11. Allow copying errors, innovation, loss and maladaptive traditions.
12. Use typed temporal social networks rather than static group IDs.
13. Let environmental traces store information outside organisms.
14. Couple information to movement, foraging, predation and reproduction through explicit causal events.
15. Preserve evidence classes and uncertainty in research-derived species profiles.
16. Keep regional information processing bounded and deterministic.

## 16. Sources

[1] Tanner, J. C. & Pfennig, K. S. (2026). *Exploding the Dyad: Animal Communication in Multiple Dimensions*. Annual Review of Ecology, Evolution, and Systematics 57:127–150. https://doi.org/10.1146/annurev-ecolsys-102723-051605

[2] *Vocal communication in corvids: a systematic review* (2025). Animal Behaviour 221, 123073. https://doi.org/10.1016/j.anbehav.2024.123073

[3] *Exploring the role of vocalizations in regulating group dynamics* (2024). Review article. https://pubmed.ncbi.nlm.nih.gov/38768197/

[4] Ruan, Q. et al. (2026). *Microbial quorum sensing: Mechanisms, applications, and challenges*. Biotechnology Advances. https://doi.org/10.1016/j.biotechadv.2025.108733

[5] Coolahan, M. & Whalen, K. E. (2025). *A review of quorum-sensing and its role in mediating interkingdom interactions in the ocean*. Communications Biology 8, 179. https://doi.org/10.1038/s42003-025-07608-9

[6] *Systematic mapping of experimental approaches to studying common mycorrhizal networks in arbuscular mycorrhiza* (2024). Plants, People, Planet. https://doi.org/10.1002/ppp3.10618

[7] *Harnessing plant-to-plant signalling via common mycorrhizal networks for enhanced community-level resistance in crops* (2026). Review. https://pubmed.ncbi.nlm.nih.gov/41913497/

[8] *The Internet of Plants: Re-Imagining Plant Signalling Networks Through an Information-and-Communication Theory Lens* (2026). https://journals.sagepub.com/doi/10.1177/1934578X261455751

[9] *The growing methodological toolkit for identifying and studying social learning and culture in non-human animals* (2025). Review. https://pubmed.ncbi.nlm.nih.gov/40308147/

[10] *Do nonhuman animals copy successful and prestigious models? Disentangling payoff-biased transmission across taxa* (2025). Animal Behaviour 219, 123018. https://doi.org/10.1016/j.anbehav.2024.10.032

[11] *Diverse species readily acquire copies of novel actions from others that are not achieved through individual learning* (2024). Animal Behaviour 216, 85–96. https://doi.org/10.1016/j.anbehav.2024.08.001

[12] *Animal Cultures* (2024). Oxford Bibliographies. https://academic.oup.com/reference/62334/reference-article-abstract/561724692

[13] *Animal cumulative culture through changing environments* (2026). Trends in Ecology & Evolution 41(6), 527–540. https://doi.org/10.1016/j.tree.2026.03.003

[14] Morgan, T. J. H. & Feldman, M. W. (2025). *Human culture is uniquely open-ended rather than uniquely cumulative*. Nature Human Behaviour 9, 28–42. https://doi.org/10.1038/s41562-024-02035-y

[15] Whiten, A. (2021). *Cultural Evolution in Animals*. Annual Review of Ecology, Evolution, and Systematics. https://doi.org/10.1146/annurev-ecolsys-110218-025040

[16] *Animal cultures matter for conservation, but also to animals* (2026). Learning & Behavior 54, 163–179. https://doi.org/10.3758/s13420-025-00700-4

---
**Project boundary:** Research and proposed architecture only. No gameplay scripts, scenes, resources, tests, parser checks, audits, pull requests, merges or main-branch changes were made.
