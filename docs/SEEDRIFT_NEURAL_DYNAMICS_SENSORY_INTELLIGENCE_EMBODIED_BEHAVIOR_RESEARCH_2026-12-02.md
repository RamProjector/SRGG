# Seedrift Neural Dynamics, Sensory Intelligence and Embodied Behavior Research — 2026-12-02

**Scope:** Evolution of sensory systems and nervous systems; excitable membranes and ion channels; neural dynamics and central pattern generators; sensorimotor feedback; multisensory integration; embodied control; learning and memory; active sensing; decision-making under uncertainty; collective intelligence; and bioelectric communication beyond neurons.

**Status:** Research and architecture guidance only. This document does not claim Seedrift has a neural network, learning system, nervous-system evolution model, cognitive architecture, or biologically validated sensory simulation. It proposes a hierarchy of bounded behavioral systems appropriate to a simulation game.

## 1. Intelligence is embodied closed-loop control

An organism does not first build a complete internal description of the world and then act on it. It senses through a particular body, moves through a physical environment, and receives sensory consequences of its own actions. Body shape, inertia, locomotor limits, sensor placement, metabolic cost, and environmental coupling constrain what information is available and what actions are possible.

A useful loop is:
1. physical environment and internal physiology produce sensory signals;
2. sensors transduce selected physical variables into receptor activity;
3. neural or distributed control dynamics combine current input with internal state;
4. motor commands alter muscles, appendages, cilia, or cellular effectors;
5. movement changes the environment and subsequent sensory input.

This is not merely a software design preference. It is a physical constraint: an organism cannot respond to information it cannot sense, and its action changes the conditions of future sensing. The 2026 review *Embodied Computation* explicitly examines when the body cannot be abstracted away from neural computation. For Seedrift, do not implement creature intelligence as an omniscient decision tree detached from locomotion, sensory occlusion, energy, and body dynamics.

## 2. Sensory systems predate centralized nervous systems

Touch, temperature, and light receptors have evolutionary histories that can predate multicellularity and nervous systems. Chemoreceptor families have undergone lineage-specific expansions and contractions associated with differing chemical environments. Sensory innovation can therefore occur without a centralized brain.

The 2024 review *Evolution of Sensory Receptors* surveys major receptor families and identifies ancestral sensory toolkits and repeated evolutionary recruitment of receptor families. This suggests that Seedrift should permit sensory specialization before neural centralization.

Possible evolutionary sequence is not a universal ladder:
- environmental sensitivity in individual cells;
- receptor-mediated taxis and local response;
- multicellular coordination through chemical/electrical signals;
- excitable cells and long-range conduction;
- distributed nerve nets or local ganglia;
- centralized integration in some lineages;
- specialized sensory organs and predictive control.

Some lineages may retain distributed control or evolve novel arrangements. Do not treat a centralized brain as the inevitable endpoint of evolution.

## 3. Sensory transduction: physical signal to biological state

A sensory receptor converts a physical or chemical stimulus into a cellular response. The transduction mechanism depends on the modality:
- mechanosensation: force, strain, vibration, pressure, flow, substrate contact;
- chemosensation: ligand binding, concentration gradients, pH, redox state, volatile molecules;
- photoreception: photon absorption and photochemical state changes;
- thermosensation: temperature-dependent channel or reaction kinetics;
- electroreception: electric fields or potential gradients;
- magnetoreception: mechanisms remain diverse and incompletely resolved across taxa;
- proprioception: body configuration, muscle stretch, joint state, load and movement.

A generic receptor model can use a saturating response:
\[
r(s)=r_{\max}\frac{s^n}{K^n+s^n}
\]
where s is stimulus intensity, K a half-response scale, and n a cooperativity parameter. This is a phenomenological response curve, not a universal molecular mechanism.

For dynamic stimuli, receptor adaptation matters. One simple high-pass/adaptation approximation is:
\[
\tau_a\dot a=s-a,\qquad r=\phi(s-\alpha a)
\]
where a is a slowly adapting baseline. This captures reduced response to sustained stimulation, but real adaptation can involve multiple timescales, gain control, and modality-specific dynamics.

