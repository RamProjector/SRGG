# Seedrift Neural Information, Predictive Perception and Cognitive Navigation Research — 2026-12-02

**Status:** Research synthesis only. No gameplay implementation, test, parser check, performance audit, or validation was run for this document.  
**Scope:** Information theory and neural codes; attention and selection; predictive processing and uncertainty; memory encoding/consolidation; spatial cognition and navigation; neural synchrony; metabolic and physical limits on biological computation.  
**Engine context:** Godot 4.3, Compatibility renderer. Recommendations are conceptual architecture guidance, not claims about existing runtime behavior.

## 1. Executive synthesis

A biologically plausible perception-and-cognition model should not be implemented as a single “brain” score or universal neural network. Evidence supports a layered, embodied information system:

1. Sensors transduce physical variables into noisy signals with different latency, range, adaptation, and energy costs.
2. Neural populations encode selected features and uncertainty; information is distributed across activity patterns rather than stored in one scalar.
3. Attention allocates limited processing to behaviorally relevant signals, influenced by goals, salience, arousal, and movement.
4. Internal models can generate expectations, but predictive-processing theories remain heterogeneous and are not universally established as a complete explanation.
5. Memory is selective and reconstructive. Encoding, retrieval, local synaptic change, and systems consolidation are distinct processes.
6. Navigation combines self-motion integration, landmarks, directional information, and learned environmental structure; the balance changes with species and context.
7. Neural rhythms may coordinate communication, but synchrony is not a universal explanation of cognition and correlation alone does not establish causal routing.
8. Energy, wiring, noise, finite sampling, and plasticity costs constrain what can be computed and learned.

For Seedrift, the most useful result is a bounded, uncertainty-aware perception and memory architecture coupled to actual sensor physics, locomotion, ecology, and regional simulation. It should produce observable behavior without pretending to reproduce human consciousness.

## 2. Information theory and neural coding

### 2.1 What is encoded?

A sensory system does not transmit the world in full. It maps a high-dimensional physical state into a limited neural signal. A useful formalization is:

- World state: X
- Sensory measurement: Y
- Neural activity/population response: R
- Behaviorally relevant variable: Z

The system may preserve information about Z while discarding irrelevant detail in X. Mutual information

\[
I(X;R)=\sum_{x,r}p(x,r)\log_2\frac{p(x,r)}{p(x)p(r)}
\]

measures statistical dependence, not semantic understanding. A high value does not prove that a representation is useful for a particular task.

A task-specific objective can instead consider I(Z;R), decoder error, decision loss, latency, and metabolic cost together. The data-processing inequality also matters: if X → Y → R → A is a Markov chain, later stages cannot recover information already destroyed by earlier noisy or saturated stages.

### 2.2 Coding families

- **Rate codes:** information is associated with firing rate over a time window. Longer windows can improve estimates but increase latency.
- **Temporal codes:** spike timing, phase, bursts, or inter-spike intervals carry information. These can be sensitive to timing noise and synchronization.
- **Population codes:** the joint activity of many units represents a variable. Distributed codes can be robust to individual unit loss but require decoding and communication.
- **Sparse codes:** only a subset of units is strongly active at a time. Sparsity can reduce interference and activity cost, but it does not automatically maximize information or minimize energy.
- **Mixed/selective codes:** neurons can jointly represent location, direction, context, goals, and internal state. A strict “one neuron, one feature” design is misleading.

A simple population decoder for a continuous quantity can use a weighted estimate:

\[
\hat{x}=\frac{\sum_i w_i r_i}{\sum_i w_i}
\]

where r_i is unit activity and w_i is its preferred-feature weight. In a game simulation this is a conceptual model, not a requirement to simulate spikes.

### 2.3 Noise and uncertainty

Sensory noise can be represented as a conditional likelihood p(y|x), with variance depending on distance, occlusion, weather, receptor state, and stimulus intensity. A sensor should return both an estimate and confidence/variance. Downstream systems can then avoid treating a weak observation as exact truth.

