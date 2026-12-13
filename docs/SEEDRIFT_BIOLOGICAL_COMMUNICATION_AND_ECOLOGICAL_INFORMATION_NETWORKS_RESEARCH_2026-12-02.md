# Seedrift Biological Communication and Ecological Information Networks Research — 2026-12-02

**Scope:** Chemical, electrical, hydraulic, volatile, contact-mediated, microbial, plant, animal, and symbiotic signaling; signal transport through organisms and ecosystems; information reliability, cost, deception, and ecological consequences.

**Status:** Research and architecture guidance only. No generalized biological communication network, plant signaling, pheromone ecology, microbial electrical wave, or mycorrhizal information-transfer runtime is claimed implemented.

## 1. Executive synthesis

Living systems coordinate across distance and time using multiple physical channels: dissolved molecules, volatile compounds, contact-dependent ligands, membrane-potential changes, ionic waves, calcium and reactive-oxygen signaling, hydraulic perturbations, and mechanically propagated cues. These channels differ in transport physics, bandwidth, range, energetic cost, environmental sensitivity, and receiver requirements.

The central design principle for Seedrift is to represent a signal as a physical event with a source, carrier, transport path, receiver interface, and biological consequence. Do not model information as a free-floating property that instantly reaches every connected organism. A signal must be emitted, transported, transformed, attenuated, detected, interpreted in context, and acted upon. A chemical plume can be carried by wind; a dissolved signal follows water and pore connectivity; an electrical wave requires excitable tissue or a connected biofilm-like medium; a hydraulic perturbation requires mechanical/hydraulic continuity.

Recent evidence:
- A 2024 review of plant electrical signaling distinguishes action potentials and slow-wave/variation potentials and emphasizes coupled ion, calcium, ROS, and pH processes. Plant signals should not be reduced to animal-neuron analogies.
- A 2025 study reported potassium-channel-mediated membrane-potential events and long-range coordination in Escherichia coli biofilms. This is a specific experimental system, not proof that all microbial communities communicate electrically in the same way.
- Plant–fungus–bacterium associations support cross-kingdom nutrient exchange and molecular interaction. Nutrient movement is not automatically evidence of an evolved information channel.
- Common mycorrhizal network signaling remains an active and contested area. A 2024 systematic mapping found data gaps and few field studies meeting strict criteria; a 2025 review notes that identifying the actual transferred signals remains a central challenge.
- Animal chemical communication depends on receptor biology and ecological context. Microbes can alter insect semiochemicals by producing volatiles, supplying pheromone precursors, or modifying host sensory/physiological state; causal evidence varies by system.

## 2. Terminology and causal distinctions

Use precise terms in research and code:

- **Cue:** a feature a receiver can use, even if it was not produced to communicate (for example, injured-prey odor).
- **Signal:** a trait or event shaped, maintained, or deployed partly because it changes receiver behavior or physiology.
- **Stimulus:** a physical input activating a receptor or response pathway; it need not carry useful information.
- **Message/content:** the latent environmental or biological condition a receiver may infer.
- **Carrier:** the physical medium transporting the signal: air, water, soil porewater, hypha, vascular tissue, cell membrane, or substrate vibration.
- **Transduction:** conversion of a physical input into a biochemical/electrical state.
- **Detection:** receptor-level response above a threshold and within a receiver's sensitivity range.
- **Interpretation:** mapping detected patterns to a context-dependent internal state or behavioral policy.
- **Information transfer:** a measurable reduction in uncertainty about a source state or event at the receiver, not merely movement of matter.

A scent may cue a predator even if it evolved as a metabolic by-product. A pheromone is a signal with an evolved communicative function. Nutrient transfer through fungal hyphae is resource exchange; it becomes evidence of communication only if a receiver obtains and uses information about a source or event beyond the nutritional effect.

## 3. Signal modalities and physical constraints

### 3.1 Volatile chemical signals

Volatile compounds and pheromones move through air by advection, turbulent mixing, and molecular diffusion. Their effective plume is shaped by wind direction, turbulence, canopy structure, temperature, humidity, adsorption to surfaces, chemical reaction, and source intermittency.

A minimal continuum model for concentration C is:

\[
\frac{\partial C}{\partial t}+\mathbf{u}\cdot\nabla C
=\nabla\cdot(D\nabla C)-kC+S
\]

where u is air velocity, D is effective diffusivity/dispersion, k is a first-order loss coefficient, and S is source emission per volume and time. Real atmospheric dispersion is anisotropic and turbulent; effective D is a coarse approximation, not a universal molecular constant.