A crucial design rule: sensor output should depend on the physical stimulus after attenuation, occlusion, geometry, noise, and adaptation—not on hidden world-state labels.

## 4. Sensory ecology and the information available to an organism

A sensory modality is useful only relative to the environment and the organism's morphology. Chemical signals depend on advection, diffusion, degradation, and turbulence. Sound depends on frequency, medium, geometry, and obstruction. Vision depends on illumination, wavelength, scattering, occlusion, and angular resolution. Touch depends on contact geometry and material mechanics.

The environment defines an information channel. A simplified channel capacity bound is:
\[
C=B\log_2(1+S/N)
\]
where B is bandwidth and S/N signal-to-noise ratio. This equation is an idealized communication bound, not a direct biological sensory-capacity formula. It is useful conceptually: more receptors do not guarantee more usable information when signals are noisy, correlated, or energetically expensive to process.

Seedrift should model sensory range as a consequence of medium and sensor properties, not as a fixed radius independent of weather, terrain, or source intensity.

## 5. Neural excitability and ion-channel evolution

Neuronal electrical excitability depends on ion channels and membrane properties. Voltage-gated channels are not exclusive to neurons; excitable and signaling mechanisms have deep evolutionary roots in other cell types. A 2025 Nature Communications study compared voltage-gated ion-channel complements across 623 organisms and reported that ion-channel diversity and restricted recruitment—not simply raw channel count—were associated with neuronal complexity. Cell-type-restricted channel expression predated nervous systems.

A minimal conductance-based membrane equation is:
\[
C_m\frac{dV}{dt}=I_{\mathrm{ext}}-\sum_k g_k(V-E_k)
\]
where C_m is membrane capacitance, V membrane potential, g_k conductance, and E_k reversal potential. Real conductances depend on voltage, time, ligand binding, and channel state. The Hodgkin–Huxley family adds gating variables; reduced integrate-and-fire models may be sufficient for large-scale behavior.

Important consequences:
- membrane potential is a state variable, not a binary on/off flag;
- refractory periods constrain spike timing;
- channel kinetics create characteristic response times;
- energy is required to restore ionic gradients;
- network activity depends on excitation, inhibition, coupling, and neuromodulation.

Do not simulate detailed ionic currents for every distant creature. Use detailed conductance models only for small, local populations where the question requires them.

## 6. Nervous systems as dynamical systems

Neural circuits are not simply static wiring diagrams. Their activity evolves through coupled excitatory, inhibitory, intrinsic, and modulatory processes. Endogenous oscillations and pacemaker activity likely appeared early in nervous-system evolution and can coordinate organism-scale behavior and internal state.

The 2024 review *Dynamics of Neural Activity in Early Nervous System Evolution* argues for comparing nervous systems as continuously evolving dynamical systems, including intrinsic activity, oscillations, neuromodulation, and central pattern generators. This is a useful frame for Seedrift: behavior can emerge from internal rhythms interacting with sensory inputs, rather than every action requiring a discrete high-level decision.

A generic rate model:
\[
\tau_i\dot x_i=-x_i+\phi\left(\sum_jw_{ij}x_j+I_i+b_i\right)
\]
where x_i is activity, w_ij coupling, I_i sensory input, b_i bias, and phi a nonlinear activation. Excitatory/inhibitory populations, adaptation, and delays can produce richer dynamics.

A small network can show fixed points, oscillations, multistability, and bifurcations. These transitions can correspond to changes between rest, alertness, rhythmic locomotion, escape, or feeding modes. Do not assume all neural systems operate near a universal critical point; criticality claims are debated and require specific measurements.

## 7. Central pattern generators and sensorimotor control

Central pattern generators (CPGs) are neural circuits capable of producing rhythmic motor patterns without requiring a rhythmic sensory command for every cycle. Sensory feedback modulates, entrains, and corrects those patterns. This provides a mechanism for locomotion, swimming, breathing, and other rhythmic actions.