For independent Gaussian measurements of the same quantity, precision-weighted fusion is:

\[
\hat{x}=\frac{\sum_i x_i/\sigma_i^2}{\sum_i 1/\sigma_i^2},
\qquad
\sigma_{post}^2=\left(\sum_i1/\sigma_i^2\right)^{-1}.
\]

This idealization fails when signals share correlated noise, have biased calibration, or represent different causes. Seedrift should retain source identity and correlation groups rather than blindly averaging all sensors.

### 2.4 Efficient coding is a constrained trade-off

Efficient coding hypotheses propose that sensory systems adapt representations to stimulus statistics and resource constraints. The objective is not simply “maximize bits”; it can involve information, task relevance, robustness, dynamic range, wiring, and energy:

\[
J = \alpha\,\mathbb{E}[L(\hat{Z},Z)]
+\beta E_{signal}
+\gamma E_{plasticity}
+\delta C_{wiring}
+\eta L_{latency}.
\]

The coefficients are design choices, not universal biological constants.

**Seedrift implication:** model sensors with finite dynamic range, noise, adaptation, latency, and energy cost. Do not make every sensor a perfect omniscient raycast. Use compressed feature packets (bearing, distance interval, class likelihood, age, confidence) for behavior.

## 3. Attention and limited-capacity selection

Attention is not one switch. Evidence supports interacting mechanisms for goal-directed selection, stimulus-driven capture, motor-related orienting, and global arousal. A 2024 review describes both shared and distinct mechanisms across attention types, including superior colliculus/parietal contributions, motor signals, arousal, and rhythmic effects. These findings argue against a single universal attention meter.

A practical model should distinguish:

- **Goal bias:** current need or intention raises the priority of relevant cues.
- **Salience:** sudden onset, contrast, motion, intensity, novelty, or threat can capture selection.
- **Arousal/state:** fatigue, stress, circadian state, hypoxia, or injury changes overall sensitivity and processing stability.
- **Motor preparation:** likely movement direction can bias which sensory region is sampled.
- **Competition:** multiple candidate signals compete for finite update capacity.

A bounded priority score may be:

\[
P_i = w_gG_i+w_sS_i+w_nN_i+w_uU_i-w_cC_i
\]

where G is goal relevance, S salience, N novelty, U uncertainty-reduction potential, and C processing cost. This is a game heuristic, not a neural law.

Use a finite per-tick attention budget. High-priority events can pre-empt low-priority background sampling, but include hysteresis and minimum dwell times to avoid rapid target switching. Distinguish attention allocation from sensory reach: prioritizing a cue cannot make it detectable beyond the sensor's physical range.

## 4. Predictive processing: useful model, contested scope

Predictive-processing and predictive-coding frameworks propose that internal models generate expectations and sensory discrepancies update those models. Active-inference variants extend this to action selection. These are influential frameworks, but the empirical evidence is not uniform.

Hodson, Mehta and Smith (2024) found modest support for predictive coding and noted that some results can also be explained by feedforward feature-detection models; active-inference studies often fit behavior without formally discriminating against alternatives. Furutachi and Hofer (2026) further emphasize that similar-looking prediction-error responses may encode different underlying computations, and that definitions and empirical tests need clarification.

Therefore:
- Treat prediction as one candidate mechanism, not a universal explanation.
- Distinguish sensory mismatch, novelty, surprise, and causal prediction error.
- Compare predictive models against simpler reactive, feature-based, and reinforcement-learning baselines.
- Do not infer consciousness or subjective experience from prediction-error calculations.

A simple Bayesian update is:

\[
p(x|y)\propto p(y|x)p(x).
\]

The prior p(x) is useful only when calibrated to the current context. Overconfident priors can cause persistent misperception; stale world models should lose confidence when contradicted.