Consequences:
- A receiver downwind may detect a source that an equally distant upwind receiver cannot.
- Turbulence creates intermittent filaments rather than a smooth gradient.
- Temperature changes volatility and reaction rates; humidity and surfaces change adsorption and lifetime.
- Obstacles and vegetation fragment plumes.
- Long-lived molecules can accumulate background noise, trading persistence against specificity.

Animal chemical signals include sex, aggregation, alarm, territorial, trail, recognition, and host-location functions. Receptor selectivity and sensitivity determine which compounds matter. In insects, odorant receptors and binding proteins provide molecular specificity; microbiomes can modify emitted blends or host physiology. A compound does not map to one universal behavior: mixtures, ratios, age, sex, nutrition, and receiver experience matter.

### 3.2 Dissolved chemical signals and soil transport

Dissolved signals move through water films, porewater, streams, and body fluids. A basic advection–dispersion–reaction model is:

\[
\frac{\partial C}{\partial t}
+\nabla\cdot(\mathbf{q}C)
=\nabla\cdot(\theta\mathbf{D}\nabla C)
-\theta kC+S
\]

where q is Darcy flux, theta is volumetric water content, and D represents dispersion/diffusion. Sorption, microbial uptake, degradation, pH-dependent speciation, and redox transformations can dominate persistence.

Soil is not a uniformly mixed communication bus. Disconnected water films, dry pores, mineral surfaces, variable oxygen, and microbial consumption create discontinuous and chemically selective pathways. A signal may be retained in one soil and rapidly destroyed in another.

### 3.3 Contact-dependent and surface-bound signals

Some interactions require direct contact: cell-surface ligands, root recognition, microbial attachment, cuticular hydrocarbons, tactile displays, and substrate-bound trails. Represent these as local interactions on an explicit contact graph, not as long-range concentration fields. Contact signals can be specific and resistant to dilution, but require encounter and can be blocked by barriers or surface chemistry.

### 3.4 Electrical and ionic signaling

Excitable membranes generate voltage changes through ion-channel conductance and electrochemical gradients. At different fidelity levels, model these as phenomenological threshold/refractory events, conductance-based channel currents, or coupled multicellular systems with gap junctions/extracellular ionic transport.

A generic membrane balance is:

\[
C_m\frac{dV}{dt}=-\sum_i g_i(V-E_i)+I_{\mathrm{ext}}
\]

This is not a complete plant- or bacterium-specific model. Channel populations, membrane geometry, ionic reservoirs, and coupling differ among organisms.

Plant electrical events should not be collapsed into one animal-like action potential. Action potentials, variation/slow-wave potentials, calcium waves, ROS waves, and hydraulic perturbations can overlap but are not interchangeable. Propagation may depend on vascular continuity, cell-to-cell coupling, ion channels, wound-generated signals, and tissue state.

In microbial biofilms, potassium-mediated electrical dynamics can coordinate activity over spatially extended communities. The 2025 E. coli study is evidence for a defined biofilm context. Treat this as an optional specialized phenotype requiring an excitable community structure, ion gradients, and appropriate channels—not a default property of every bacterium.

### 3.5 Hydraulic and mechanical signals

Changes in water potential, pressure, turgor, tissue strain, or flow can act as fast systemic inputs. A hydraulic state change is not automatically a biological message. It becomes informative when a receiver detects a waveform or route and decodes it through mechanosensitive channels, cell-wall integrity pathways, aquaporins, calcium, ROS, or hormone networks.

Represent a hydraulic perturbation with amplitude, rise time, duration, direction, route, and recovery. Two events with equal peak pressure can have different effects if their temporal profiles differ.

Mechanical signaling includes vibration, substrate-borne sound, deformation, touch, and strain. Propagation depends on material stiffness, damping, geometry, interfaces, and frequency. Do not route all mechanical cues through the atmospheric acoustic model.

### 3.6 Plant volatile and systemic signaling

Plants emit volatile blends in response to herbivory, pathogens, mechanical damage, and abiotic stress. Neighbors or other organisms may detect them, but response depends on species, genotype, developmental state, prior exposure, and environmental context. Volatiles can attract predators/parasitoids of herbivores, repel attackers, prime defenses, or serve as incidental cues.