A reduced oscillator may be represented by phase:
\[
\dot\theta=\omega+Z(\theta)I_{\mathrm{sens}}
\]
where omega is intrinsic angular frequency and Z is a phase-response function describing how sensory input shifts the cycle.

A pair of coupled oscillators can represent left/right or segmental coordination. Coupling strength, phase delay, and sensory feedback determine gait stability. More detailed models may use mutually inhibitory neurons or conductance-based circuits.

The 2025 Annual Review *Sensory Feedback and the Dynamic Control of Movement* emphasizes that proprioceptive and exteroceptive feedback are integrated with descending pathways and local pattern-generating circuits. Thus, do not treat locomotion as a motor animation that is independent of ground contact, load, slipping, or body state.

## 8. Proprioception and body-state estimation

Proprioception provides information about body configuration, muscle stretch, joint position, load, and movement. It is essential for controlling actions when vision is unavailable or delayed. Mechanosensory feedback also contributes to balance, posture, and locomotor correction.

A minimal controller can estimate body state from noisy sensors:
\[
\hat x_{t+1}=f(\hat x_t,u_t)+K_t(y_t-h(\hat x_t))
\]
This resembles a state estimator: prediction from the current model is corrected by sensory residual. It is not a claim that biological nervous systems literally implement a Kalman filter.

For Seedrift, creature locomotion should feed back contact forces, foot placement error, body orientation, speed, and joint/appendage state. Ground collision and surface traction should influence motor output. This connects to the existing terrain collision and physical-material research.

## 9. Multisensory integration and temporal alignment

Vision, hearing, touch, smell, and proprioception operate with different latencies, spatial ranges, and noise characteristics. The nervous system must decide whether signals arise from the same event, whether one modality is more reliable, and how to combine asynchronous evidence.

A reliability-weighted estimate for independent Gaussian measurements is:
\[
\hat s=\frac{\sum_i s_i/\sigma_i^2}{\sum_i1/\sigma_i^2}
\]
where sigma_i is the uncertainty of modality i. This is a useful idealized baseline; real sensory integration also uses correlations, priors, temporal synchrony, context, and causal inference.

The 2024 Nature Reviews Neuroscience perspective on multi-timescale neural dynamics describes oscillatory power, phase resetting, phase-amplitude coupling, and dynamic connectivity as candidate mechanisms for multisensory integration. The practical lesson is that signal timing matters: two signals that arrive together may be integrated differently from signals separated in time.

For Seedrift, use explicit sensor timestamps, confidence, latency, and source identity. Avoid simply averaging all sensory channels.

## 10. Active sensing and information-seeking movement

Organisms do not only receive information; they move to acquire it. Turning the head, orienting an antenna, sniffing, touching, changing altitude, pausing, or moving toward/away from a source can improve information quality.

Active sensing creates a control problem: choose an action that balances immediate task value, energy cost, risk, and expected information gain. A generic objective is:
\[
a^*=\arg\max_a\left[\mathbb E(U\mid a)+\beta\,\mathbb E(\Delta I\mid a)-\lambda E(a)-\rho R(a)\right]
\]
where U is task utility, Delta I information gain, E energy cost, and R risk. This is a design abstraction, not a universal neural objective.

Examples:
- a predator changes its approach angle to reduce visual occlusion;
- a grazer samples wind direction to locate a chemical plume;
- a moth changes flight path when signal reliability falls;
- a creature pauses to listen when movement noise masks distant sounds.

The action must change the sensor geometry or signal quality; otherwise it is not active sensing.

## 11. Sensory prediction and reafference

Movement creates predictable sensory consequences. Organisms can distinguish self-generated input (reafference) from externally generated input (exafference), attenuating expected feedback while remaining responsive to unexpected events. This helps prevent self-generated movement from overwhelming detection of new stimuli.