For Seedrift, use lightweight expectations for predictable cues: expected footstep sound, wind-driven vegetation motion, familiar route landmarks, or a recurring creature call. A mismatch should trigger verification, not automatically be classified as a threat.

## 5. Memory: encoding, retrieval, consolidation and forgetting

Memory is not a single storage bucket. Distinguish at least:

- **Working/short-lived state:** currently active cues and temporary goals.
- **Episodic-like records:** particular events tied to time, place, actors, and context.
- **Semantic knowledge:** generalized regularities, categories, and learned associations.
- **Procedural memory:** learned action policies and motor sequences.
- **Spatial memory:** landmarks, routes, boundaries, and relations between places.
- **Affective valuation:** learned approach/avoidance significance.

These categories overlap in real organisms and should not be treated as anatomically isolated modules.

### 5.1 Encoding and retrieval

Encoding should be selective. Salience, novelty, reward, threat, prediction mismatch, and attention can affect what is retained. Retrieval is cue-dependent and reconstructive; a memory record should include confidence and provenance rather than being treated as a perfect recording.

A compact event memory could store:
- event type and participants;
- approximate location and time;
- observed cues and source;
- inferred cause (separate from observation);
- outcome and reward/cost;
- confidence, uncertainty, and later corrections;
- decay/rehearsal/consolidation metadata.

Keep observed facts distinct from inferred interpretations. This avoids turning one mistaken inference into permanent world truth.

### 5.2 Sleep and systems consolidation

Recent reviews describe sleep-associated memory processing as active systems consolidation involving replay and coordinated rhythms. During non-REM sleep, slow oscillations, spindles, and hippocampal sharp-wave ripples can coordinate reactivation and communication between hippocampal and cortical networks. The exact relationships between systems-level redistribution and synaptic refinement remain under investigation.

A simulation analogue should be a low-frequency offline consolidation pass, not a literal sleep-brain simulator:
1. select a small number of high-value recent events;
2. replay or recombine them with established knowledge;
3. strengthen robust repeated associations;
4. weaken low-value or contradictory associations;
5. preserve uncertainty and source provenance;
6. avoid changing physical world state during consolidation.

Do not let offline consolidation create observations that the organism never sensed.

### 5.3 Forgetting is functional and constrained

Forgetting can arise from decay, interference, retrieval competition, and adaptive updating. A memory system that retains every detail indefinitely creates unbounded storage and can become behaviorally brittle. Use tiered retention: detailed recent events, compressed repeated patterns, and sparse long-term landmarks or danger associations.

## 6. Spatial cognition and navigation

Spatial navigation combines multiple information sources:
- **Path integration:** integrating self-motion over time; errors accumulate.
- **Landmark anchoring:** external cues recalibrate drift.
- **Directional signals:** heading estimates can be distinct from position.
- **Place-like representations:** activity associated with locations or contexts.
- **Grid-like representations:** periodic spatial metrics that may support distance and vector computations.
- **Boundary and geometry cues:** edges, walls, coastlines, caves, and traversability.
- **Goal vectors and route knowledge:** learned relations between current state and desired destinations.

Grid cells are not simply a literal GPS lattice. The 2024 review by Dong and Fiete discusses candidate continuous-attractor mechanisms, coding advantages, and unresolved questions about whether grid codes are specialized for spatial computation or contribute more broadly to cognition. Hippocampal place fields can be influenced by goals and direction; spatial maps are context-sensitive and can remap.

### 6.1 Path integration

A simple 2D update:

\[
\mathbf{x}_{t+\Delta t}=\mathbf{x}_t+v_t\Delta t
\begin{bmatrix}\cos\theta_t\\\sin\theta_t\end{bmatrix}
\]

with heading and speed noise. Uncertainty grows with time and movement unless corrected by landmarks or other external references.

Seedrift already has a cyclic world. Navigation memories must use the game's wrapped coordinate helpers and geodesic/spherical geometry where appropriate; raw planar deltas across the wrap seam will create false long distances. On a spherical planet, tangent-frame movement and orientation must be transformed consistently as the actor moves.