Within a plant, long-distance coordination can combine electrical, calcium, ROS, hydraulic, hormonal, peptide, and metabolite pathways. Vascular bundles and plasmodesmata provide structural continuity, but different signals move through different routes and at different speeds. A 2026 review emphasizes multimodal integration; the 2024 plant-electrical review cautions against simplistic classification of plant waveforms.

## 4. Quorum sensing, density inference, and microbial coordination

Quorum sensing is a family of mechanisms in which cells produce, release, detect, and respond to signaling molecules. It can coordinate gene expression when local signal concentration reflects population density or spatial organization. It is not a universal bacterial headcount sensor.

Concentration depends on producer abundance and per-cell production, diffusion/advection, degradation/uptake/adsorption, geometry, flow/mixing, receptor affinity, thresholds, and physiological state. High concentration can arise from a small dense pocket, slow flow, or poor degradation; a large population in a high-flow environment may never cross threshold. Model quorum sensing as a local state transition conditioned on concentration and receptor response, not a global population count.

A minimal receptor occupancy approximation is:

\[
\theta_R=\frac{C^n}{K_d^n+C^n}
\]

where C is ligand concentration, Kd is an effective affinity scale, and n is a phenomenological cooperativity parameter. The Hill form does not represent receptor kinetics, feedback, or heterogeneous cells by itself.

Quorum-regulated phenotypes can include biofilm formation, virulence, bioluminescence, competence, secretion, motility changes, and metabolic coordination. Outcomes are species- and context-specific. Signal interference, enzymatic degradation, receptor antagonism, and signal mimicry create ecological conflict.

## 5. Cross-kingdom communication and symbiotic networks

Plant roots, fungi, bacteria, and animals exchange chemical cues and resources in overlapping environments. Root exudates can recruit or suppress microbes; microbial metabolites can change plant development or defense; fungal partners can alter nutrient availability and host physiology; insect-associated microbes can influence host odors and mating chemistry.

The plant–arbuscular-mycorrhizal-fungus–bacterium continuum is a useful model of coupled resource and signaling processes. Carbon can move from plant to fungus, while phosphorus and nitrogen move through microbial/fungal interfaces. Bacteria living within fungi or around hyphae can influence nutrient mobilization and exchange. A 2024 Nature Reviews Microbiology review documents these cross-kingdom interfaces and nutrient flows.

Keep resource and information ledgers separate:
1. Resource transfer changes the receiver's material/energy state.
2. A chemical cue changes the receiver's inferred environmental state.
3. A signal may trigger a response that changes later resource transfer.
4. Correlated response or co-occurrence does not establish a directed message.

### 5.1 Mycorrhizal networks: evidence boundary

Common mycorrhizal networks (CMNs) can physically connect roots through fungal hyphae. Potential routes include movement of dissolved compounds through hyphae or associated soil, changes in root exudation, and indirect changes in microbial communities. The exact identity, route, directionality, and ecological importance of many proposed interplant signals remain uncertain.

A 2024 systematic mapping of CMN experiments identified substantial evidence gaps, particularly in field studies and ecosystem-process measurements; few studies met the strictest recommended criteria. A 2025 review likewise states that identifying the signals exchanged remains a major challenge.

Seedrift should model fungal connectivity as a possible physical pathway; nutrient exchange as its own measured process; candidate signal transport only when molecule, route, and receiver are specified; and receiver response as conditional and uncertain. Do not implement a universal “forest internet” or automatic plant-to-plant warning broadcast. A fungal network can be a transport substrate without being a purposeful communication network.

## 6. Signal reliability, information theory, and receiver decisions

A signal is useful relative to a receiver's uncertainty and decision problem. It can be detectable but uninformative, informative but costly to act on, or misleading because of noise, deception, stale context, or environmental change.

For source state X and receiver observation Y, mutual information is:

\[
I(X;Y)=\sum_{x,y}p(x,y)\log_2\frac{p(x,y)}{p(x)p(y)}
\]

This is an analysis concept, not a quantity every actor must calculate each frame. It measures statistical dependence, not intention, truth, or semantic understanding.

Signal quality depends on signal-to-noise ratio, source intermittency, receiver threshold and adaptation, environmental filtering, path geometry, competing sources, mixture overlap, receiver memory, prior probability, and false-positive/negative costs.

A Bayesian receiver can update belief:

\[
P(X\mid Y)\propto P(Y\mid X)P(X)
\]

A practical game model can use discrete confidence bands rather than a full probability distribution. Preserve observation provenance: source, modality, time, path, and uncertainty.

## 7. Evolutionary costs, conflict, and deception