A 2025 review *Suppressing Sensation during Action across Species and Sensory Modalities* distinguishes temporally precise reafference attenuation from broader sensory gating. These mechanisms are not identical.

A minimal implementation can store a short-horizon prediction of expected sensory change from the motor command and compare it with actual input:
\[
e_t=y_t-\hat y_t^{\mathrm{self}}
\]
The residual e_t can receive increased salience when it deviates from predicted self-generated input. Do not suppress all sensory input during movement; unexpected collision, predator cues, or terrain changes must remain detectable.

## 12. Learning, plasticity and memory

Learning changes future behavior based on experience. It can occur through several mechanisms:
- habituation and sensitization;
- associative conditioning;
- reinforcement learning;
- synaptic plasticity;
- developmental plasticity;
- spatial memory and navigation;
- social learning and information transfer.

A simple reinforcement update:
\[
Q(s,a)\leftarrow Q(s,a)+\alpha[r+\gamma\max_{a'}Q(s',a')-Q(s,a)]
\]
is a computational abstraction. It can support bounded adaptation but does not reproduce biological synaptic mechanisms or guarantee realistic animal learning.

A more biologically grounded synaptic rule may include pre/post-synaptic activity, eligibility traces, neuromodulatory reward signals, and homeostatic scaling. Learning should have costs and limits: memory capacity, interference, decay, exploration risk, and metabolic expense.

For Seedrift, start with small behavioral memories (safe shelter, food source, recent threat direction, successful path) rather than a general-purpose brain. Use persistent memory only when it changes future choices and can be represented in save data.

## 13. Decision-making under uncertainty

A creature rarely has complete information. Decisions should combine incomplete evidence, internal drives, risk, and changing opportunity. A utility or evidence-accumulation model can represent decisions without claiming full cognition.

A drift-diffusion abstraction:
\[
dx=\mu\,dt+\sigma\,dW_t
\]
accumulates noisy evidence until a threshold is reached. It is useful for two-choice decisions with noisy evidence, but not a universal model of all behavior.

A practical creature controller can use:
- urgency (hunger, fear, injury, reproduction);
- confidence in sensory evidence;
- expected travel cost;
- hazard exposure;
- social context;
- memory of outcomes;
- action persistence and switching cost.

Avoid instant switching between goals on every new stimulus. Hysteresis, commitment windows, and threshold differences prevent jitter. But excessive commitment can cause perseveration; allow urgent threats to interrupt.

## 14. Distributed nervous systems and evolutionary alternatives

Nerve nets and distributed neural architectures are not simply failed brains. They can provide diffuse conduction, broad coordination, and flexible local responses. A 2026 review *Revisiting Nerve Nets* discusses mesh-like neural organization, non-synaptic volume transmission, and syncytial nerve nets as enduring coordination strategies. A 2025 review on deep evolutionary roots of nervous systems highlights neurons' role in long-distance communication, movement coordination, and learning while emphasizing deep evolutionary context.

Seedrift should support multiple nervous-system architectures:
- no centralized nervous system, using cell-level signaling and local reflexes;
- diffuse nerve net;
- segmented or repeated ganglia;
- distributed local controllers with a coordinating hub;
- centralized nervous system with specialized sensory processing.

These are alternative architectures with different communication costs, fault tolerance, latency, and control capacity. A centralized controller may coordinate distant body parts efficiently but creates a hub dependency; a distributed network can degrade more gracefully but may struggle with global coordination.

## 15. Bioelectric signaling beyond neurons

Membrane potentials and ion fluxes are not exclusive to neurons. Non-neural cells can generate and perceive bioelectric inputs, and electrical coupling can influence cell migration, tissue growth, and morphogenesis. The 2025 Annual Review *Bioelectricity in Morphogenesis* surveys membrane potential, ion channels, ionic currents, surface charge, and electrotaxis in developmental contexts.

A 2025 review of bioelectronic tools describes evidence and measurement approaches for electrical signaling across kingdoms, including bacteria, plants, fungi, and other systems. This broadens the possible evolutionary foundations of information processing: electrical signaling may coordinate cell networks before neuron-like specialization.

Important caveat: observing electrical activity does not establish cognition or a nervous system. Bioelectricity can regulate physiology, growth, or coordination without implying subjective experience or human-like intelligence.

## 16. Collective sensing and group decision-making

Groups can distribute sensing and decision-making across individuals. Information propagation depends on spatial position, local interaction rules, individual knowledge, and movement. A group can collectively detect a threat or choose a direction even when no individual has complete information.

The 2025 Annual Review *The Physics of Sensing and Decision-Making by Animal Groups* reviews consensus dynamics, excitation-inhibition models, information propagation, self-propelled particles, and crowding effects. A 2025 Nature Communications article *Collective Intelligence in Animals and Robots* discusses collective sensing and decision-making emerging from local interactions.

Useful mechanisms:
- quorum thresholds;
- weighted neighbor influence;
- leader/follower asymmetry;
- informed minority effects;
- confidence-weighted consensus;
- spatial signal propagation;
- role specialization and memory distribution.

A group consensus is not always optimal. Social amplification can spread misinformation, panic, or maladaptive movement. Model information quality, source reliability, network topology, and the cost of following.

## 17. Neural and behavioral energy budgets

Neural activity is metabolically expensive. Ion gradients must be restored; synaptic transmission, neurotransmitter recycling, membrane maintenance, and neural growth consume resources. Increased sensory acuity or neural processing capacity can therefore carry energetic and developmental costs.

A reduced energy budget may be:
\[
E_{\mathrm{neural}}=E_{\mathrm{baseline}}+c_sN_s+c_aA+c_mM
\]
where N_s is active sensor count, A activity level, and M memory/plasticity maintenance. This is an effective game model, not a measured universal metabolic law.

The cost should influence evolutionary tradeoffs: more sensors can improve detection but increase maintenance; centralized processing can reduce some coordination costs while increasing hub and tissue costs; distributed systems can incur communication and redundancy costs.

## 18. Information processing, causality and interpretability

A behavior system should preserve causal traceability. For each action, it should be possible to identify:
- which sensors produced the evidence;
- what attenuation/noise/adaptation was applied;
- which internal state and memory were relevant;
- what competing goals existed;
- why the selected action won;
- what motor command was generated;
- what sensory feedback followed.

Do not create a black-box “intelligence score.” Keep a small interpretable state vector and log meaningful transitions. This makes emergent behavior debuggable and supports deterministic reproduction.

For deterministic simulation, use seeded noise streams per creature and subsystem. Do not allow rendering frame rate or entity iteration order to alter the learning outcome.

## 19. Seedrift architecture proposal

Separate responsibilities:
- **SensoryTransduction:** modality-specific receptor response, adaptation, saturation, noise, and latency.
- **SensoryEnvironment:** propagation, occlusion, attenuation, and medium coupling.
- **BodyStateEstimator:** proprioception, posture, load, and movement estimates.
- **NeuralDynamics:** reduced excitatory/inhibitory state, oscillators, and local circuit dynamics.
- **MotorPatternGenerator:** rhythmic locomotion and coordinated appendage patterns.
- **SensorimotorController:** closed-loop control with physical feedback.
- **MultisensoryIntegrator:** timestamp alignment, reliability, and causal grouping.
- **ActiveSensingPlanner:** actions selected partly to improve future information.
- **PredictiveFeedback:** expected reafference and unexpected residual detection.
- **BehaviorMemory:** bounded learned locations, outcomes, and threat associations.
- **DecisionLayer:** needs, evidence, risk, utility, hysteresis, and interruption.
- **CollectiveInformation:** neighbor communication, consensus, and group-level sensing.
- **NeuralEnergyBudget:** maintenance and activity costs.
- **BehaviorTrace:** inspectable evidence-to-action causal chain.

These should not replace the existing creature AI wholesale. They can be introduced incrementally behind the current behavior interface, with explicit performance tiers for active, distant, and dormant creatures.

## 20. Multirate simulation strategy

Different processes require different update rates:
- fast: collision response, reflexes, contact and balance corrections;
- medium: sensor sampling, locomotor phase, local neural dynamics;
- slower: goal selection, memory consolidation, social coordination;
- very slow: neural architecture evolution, sensory specialization, learning traits.

Use event-driven updates for rare changes and fixed-step integration for dynamics that require stable timing. A distant creature should not run a detailed neural simulation. Its high-level state can be advanced with a coarse stochastic or deterministic behavioral model, while preserving the variables needed for consistent reactivation.

This aligns with existing Seedrift regional/dormant simulation principles, but it requires a careful boundary between active creature control and coarse offscreen state advancement. Do not disable physics callbacks while AI and movement remain coupled without refactoring.

## 21. Implementation tiers

**Tier 0 — sensor realism:** modality-specific range, attenuation, occlusion, noise, adaptation, and timestamps. No neural simulation.

**Tier 1 — closed-loop locomotion:** proprioceptive/body-state feedback, contact-aware movement, reflexes, and stable motor patterns.

**Tier 2 — internal dynamical states:** simple oscillators, arousal/alertness, excitation-inhibition, and mode transitions.

**Tier 3 — multisensory and predictive control:** reliability-weighted integration, reafference prediction, and active sensing.

**Tier 4 — bounded learning and memory:** habituation, simple reinforcement, spatial memory, and outcome-based behavior adaptation.

**Tier 5 — social and collective intelligence:** information propagation, consensus, informed individuals, and group decision-making.

**Tier 6 — evolutionary nervous-system diversity:** lineage-specific sensory receptors, diffuse nets, ganglia, centralized control, and energetic tradeoffs.

These are optional research tiers, not a required evolutionary ladder or an implementation claim.

## 22. Validation scenarios

If implementation is explicitly authorized:
- verify receptor response curves, saturation, adaptation, and modality-specific latency;
- verify sensory ranges under wind, rain, terrain occlusion, and material obstruction;
- compare membrane/oscillator models against analytic and reference dynamics;
- verify refractory periods and bounded neural activity;
- test CPG phase stability under changing speed and load;
- introduce ground slip or limb contact perturbations and measure corrective feedback;
- test multisensory fusion with independent, correlated, and delayed signals;
- verify self-generated sound/motion is attenuated only when predicted, while unexpected events remain salient;
- test active sensing where movement genuinely improves signal quality;
- compare learning with and without energy/memory limits;
- test decision hysteresis, urgent interruption, and uncertainty;
- compare diffuse and centralized control under communication delay and node failure;
- test collective consensus with misinformation, noisy individuals, and spatially separated groups;
- verify neural energy use remains within modeled metabolic supply;
- ensure offscreen approximation preserves behaviorally important state;
- record deterministic replay across different render frame rates.

## 23. Research findings and limits

- Sensory systems and receptor families can predate neurons and centralized nervous systems.
- Neuronal excitability emerged from older cellular electrical machinery; channel diversity and deployment matter more than raw channel count alone.
- Neural systems are dynamical, with intrinsic rhythms, modulatory state, and pattern-generating circuits.
- Movement depends on sensory feedback and body mechanics, not just feedforward motor commands.
- Multisensory integration is sensitive to timing, uncertainty, and causal relationships.
- Organisms actively move to improve information quality.
- Predicted self-generated sensory feedback can be treated differently from unexpected external events.
- Learning can be modeled at multiple levels, but simple reinforcement rules are abstractions rather than complete biological accounts.
- Distributed nerve nets are viable organizational forms, not merely incomplete centralized brains.
- Bioelectric signaling occurs outside nervous tissue and should not be conflated with cognition.
- Group intelligence can emerge from local information exchange, but groups can also amplify errors.

The strongest design implication for Seedrift is to build intelligence from physically grounded sensing, body feedback, internal dynamics, memory, and social information—not from omniscient scripted behavior.

## 24. Source notes

- Valencia-Montoya, Pierce & Bellono (2024), *Evolution of Sensory Receptors*, Annual Review of Cell and Developmental Biology 40:353–379 — evolutionary origins and diversification of sensory receptor families. DOI: 10.1146/annurev-cellbio-120123-112853.
- Kennedy & Weissbourd (2024), *Dynamics of neural activity in early nervous system evolution*, Current Opinion in Behavioral Sciences 59:101437 — endogenous neural dynamics, oscillations, pacemakers, and central pattern generators. DOI: 10.1016/j.cobeha.2024.101437.
- Senkowski & Engel (2024), *Multi-timescale neural dynamics for multisensory integration*, Nature Reviews Neuroscience 25:625–642 — oscillatory and dynamic mechanisms of multisensory integration. DOI: 10.1038/s41583-024-00845-7.
- Chase & Peleg (2025), *The Physics of Sensing and Decision-Making by Animal Groups*, Annual Review of Biophysics 54:329–351 — group sensing, consensus, information propagation, and collective decisions. DOI: 10.1146/annurev-biophys-061824-110733.
- Davila-Velderrain & van Giesen (2025), *Voltage-gated ion channel diversity underlies neuronal excitability and nervous system evolution*, Nature Communications 16:11534 — comparative ion-channel evolution across 623 organisms. DOI: 10.1038/s41467-025-66641-8.
- Goulding, Bollu & Büschges (2025), *Sensory Feedback and the Dynamic Control of Movement*, Annual Review of Neuroscience 48:405–423 — proprioceptive/exteroceptive feedback and motor control. DOI: 10.1146/annurev-neuro-112723-042229.
- Sachkova, Modepalli & Kittelmann (2025), *The Deep Evolutionary Roots of the Nervous System*, Annual Review of Neuroscience 48:311–329 — deep evolutionary origins and comparative nervous-system organization. DOI: 10.1146/annurev-neuro-112723-040945.
- Nunes & Barriga (2025), *Bioelectricity in Morphogenesis*, Annual Review of Cell and Developmental Biology 41:187–208 — non-neural bioelectric signaling, membrane potentials, ion channels, and morphogenesis. DOI: 10.1146/annurev-cellbio-101323-032747.
- Couzin (2025), *Collective intelligence in animals and robots*, Nature Communications 16:9574 — distributed collective sensing and decision-making. DOI: 10.1038/s41467-025-65814-9.
- Haimerl, Rodrigues & Paton (2025), *Time, Control, and the Nervous System*, Annual Review of Neuroscience 48:465–489 — temporal structure and control in nervous systems. DOI: 10.1146/annurev-neuro-112723-025348.
- Stine & Jazayeri (2025), *Control Principles of Neural Dynamics Revealed by the Neurobiology of Timing*, Annual Review of Neuroscience 48:43–63 — timing and neural control principles. DOI: 10.1146/annurev-neuro-091724-015512.
- *Suppressing Sensation during Action across Species and Sensory Modalities* (2025/26) — reafference attenuation and sensory gating across modalities.
- *Revisiting nerve nets: functional organization and evolutionary implications* (2026) — nerve-net organization, volume transmission, and distributed coordination.
- *Embodied Computation: How Does Embodiment Impact Sensorimotor and Cognitive Processing?* (2026) — body/environment coupling in neural computation.

## 25. Integration with prior Seedrift research

This document extends evolutionary individuality, microbial ecology, active matter, mechanochemistry, acoustics, creature locomotion, and multirate simulation. It proposes a scale bridge from environmental fields to sensory receptors, internal dynamics, motor behavior, social information, and evolutionary change. Existing acoustic propagation can provide one sensory channel, while atmospheric chemistry, light, terrain, and collision/traction systems can provide others. The creature AI should consume only physically accessible sensory outputs, not direct global environmental state. Offscreen simulation should preserve learned locations, current drives, social commitments, and locomotor/physiological state without simulating a full neural network.