### 6.2 Landmark correction

When a known landmark is recognized, update position/heading with a confidence-weighted correction. Landmark identity should be probabilistic and context-dependent: visually similar crystals or fungal structures should not always collapse to one identity. Occlusion, weather, darkness, and environmental change should lower recognition confidence.

### 6.3 Flexible maps

Store relations, not only absolute coordinates:
- landmark A is beyond ridge B from habitat C;
- water source D is downhill from E;
- a cave entrance connects surface region F to interior region G;
- route R is safe in dry weather but hazardous during storms.

This supports route adaptation when paths are blocked or the environment changes. A route graph can coexist with local obstacle avoidance and path integration.

## 7. Neural synchrony and communication

Oscillatory activity can organize windows of excitability and influence inter-area communication. The communication-through-coherence hypothesis proposes that phase alignment can selectively facilitate transmission. However, its causal scope and generality remain debated. A 2024 computational investigation explicitly examines the scope and limitations of this account; a 2025/2026 whole-brain MEG analysis reports regionally heterogeneous relationships between oscillatory power/coherence and inferred communication.

Avoid simplistic claims:
- synchrony is not synonymous with information;
- correlation does not prove a communication mechanism;
- phase locking can reflect common input or measurement artifacts;
- different regions may use different routing mechanisms;
- no single frequency band should be assigned a universal cognitive function.

For Seedrift, oscillations are optional higher-tier flavor/coordination mechanisms. A simpler event bus and bounded message queues should remain the reliable baseline. If rhythms are simulated, use them to gate or bias local message windows, never to delay critical hazard reactions or make all behavior globally synchronous.

## 8. Physical limits: energy, wiring, noise and learning

Neural signaling is metabolically expensive. Costs include action potentials, synaptic transmission, ion-gradient restoration, axonal communication, and plasticity. Sparse activity and economical wiring are plausible adaptations, but “brain efficiency” is not equivalent to reaching the thermodynamic minimum for bit erasure.

Information thermodynamics reviews note that real synaptic communication and learning operate far above the Landauer lower bound. A 2021 cortical energy-budget analysis estimates that communication can dominate computation costs under its model assumptions. Such quantitative ratios are model-dependent and should not be copied as universal constants.

For a game system, track costs at the right abstraction:
- sensor activation and scan cadence;
- communication range and message frequency;
- memory writes and consolidation;
- locomotion and active sensing;
- thermal and nutritional state;
- repair/plasticity or adaptation.

A creature under energy stress should reduce optional sampling, exploration, and memory updates before losing essential reflexes. Avoid making every neural operation cost a fixed amount independent of species, body size, temperature, or activity.

### 8.1 Information-processing ceilings

A biological agent is constrained by:
- receptor bandwidth and dynamic range;
- sampling frequency and conduction delay;
- finite neuron/synapse populations;
- noise and correlated sensory channels;
- finite metabolic supply and heat dissipation;
- wiring distance and communication bottlenecks;
- plasticity throughput and stability;
- developmental and evolutionary constraints.

There is no single universal “brain bits per second” ceiling. Capacity depends on what is being measured, the stimulus ensemble, coding window, behavioral task, and organism.

## 9. Proposed Seedrift architecture

These are proposed modules, not existing implemented systems.

### 9.1 SensorObservation contract

A shared observation packet should contain:
- source_id, sensor_type, target_class;
- timestamp, position, bearing, optional range interval;
- estimate, variance or confidence;
- occlusion, weather_attenuation, signal_strength;
- novelty, provenance, expiry_time.

Physical sensors create observations. Perception may classify or fuse them. Memory stores selected records. Decision systems consume interpreted state. Do not allow AI to query the entire world directly when the creature is meant to rely on senses.

### 9.2 Processing stages