Communication systems evolve under costs and conflicts:
- production: carbon, nitrogen, sulfur, energy, water, gland/tissue maintenance;
- detection: receptor proteins, sensory structures, neural processing, attention;
- response: movement, defense, altered growth, missed feeding;
- exposure: signals reveal location to predators, parasites, competitors, or prey;
- reliability: unstable environments increase false signals and reduce receiver value.

Honest signaling can be maintained when production is condition-dependent, costly to fake, or aligned with shared interests. Deception and eavesdropping can evolve when benefits exceed costs. Predators may exploit prey alarm cues; parasites may mimic host signals; microbes can degrade or hijack quorum signals; plants and microbes can alter one another's chemical environments. Model fitness consequences, receiver errors, and selection pressures rather than moral categories.

## 8. Signal processing as a staged causal pipeline

1. **Source event:** stress, mating state, injury, feeding, pathogen detection, resource discovery, or social state.
2. **Emission/transduction:** produce a compound, voltage event, hydraulic perturbation, vibration, or contact cue.
3. **Transport:** advect, diffuse, conduct, flow, propagate mechanically, or require contact.
4. **Environmental transformation:** adsorption, degradation, dilution, turbulence, ion buffering, reflection, or mixing.
5. **Detection:** receptor/coupling threshold and modality-specific sensitivity.
6. **Interpretation:** combine observation with internal state, memory, developmental stage, and prior.
7. **Decision:** choose a response under uncertainty and energetic constraints.
8. **Response:** behavior, secretion, defense, movement, growth, gene-expression state, or no action.
9. **Feedback:** response changes future source production, environmental transport, and receiver state.

Each stage should be inspectable in a diagnostic trace. If a creature responds to scent, developers should identify emission, path, detection, confidence, and decision—not merely observe an unexplained state change.

## 9. Proposed Seedrift architecture

This is a modular proposal, not a claim that these services exist.

### 9.1 Signal descriptor

A normalized event could contain stable event/source ID; modality (volatile, dissolved, contact, electrical, hydraulic, mechanical, acoustic, visual); signal family/compound ID; source position or tissue/region anchor; emission time, duration, intensity/quantity, temporal envelope; carrier requirements; decay/reaction/adsorption/attenuation; directionality and source geometry; source context; and evidence class (established mechanism, species-specific mechanism, or speculative game abstraction).

Do not serialize transient high-frequency samples. Persist long-lived ecological state and only event histories needed for gameplay.

### 9.2 Separate transport backends

- **AirborneChemicalTransport:** wind advection, turbulence proxy, diffusion, deposition, chemical lifetime.
- **SoilWaterChemicalTransport:** water connectivity, porewater advection/dispersion, sorption, degradation, redox and microbial uptake.
- **ContactSignalGraph:** local contacts, root/hypha interfaces, attachment, surface trails.
- **ExcitableTissueTransport:** membrane/ion-wave approximations for organisms with explicit excitable tissue.
- **HydraulicSignalTransport:** connected tissue/water pathways, pressure waveform, damping, branch points.
- **MechanicalWaveTransport:** substrate/material-specific vibration and strain.

Reuse existing atmosphere, hydrology, physical-material, acoustic, and regional ecology services through explicit adapters. Do not duplicate environmental truth.

### 9.3 Receiver capability profile

A species/organism profile should define supported modalities; receptor families or abstract sensitivity bands; detection threshold and saturation; adaptation/refractory behavior; relevant signal blends and cross-sensitivity; spatial/temporal integration window; internal context modifiers; false-positive/negative tendencies; energy/maintenance cost; and response mapping/confidence decay.

Capability should be modality-specific. Avoid one universal awareness radius or intelligence score.

### 9.4 Observation and memory contract

A receiver observation should preserve source identity if known (otherwise unknown-source), estimated direction/range or region, modality and signal family, observed intensity and temporal pattern, detection timestamp and age, confidence/uncertainty, path quality and environmental conditions, direct/inferred/remembered provenance.

Memory should decay and be bounded. A stale alarm scent should not behave like a live predator. A receiver may remember an area as risky after the signal disappears, but that is memory, not continued detection.

### 9.5 Integration with existing Seedrift systems