1. **Transduction:** physical signal -> noisy observation.
2. **Feature extraction:** simple cues such as motion, odor gradient, sound onset, thermal contrast.
3. **Association:** candidate identity/context with confidence.
4. **Attention:** allocate limited update budget.
5. **World model:** maintain local state and uncertainty.
6. **Memory:** store selected events and learned relations.
7. **Decision:** select action under energy/risk constraints.
8. **Motor control:** act and receive proprioceptive feedback.
9. **Recalibration:** compare predicted and observed consequences.

### 9.3 Three simulation tiers

- **Near / active:** physical sensing, local attention competition, movement feedback, event memory, and optional low-cost prediction.
- **Mid / proxy:** sampled sensory events, coarse belief state, route/landmark memory, periodic decision updates.
- **Far / dormant:** regional ecology and persistent long-term traits; no fabricated high-resolution perception or continuous neural processing.

The tiers must preserve causal continuity. A dormant organism cannot hear a sound event that was never delivered to its region-level proxy, and it cannot gain precise knowledge of unseen player actions.

### 9.4 Data and performance bounds

Suggested starting budgets (tune only after measurement):
- maximum 8–16 candidate observations per active creature update;
- maximum 2–4 high-priority attention targets at once;
- bounded recent event memory (e.g. 32–64 compact records);
- low-frequency consolidation (minutes of simulation time, not every frame);
- one spatial landmark index query per decision interval;
- explicit caps for message fan-out and memory writes.

These are engineering starting points, not biological constants. Use stable deterministic seeds for tie-breaking and avoid iteration-order dependence.

## 10. Validation scenarios (future work; not run)

1. **Sensor degradation:** increase fog, wind, occlusion, and distance; detection confidence should decline smoothly rather than remain binary-perfect.
2. **Conflicting modalities:** present a visual cue and acoustic cue with different source locations; confidence-aware fusion should avoid false certainty.
3. **Attention competition:** introduce several cues with different salience and goal relevance; priority should be explainable and not thrash.
4. **Prediction mismatch:** a familiar sound occurs from an unexpected direction; the creature should verify before committing to a threat response.
5. **Memory provenance:** an inferred predator location must not be stored as a directly observed fact.
6. **Forgetting:** repeated safe exposure should update threat expectations without erasing a still-relevant rare hazard.
7. **Landmark drift correction:** path integration drifts; a reliable landmark should reduce error, while an ambiguous landmark should not cause a large jump.
8. **Wrap-seam navigation:** route distance and remembered landmarks remain continuous across the cyclic boundary.
9. **Offline consolidation:** important recent events become durable associations without inventing new sensory observations or changing world state.
10. **Energy limitation:** low-energy agents reduce optional sensing and exploration while retaining immediate survival responses.
11. **Dormancy causality:** offscreen agents update only from regionally available signals and persisted state.
12. **Determinism:** identical seed, observations, and state produce identical attention and memory outcomes.

## 11. Implementation order and stop conditions

1. Define the observation packet and ensure sensors are the only source of perception.
2. Add confidence/variance and provenance to existing acoustic and visual cues.
3. Add a bounded attention scheduler to one species as a contained experiment.
4. Add compact episodic records and distinguish observation from inference.
5. Add landmark/path-integration memory for navigation, respecting spherical/wrapped coordinates.
6. Add low-frequency consolidation only after memory behavior is inspectable.
7. Consider predictive models only where they outperform reactive baselines in controlled scenarios.
8. Consider oscillatory coordination only if a measurable communication problem justifies it.

Stop or simplify if the system duplicates the existing ecosystem spatial index, bypasses physical occlusion, introduces unbounded memory, breaks deterministic simulation, adds per-frame global scans, or makes behavior harder to inspect than the current state machine.

## 12. Evidence quality and open questions

**Relatively well-supported foundations:** sensory transduction is noisy and finite; neural populations encode information; attention has multiple interacting mechanisms; memory is selective and changes over time; hippocampal-entorhinal circuits support spatial and contextual representations; sleep participates in memory consolidation; neural activity is energetically costly.