Potential integration points:
- AtmosphereController: airborne compounds and wind-dependent plume movement.
- RegionSimulation: low-frequency chemical reservoirs, microbial guild state, bounded regional events.
- PlanetSampler: biome, temperature, moisture, elevation, substrate context.
- regional hydrology: dissolved transport and water connectivity.
- physical_material_library.gd: substrate-specific vibration/contact properties.
- CreatureSimulationManager: bounded event routing and active receiver budgets.
- creature controllers: modality-specific detection and decision layers.
- fungal ecology: hyphal connectivity, local exchange, uncertain signal pathways.
- SaveManager: persistent source states, receiver memory summaries, deterministic identifiers.
- EventBus: discrete state changes and diagnostic events, not continuous field transport.

Keep transport separate from AI decisions. A receiver should query or receive a physically justified observation; it should not directly inspect hidden source state.

## 10. Fidelity tiers and performance

**Near/active:** resolve local plumes or contact paths at higher detail; process individual receiver detections and behavior.

**Mid/proxy:** use coarser regional concentration fields, approximate directionality, probabilistic detections; preserve signal age and attenuation.

**Far/regional:** advance source production and decay as regional reservoirs/fluxes; retain only high-value events such as disturbance, migration cue, or outbreak.

**Dormant:** update long-term signal-producing physiology and bounded receiver memory summaries. Do not simulate every molecule, receptor, or pulse.

Use separate clocks: millisecond-to-second local electrical/mechanical events; seconds-to-minutes volatile and behavioral responses; minutes-to-hours plant and microbial physiological signaling; hours-to-seasons ecological and evolutionary change. Couple through accumulated fluxes and event summaries.

## 11. Conservation, determinism, and boundedness

- Chemical signals are matter: emission debits a source reservoir or is explicitly modeled as synthesized mass with resource/energy cost.
- Transport and degradation conserve mass except explicit sources, sinks, boundary exports, and reactions.
- Reactions preserve elemental stoichiometry; signal decay must not silently destroy C, N, S, or P.
- Electrical signals are not a free mass transfer; maintain ion gradients and account for pumping/maintenance energy at organism or regional abstraction level.
- Hydraulic signals couple to water/pressure state and cannot create water.
- Mechanical waves transfer energy and momentum; damping converts mechanical energy to heat or unresolved losses.
- Events need deterministic IDs and stable ordering for replay/save restoration.
- Bound active sources, field cells, queued events, receiver checks, and memory entries.
- Prefer sparse local fields and spatial hashes over all-to-all organism scans.
- Far-field propagation must not require every actor to update every frame.

## 12. Validation scenarios

These are proposed future tests, not tests run in this research task.

1. **Wind reversal:** volatile source detectable downwind becomes less detectable after reversal; no instant global broadcast.
2. **Obstacle/canopy filtering:** plume structure and detection change with vegetation, terrain, and turbulence proxy.
3. **Signal lifetime:** identical emissions with different decay rates produce different detection windows and background accumulation.
4. **Soil moisture connectivity:** dissolved transport falls across disconnected dry pore regions.
5. **Sorption contrast:** substrates with different adsorption yield different travel time and retained mass.
6. **Quorum ambiguity:** same concentration can result from different producer densities and flow; receiver does not infer exact cell count.
7. **Biofilm specialization:** only a profile with required excitable community properties propagates ionic waves.
8. **Plant systemic response:** wound event produces coupled hydraulic/electrical/chemical responses with different travel times and tissue routes.
9. **Mycorrhizal evidence guard:** hyphal connectivity permits configured resource exchange, but no plant warning is delivered unless a specific signal pathway is configured.
10. **Receiver adaptation:** repeated exposure changes sensitivity without making the source disappear.
11. **False cue/deception:** harmless mimicry can trigger a costly response; receiver memory may later update.
12. **Dormant equivalence:** coarse regional updates preserve aggregate exposure and outcomes within documented tolerances.
13. **Save/restore determinism:** restore does not duplicate emissions, replay expired signals, or alter source identity.
14. **Conservation:** emitted compound equals remaining field mass plus transformed/degraded/exported mass within numerical tolerance.

## 13. Implementation sequence if later approved

1. Define terminology, signal descriptor, provenance, and evidence class.
2. Add one airborne chemical transport adapter sampling existing wind/atmosphere state; begin with one authored volatile.
3. Add receiver capability profiles and observation records without changing creature behavior.
4. Add one bounded behavioral response (investigate/flee) using confidence and age.
5. Add persistence for source state and compact receiver memory.
6. Add soil-water dissolved transport as a separate backend.
7. Add microbial quorum sensing and biofilm-specific electrical models only when organism profiles and relevant ecological state exist.
8. Add plant systemic signaling as a multi-channel tissue model, not a generic network.
9. Add mycorrhizal signal transport only after a specific molecule, route, and evidence-backed receiver effect are defined.
10. Expand tests and performance budgets before adding modalities.

Do not implement all modalities in one subsystem or one large change. The first practical slice should be one physically grounded channel with measurable transport and a visible, bounded ecological consequence.

## 14. Evidence boundaries and open questions

**Well established:** chemical cues/signals influence animal behavior; microbial quorum-sensing systems exist; plant electrical and systemic signaling mechanisms exist; plants emit volatile compounds; root–microbe interactions use chemical recognition; mycorrhizal symbioses mediate nutrient exchange; bacterial biofilms can show coordinated electrical dynamics in specific systems.

**Active research:** mechanisms and ecological importance of many plant-to-plant volatile and mycorrhizal network effects; decoding of hydraulic waveforms in specific tissues; generality of microbial electrical signaling across taxa/habitats; how microbial communities modify animal pheromone systems in natural field contexts.

**Game-design extrapolation:** generalized multi-kingdom information graphs; species-specific signal languages; persistent ecological rumor/memory; region-scale inferred messages; procedural co-evolution of signal and receiver repertoires.

Do not equate network connectivity with communication, co-occurrence with causality, detection with correct interpretation, or information transfer with conscious intent.

## 15. Selected research sources

1. Barbosa-Caro, J. C. & Wudick, M. M. (2024). “Revisiting plant electric signaling: Challenging an old phenomenon with novel discoveries.” *Current Opinion in Plant Biology* 79, 102528. https://doi.org/10.1016/j.pbi.2024.102528
2. Duan, S. et al. (2024). “Cross-kingdom nutrient exchange in the plant–arbuscular mycorrhizal fungus–bacterium continuum.” *Nature Reviews Microbiology* 22, 773–790. https://doi.org/10.1038/s41579-024-01073-7
3. “Systematic mapping of experimental approaches to studying common mycorrhizal networks in arbuscular mycorrhiza.” (2024). *Plants, People, Planet*. https://doi.org/10.1002/ppp3.10618
4. Ma, X. & Limpens, E. (2025). “Networking via mycorrhizae.” *Frontiers of Agricultural Science and Engineering* 12(1), 37–46. https://doi.org/10.15302/J-FASE-2024578
5. “Emergence of ion-channel-mediated electrical oscillations in Escherichia coli biofilms.” (2025). *PNAS*. https://pmc.ncbi.nlm.nih.gov/articles/PMC11928028/
6. “What goes underground comes around: the molecular basis of crosstalk between plants and soil microorganisms.” (published online 2024; journal volume 2025). *Phytochemistry Reviews*. https://doi.org/10.1007/s11101-024-09989-x
7. “Pheromone-Binding Proteins in Pest Control: From Molecular Insights to Real-World Applications.” (2025). *Journal of Agricultural and Food Chemistry* 73(35), 21701–21727. https://doi.org/10.1021/acs.jafc.5c03663
8. “Microbiome-mediated chemical communication in insects: Implications for pest management.” (2026). Review article. https://pmc.ncbi.nlm.nih.gov/articles/PMC13453170/
9. Leal, W. S. (2026 issue; online 2025). “Odorant Reception in Insects: Functional and Evolutionary Perspectives.” *Annual Review of Entomology* 71, 275–297. https://doi.org/10.1146/annurev-ento-121423-013351
10. “Long-Range Signals Built upon Plant Structural Continuity.” (2026). *Annual Review of Plant Biology*. https://doi.org/10.1146/annurev-arplant-070225-024248
11. “Hydraulic Signaling in Plants: From Physical Perturbation to Distributed Perception and Context-Dependent Decoding.” (2026). Review article. https://pmc.ncbi.nlm.nih.gov/articles/PMC13516067/

## 16. Final design conclusions

Seedrift should treat biological communication as **multiphysics transport plus receiver-specific inference**, not a universal ecosystem message bus. The highest-value first step is one airborne chemical channel coupled to existing wind/atmosphere state, followed by receiver observations with confidence, age, and provenance. Soil-water, contact, electrical, hydraulic, and mechanical channels remain distinct.

The mycorrhizal evidence boundary is important: fungal connectivity is real, nutrient exchange is well established, but generalized interplant warning networks are not established as universal ecological fact. Model actual pathways and uncertainty rather than popular metaphors.

All proposed runtime architecture remains unimplemented until separately approved and integrated.