**Active debates / incomplete explanations:** the exact neural code for many variables; how general predictive coding is; whether active inference adds explanatory power beyond alternatives; the causal role and universality of oscillatory coherence; how cognitive maps generalize beyond spatial tasks; how memories are transformed across timescales; and how to quantify organism-level information capacity.

**Not justified:** equating information processing with consciousness; claiming one unified brain algorithm; treating every prediction mismatch as a neural error signal; assuming all species use human-like episodic memory; or treating a grid-cell-inspired data structure as a literal biological grid code.

## 13. Selected references

1. Shimazaki, H. (2025). “Neural coding: Foundational concepts, statistical formulations, and recent advances.” *Neuroscience Research*, 214, 75–80. https://doi.org/10.1016/j.neures.2025.03.001
2. Hodson, R., Mehta, M., & Smith, R. (2024). “The empirical status of predictive coding and active inference.” *Neuroscience & Biobehavioral Reviews*, 157, 105473. https://doi.org/10.1016/j.neubiorev.2023.105473
3. Furutachi, S., & Hofer, S. B. (2026). “Rethinking Predictive Processing.” *Annual Review of Neuroscience*, 49, 471–494. https://doi.org/10.1146/annurev-neuro-102124-031410
4. “Common and distinct neural mechanisms of attention.” (2024). *Trends in Cognitive Sciences*, 28(6), 554–567. https://doi.org/10.1016/j.tics.2024.01.005
5. Lutz, N. D., Harkotte, M., & Born, J. (2026). “Sleep’s contribution to memory formation.” *Physiological Reviews*. https://doi.org/10.1152/physrev.00054.2024
6. Kim, J., & Park, M. (2025). “Systems memory consolidation during sleep: oscillations, neuromodulators, and synaptic remodeling.” *BMB Reports*, 58(10), 425–436. https://pubmed.ncbi.nlm.nih.gov/40962324/
7. Dong, L. L., & Fiete, I. R. (2024). “Grid Cells in Cognition: Mechanisms and Function.” *Annual Review of Neuroscience*, 47, 345–368. https://doi.org/10.1146/annurev-neuro-101323-112047
8. O’Keefe, J. (2025). “How the Hippocampal Cognitive Map Supports Flexible Navigation.” *Annual Review of Neuroscience*, 48, 331–344. https://doi.org/10.1146/annurev-neuro-112723-023341
9. Qian, K., Li, Y., & Magee, J. C. (2025). “Mechanisms of experience-dependent place-cell referencing in hippocampal area CA1.” *Nature Neuroscience*, 28, 1486–1496. https://doi.org/10.1038/s41593-025-01930-5
10. “Attentional selection and communication through coherence: Scope and limitations.” (2024). *PLOS Computational Biology*, 20(8), e1011431. https://pmc.ncbi.nlm.nih.gov/articles/PMC11326628/
11. “Evaluating oscillatory mechanisms underlying flexible neural communication in the human brain.” (2025/2026). *Network Neuroscience*. https://pmc.ncbi.nlm.nih.gov/articles/PMC12632745/
12. “Information Thermodynamics: From Physics to Neuroscience.” (2024). https://pmc.ncbi.nlm.nih.gov/articles/PMC11431499/
13. Lennie, P. (2021). “Communication consumes 35 times more energy than computation in the human cortex, but both costs are needed to predict synapse number.” *PNAS*, 118(18), e2008173118. https://doi.org/10.1073/pnas.2008173118
14. “Control and recalibration of path integration in place cells using optic flow.” (2024). *Nature Neuroscience*. https://www.nature.com/articles/s41593-024-01681-9
15. “Long-Term Memory Engrams From Development to Adulthood.” (2025). *Hippocampus*. https://doi.org/10.1002/hipo.70032

---
This document is a research synthesis and architecture proposal. It does not establish that the proposed systems exist in Seedrift, nor does it replace empirical gameplay testing or source inspection.
