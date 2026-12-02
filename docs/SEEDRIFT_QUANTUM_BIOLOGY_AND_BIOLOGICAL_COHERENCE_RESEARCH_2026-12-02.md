# Quantum Biology and Biological Coherence Research

**Date:** 2026-12-02  
**Project:** Seedrift (Godot 4.3)  
**Scope:** Research synthesis and architecture recommendations only  
**Implementation status:** No runtime quantum-biology system is implemented or claimed by this document.

## Executive synthesis

Quantum mechanics is foundational to molecular structure, chemical bonding, spectroscopy, redox reactions, and reaction kinetics. That fact alone does not make every biological process a special case of “quantum biology.” The useful research question is narrower: where do explicitly quantum observables—tunnelling, spin-selective reaction pathways, excitonic delocalization, or coherence—materially alter a biological process beyond a suitable classical or semiclassical description?

The strongest practical candidates are localized molecular events:
- electron transfer through redox cofactors and protein chains;
- proton or hydrogen transfer where barrier shape, donor–acceptor distance, and nuclear quantum effects matter;
- excitonic coupling and short-lived coherent/vibronic dynamics in pigment–protein complexes;
- spin-dependent radical-pair chemistry as a candidate component of magnetoreception.

The evidence is uneven. Electron-transfer chains and quantum-chemical descriptions of biomolecules are established. Hydrogen tunnelling has credible, system-specific evidence, but its contribution to catalytic enhancement is actively debated and must not be assumed from a kinetic isotope effect alone. Photosynthetic exciton dynamics are real quantum-mechanical phenomena, but the lifetime, interpretation, and functional advantage of coherence remain debated. Cryptochrome radical-pair magnetoreception is a serious hypothesis with experimental support and unresolved quantitative and biological gaps. Quantum olfaction and proton-tunnelling-driven DNA mutation remain speculative or contested.

**Design conclusion:** Seedrift should not simulate wavefunctions globally. If a future mechanic needs this science, represent a small number of explicitly typed, local, experimentally motivated modifiers to redox, photochemical, or magnetosensory processes. A classical reaction/energy model should remain the baseline, with optional quantum-derived corrections only where justified.

## 1. What counts as a biological quantum effect?

All molecules obey quantum mechanics at the microscopic level. In practical biological modeling, however, the phrase “quantum effect” should be reserved for a feature whose prediction or observable behavior materially depends on a quantum treatment rather than an ordinary classical rate law or molecular-mechanics approximation.

Relevant categories:

1. **Quantum chemistry:** electronic structure, orbitals, chemical bonds, excited states, and reaction potential-energy surfaces. This is universal chemistry, not a special biological exception.
2. **Nuclear quantum effects:** proton/deuteron zero-point energy, tunnelling, and isotope-sensitive transfer.
3. **Electron tunnelling:** transfer through a classically forbidden barrier over molecular distances.
4. **Spin chemistry:** singlet–triplet evolution of radical pairs and spin-selective reaction yields.
5. **Excitonic delocalization:** an excitation distributed across coupled chromophores.
6. **Quantum coherence:** phase relationships between quantum states that persist long enough to affect an observable.
7. **Vibronic effects:** coupling between electronic excitation and nuclear vibrational motion. Oscillatory spectroscopy signals are not automatically proof of long-lived electronic coherence.

A useful claim must specify the system, quantum degree of freedom, timescale, length scale, environmental coupling, observable, and competing non-quantum explanation.

## 2. Warm, wet biological environments and decoherence

Biological systems operate at temperatures and in environments that strongly couple molecular degrees of freedom to surrounding solvent, proteins, ions, and thermal motion. This often causes rapid decoherence and dephasing. It does not mean every quantum effect is impossible.

The key distinctions are:
- Local tunnelling can occur without a long-lived coherent superposition across an entire organism.
- Spin states can evolve coherently for a finite interval even when other molecular degrees of freedom are noisy.
- Excitonic coherence may be transient, spatially local, and coupled to vibrations.
- An observable quantum contribution does not imply quantum computation, macroscopic entanglement, or a biological advantage.

Environmental noise can sometimes assist transport by broadening transitions or helping a system escape localization, but “noise-assisted transport” is not a universal optimization principle. Whether it helps depends on coupling strengths, disorder, energy gradients, and the specific network.

## 3. Proton and hydrogen tunnelling in enzyme reactions

A proton or hydrogen nucleus may cross a reaction barrier by tunnelling rather than passing only over its classical activation barrier. The probability is highly sensitive to barrier width, height, effective mass, and donor–acceptor geometry. Hydrogen generally tunnels more readily than deuterium because of its lower mass, so isotope substitution can change reaction rates.

A simplified one-dimensional WKB transmission estimate is:

\[
P_{\mathrm{tun}} \approx
\exp\left[-2\int_{x_1}^{x_2}
\frac{\sqrt{2m(V(x)-E)}}{\hbar}\,dx\right].
\]

This is an illustrative semiclassical expression, not a complete enzyme-rate model. Real reactions involve multidimensional coordinates, solvent/protein reorganization, vibrational motion, electrostatics, and thermal populations.

### What the evidence supports

Selected enzyme systems have experimental and theoretical evidence consistent with hydrogen tunnelling contributions. Kinetic isotope effects, temperature dependence, and donor–acceptor distance dynamics can help constrain models. Protein motions may gate reactive configurations by transiently changing distances and electrostatic environments.

### What remains disputed

A kinetic isotope effect alone does not prove tunnelling: classical zero-point-energy shifts, altered vibrational partition functions, and changes in rate-limiting steps can also produce isotope effects. Nor does the presence of tunnelling establish that an enzyme evolved to enhance it or that it increases catalytic efficiency relative to the corresponding solution reaction.

A 2026 critical review argues that tunnelling can occur but that evidence for a general enzyme-specific catalytic enhancement is not consistent; it interprets some observations as compatible with tunnelling being anticatalytic relative to a classical reference. A separate 2026 perspective surveys specific flavoenzyme and other hydrogen-transfer cases where protein dynamics and barrier geometry may modulate tunnelling contributions. These positions should be represented as an active scientific disagreement, not resolved by choosing one universal rule.

**Seedrift implication:** If ever represented, use a reaction-specific isotope-sensitive rate modifier, not a global “quantum enzyme bonus.” The reaction record would need a defined transferred nucleus, donor/acceptor geometry proxy, temperature range, isotope identity, and calibrated rate evidence.

## 4. Electron transfer and redox chains

Electron transfer is central to respiration, photosynthesis, and many microbial energy pathways. Biological systems often arrange redox cofactors—such as flavins, quinones, iron–sulfur clusters, hemes, and metal centers—so electrons can move through a sequence of energetically favorable steps.

A standard semiclassical Marcus expression for a nonadiabatic electron-transfer rate is:

\[
k_{ET} = \frac{2\pi}{\hbar}|H_{AB}|^2
\frac{1}{\sqrt{4\pi\lambda k_BT}}
\exp\left[-\frac{(\Delta G^\circ+\lambda)^2}
{4\lambda k_BT}\right].
\]

Here, \(H_{AB}\) is electronic coupling, \(\lambda\) is reorganization energy, and \(\Delta G^\circ\) is reaction free-energy change. This equation assumes a particular weak-coupling, thermalized nuclear-coordinate regime; other regimes require different treatments.

Important controls include:
- redox-potential differences and reaction free energy;
- donor–acceptor separation and intervening protein structure;
- electronic coupling and pathway connectivity;
- solvent/protein reorganization energy;
- temperature and local dielectric environment;
- competing charge recombination and reactive oxygen chemistry.

Electron tunnelling across short molecular distances is an accepted physical mechanism. But the overall efficiency of biological electron-transfer chains is not “quantum efficiency” alone. Redox energetics, structure, reorganization, proton coupling, kinetic bottlenecks, and suppression of harmful side reactions are all essential.

**Seedrift implication:** The existing bioenergetics research already separates electron donors, acceptors, energy carriers, and fluxes. If redox-chain depth is expanded, begin with reaction networks and redox potentials. A quantum treatment is only justified for a specific short-distance transfer step where electronic coupling is an important unknown.

## 5. Photosynthesis: excitons, coherence, and vibronic dynamics

When a pigment absorbs a photon, it creates an electronic excitation. In light-harvesting complexes, electronic coupling between pigments can produce excitons: excited states spread over multiple chromophores. Energy then migrates toward a reaction center, where charge separation begins.

A compact exciton model uses a Hamiltonian:

\[
H = \sum_i \epsilon_i |i\rangle\langle i|
+ \sum_{i\ne j} J_{ij}|i\rangle\langle j|.
\]

The site energies \(\epsilon_i\), couplings \(J_{ij}\), and environmental interactions determine the exciton states and dynamics. A density matrix \(\rho\) can represent both populations (diagonal terms) and coherence (off-diagonal terms). Coupling to protein vibrations and solvent causes dephasing and energy relaxation.

### Evidence and controversy

- Excitonic coupling and delocalization are established components of photosynthetic light harvesting.
- Ultrafast spectroscopy has observed oscillatory signals in photosynthetic complexes.
- Those signals can contain electronic, vibrational, and vibronic contributions; interpreting them as long-lived purely electronic coherence is not straightforward.
- Some analyses have found rapid electronic decoherence and little reason to assign a major functional role to long-lived coherence.
- More recent microscopic modeling has reported persistent excitonic coherence in the FMO complex even at room temperature, challenging simplified models and keeping the debate active.
- A 2026 review emphasizes system–bath coupling, intermediate coupling regimes, and the importance of distinguishing electronic, vibrational, and vibronic coherence.

The safest conclusion is not that photosynthesis is a quantum computer, nor that coherence is irrelevant. Photosynthesis is a quantum-mechanical molecular process with excitonic and vibronic behavior; the extent to which particular coherent dynamics improve biological performance under natural conditions remains unsettled.

**Seedrift implication:** A future photosynthetic organism could use a classical light-harvesting network with pigment coupling, spectral absorption, energy transfer, quenching, and charge-separation yield. A more detailed research tier could include exciton delocalization or short-lived coherence only if a gameplay or ecological question genuinely depends on it. Do not make coherence a universal efficiency multiplier.

## 6. Radical-pair chemistry and magnetoreception

A radical pair consists of two molecules or molecular fragments, each with an unpaired electron. Their electron spins can form singlet or triplet states. Hyperfine interactions with nearby nuclear spins, exchange coupling, dipolar coupling, and external magnetic fields influence spin-state interconversion. Because singlet and triplet products can have different chemical outcomes, a magnetic-field-dependent change in spin evolution can alter reaction yields.

Cryptochromes are leading candidate proteins. In a proposed pathway, light absorption by flavin adenine dinucleotide (FAD) initiates electron transfer through tryptophan residues, generating radical pairs. A field-sensitive change in radical-pair chemistry could affect cryptochrome lifetime or downstream signaling.

### Evidence and limitations

- Cryptochrome photochemistry and electron-transfer cascades are supported by molecular and biochemical work.
- Radical-pair spin chemistry is a physically established mechanism for magnetic-field-sensitive chemical reactions.
- Experiments and models support cryptochromes as plausible magnetosensory candidates.
- The exact radical pair, the role of light-driven versus reoxidation pathways, and the transduction from molecular state to neural behavior remain unresolved.
- A 2024 Nature Communications study proposed that an asymmetric recombination pathway and quantum-Zeno dynamics could allow a tightly bound FAD–superoxide radical pair to respond to Earth-strength fields.
- A 2025 comprehensive review highlights substantial inconsistencies, including the difficulty of explaining geomagnetic sensitivity quantitatively and reports of radiofrequency disruption at fields much weaker than some models predict.
- A 2026 computational perspective identifies realistic spin relaxation, hyperfine fluctuations, and downstream conformational signaling as major remaining challenges.

The radical-pair hypothesis is therefore plausible and important, but not a settled universal explanation for animal navigation. Magnetite-based sensing and other sensory pathways remain alternatives or potentially complementary mechanisms.

### Minimal spin model

A simplified spin Hamiltonian may include electron Zeeman, nuclear hyperfine, exchange, and dipolar terms:

\[
H_{\mathrm{spin}} =
\sum_{k=1}^{2}\mu_B\mathbf{B}\cdot\mathbf{g}_k\cdot\mathbf{S}_k
+ \sum_{k,n}\mathbf{S}_k\cdot\mathbf{A}_{kn}\cdot\mathbf{I}_{kn}
+ J\,\mathbf{S}_1\cdot\mathbf{S}_2
+ H_{\mathrm{dip}}.
\]

This is a schematic Hamiltonian. Quantitative predictions require molecular geometry, spin relaxation, realistic nuclear-spin environments, reaction kinetics, and an explicit observable.

**Seedrift implication:** A magnetic orientation trait should not be granted simply because a creature has “quantum biology.” It would require a light/cryptochrome-like photochemical pathway, a spin-sensitive reaction, suitable field strength and orientation, a downstream transduction mechanism, and a behavioral benefit. A separate magnetite-like receptor could be modeled without invoking quantum coherence.

## 7. DNA proton transfer, tautomerism, and mutation

DNA bases can transiently occupy rare tautomeric or ionized states that alter hydrogen-bonding patterns. These states can, in principle, affect base-pairing specificity during replication. Proton transfer and tunnelling have been proposed as contributors to rare tautomer formation.

The distinction between plausibility and demonstrated causation is critical:
- Rare tautomeric or mispaired states have experimental support.
- Proton transfer can show isotope-sensitive behavior.
- The claim that proton tunnelling under physiological conditions causes a complete chain from tautomer formation to nucleotide misincorporation and a heritable mutation remains unproven.
- Classical proton transfer, base ionization, polymerase dynamics, and other sources of replication error remain important alternatives.

**Seedrift implication:** Mutation should continue to arise from explicit mutation/repair/replication processes and environmental damage. Do not add “quantum mutation” as an independent random mutation generator. If a future species-specific research model needs it, treat tautomer populations as a small, conditional source of mispairing probability with clear uncertainty.

## 8. Olfaction and vibrational theories

A controversial proposal suggests that odor receptors may distinguish molecular vibrational spectra through an inelastic electron-transfer mechanism, rather than relying only on molecular shape and receptor interactions. Tests of deuterated odorants and receptor responses have not provided consistent support; at least one detailed experimental study found that selected receptors did not distinguish the tested isotopomers as the vibrational theory predicted.

Molecular recognition, receptor binding, conformational change, and downstream signaling remain the safer baseline. Vibrational sensing should not be used as an established biological capability in Seedrift.

## 9. Proton wires, hydrogen bonds, and biological water networks

Many proteins use chains of hydrogen-bonded residues or water molecules to transfer protons. Proton transport can involve structural rearrangement, hydrogen-bond network fluctuations, Grotthuss-like hopping, and nuclear quantum effects. A proton wire is not simply a fixed pipe: connectivity and transfer barriers can change as the protein and water network fluctuate.

Potential biological contexts include:
- membrane proton pumps and channels;
- ATP synthase and proton-motive force coupling;
- photosynthetic water oxidation;
- enzyme active sites;
- acid–base catalysis and redox-coupled proton transfer.

For game simulation, proton movement should usually be represented through chemical gradients, membrane potential, stoichiometry, and transport kinetics. Molecular-scale proton tunnelling is only needed for a carefully scoped reaction model.

## 10. Experimental standards: how to distinguish mechanism from metaphor

A claim of functional quantum biology should meet several criteria:

1. **Define the quantum variable.** Is it a nuclear coordinate, electron-transfer amplitude, excitonic coherence, electron spin, or another degree of freedom?
2. **Measure the right timescale.** Compare coherence or tunnelling times with reaction, relaxation, and biological signaling times.
3. **Control the environment.** Temperature, solvent, protein conformation, oxygen, light spectrum, pH, ionic strength, and sample preparation can change outcomes.
4. **Use discriminating perturbations.** Isotope substitution, magnetic-field orientation/intensity, radiofrequency perturbation, ultrafast spectroscopy, or controlled donor–acceptor geometry can help.
5. **Compare against strong classical baselines.** A classical model should be fitted and tested, not dismissed.
6. **Separate correlation from causal function.** A spectroscopic quantum signature does not establish an organism-level adaptive benefit.
7. **Replicate across conditions and laboratories.** Avoid building a universal mechanism from a single specialized assay.
8. **Quantify biological relevance.** The effect must be large and persistent enough to influence reaction yield, physiology, behavior, or fitness under realistic conditions.

A useful evidence ladder:

| Tier | Meaning | Examples |
|---|---|---|
| A — established foundation | Quantum mechanics is required for molecular description; mechanism is not a special biological exception | Chemical bonding, redox orbital structure, pigment excitons |
| B — experimentally supported local effect | A quantum contribution is measurable in a defined biological reaction | Selected hydrogen-transfer tunnelling; spin-dependent radical-pair chemistry |
| C — active functional debate | Molecular signatures exist, but organism-level role or performance benefit is unsettled | Functional value of photosynthetic coherence; cryptochrome geomagnetic compass |
| D — speculative hypothesis | Mechanism lacks robust discriminating evidence or causal chain | Vibrational quantum olfaction; tunnelling as a demonstrated general cause of DNA mutation |

Evidence tiers are assigned to claims, not entire fields. New results may change a particular claim’s tier.

## 11. Seedrift fit: where this could matter

Seedrift already has research and architecture around:
- metabolic diversity, redox donors/acceptors, and energy allocation;
- atmospheric oxygen, methane, sulfur compounds, and local emitters;
- photosynthetic and chemosynthetic ecological possibilities;
- sensory evolution, navigation, and embodied behavior;
- nonequilibrium thermodynamics, reaction networks, and explicit flux accounting.

These existing abstractions are sufficient for most gameplay-scale outcomes. Quantum biology should be an optional explanatory layer beneath a small number of molecular processes, not a replacement for ecological simulation.

### Candidate applications

**A. Redox metabolism**
- Retain explicit donor, acceptor, redox potential, free-energy yield, and rate limitation.
- Use electron-transfer distance/coupling only for selected pathway steps.
- Distinguish transfer rate from net pathway efficiency; include recombination and side reactions.

**B. Photosynthetic organisms**
- Start with wavelength-dependent absorption, pigment abundance, light availability, thermal dissipation, and reaction-center capacity.
- Add exciton coupling only for specialized organisms or research tiers.
- Keep photodamage, quenching, nutrient limits, and repair costs; never make high light or coherence universally beneficial.

**C. Magnetosensory organisms**
- Model magnetite-like sensing as one plausible non-quantum pathway.
- Model radical-pair sensing as a distinct, evidence-qualified candidate requiring photochemistry and spin-dependent reaction state.
- Include light dependence, orientation geometry, noise, temperature, and imperfect transduction.
- Never equate magnetic-field detection with a perfect compass or global coordinate knowledge.

**D. Extreme and unusual biochemistry**
- Some fictional organisms may plausibly evolve unusual redox cofactors, metal centers, pigment arrays, or proton-transfer networks.
- Their function must still satisfy energy, material, thermal, and kinetic constraints.
- “Quantum” cannot bypass reaction stoichiometry, thermodynamic limits, or finite signal-to-noise.

## 12. Proposed data contracts (research only)

If a future implementation is approved, keep the data narrow and typed.

### Quantum-sensitive reaction descriptor
- reaction_id;
- transferred_particle (electron, proton, hydrogen atom);
- donor and acceptor identifiers;
- donor_acceptor_distance_proxy;
- barrier_width/height class or calibrated rate table key;
- isotope identity;
- temperature dependence;
- evidence tier and source provenance;
- classical baseline rate;
- quantum-corrected rate range;
- uncertainty and validity domain.

### Exciton network descriptor
- pigment site identifiers;
- site energies and pairwise couplings;
- absorption bands;
- environmental dephasing/relaxation parameters;
- reaction-center sink;
- thermal dissipation and photoprotection pathways;
- model fidelity and valid timescale.

### Radical-pair sensor descriptor
- precursor photochemistry;
- radical-pair identity;
- spin-state and hyperfine parameter class;
- field magnitude/orientation sensitivity range;
- radical-pair lifetime and relaxation;
- chemical yield-to-signaling mapping;
- light/oxygen/temperature dependencies;
- competing sensory pathway;
- evidence tier and uncertainty.

These contracts are proposals, not existing Seedrift schemas.

## 13. Simulation scale and performance strategy

A full quantum-chemical or open-quantum-system solver is inappropriate for every organism or region in a real-time exploration game. Use a fidelity hierarchy:

- **Near / directly observed:** evaluate ordinary reaction kinetics and selected precomputed quantum-sensitive corrections for a small number of relevant organisms or sampled processes.
- **Mid-range:** use species-level reaction yields, phenotype traits, and coarse energetic outcomes.
- **Far-range:** use regional population and metabolic flux summaries; no molecular state evolution.
- **Dormant:** advance only bounded aggregate reaction or energy ledgers, if necessary, without maintaining molecular trajectories.

Recommended computational techniques:
- precompute rate tables over validated temperature and geometry ranges;
- use lookup interpolation with explicit bounds and fallback to classical kinetics;
- cache by reaction type, isotope, temperature bin, and environment class;
- keep stochastic reaction events seeded and reproducible;
- preserve energy, electron, proton, and mass accounting;
- do not use arbitrary floating-point coherence values as a universal “organism intelligence” or “fitness” statistic.

## 14. Failure modes and safeguards

Avoid:
- claiming all biological chemistry is uniquely quantum;
- describing enzymes as quantum computers;
- treating tunnelling as automatically catalytic or adaptive;
- equating spectroscopy oscillations with long-lived electronic coherence;
- treating a radical-pair hypothesis as proven bird navigation;
- treating weak magnetic field effects as universal or reliably beneficial;
- presenting quantum olfaction as established;
- using proton tunnelling as a settled general explanation of mutation;
- adding arbitrary quantum bonuses to metabolism, perception, evolution, or cognition;
- confusing molecular quantum effects with macroscopic entanglement or consciousness.

Require:
- a named molecular mechanism;
- a specific observable and scale;
- a strong classical baseline;
- a valid temperature/environment domain;
- uncertainty and provenance;
- conservation and thermodynamic consistency;
- a demonstrated reason the mechanic matters to the player or ecosystem.

## 15. Research conclusions and priority

1. **Highest practical relevance:** local electron-transfer and redox chemistry, because Seedrift already models metabolic pathways and energy budgets.
2. **Strong but specialized:** hydrogen/proton tunnelling in selected reactions; evidence must remain reaction-specific and the catalytic benefit is disputed.
3. **Important but unsettled function:** photosynthetic exciton/vibronic dynamics; preserve the distinction between delocalization, coherence, and improved biological efficiency.
4. **Promising sensory frontier:** cryptochrome radical-pair magnetoreception; require a complete molecular-to-behavioral causal chain and compare magnetite alternatives.
5. **Do not operationalize yet:** quantum olfaction and tunnelling-driven mutation without stronger discriminating evidence.

The most useful next scientific frontier after this synthesis is **molecular biophysics of membranes and electrochemical gradients**: membrane potential, ion channels, proton-motive force, mechanosensitive channels, membrane phase behavior, and coupling between bioelectric signaling and organism-scale behavior. This extends the existing bioenergetics and sensory research without overgeneralizing quantum claims.

## 16. Selected research sources

- Ben-Tal, N. (2026). “How important are quantum mechanical effects in controlling biological functions: Enzymes, electron transfer and bird navigation.” *Protein Science*. Critical review emphasizing evidence standards and limits on claims of enzyme-enhanced tunnelling. https://doi.org/10.1002/pro.70683
- “New Insight into Quantum Mechanical Hydrogen Tunneling in Enzymes” (2026). Perspective on flavoenzymes, ribonucleotide reductase, COMT, protein dynamics, and methodological challenges. https://pubmed.ncbi.nlm.nih.gov/41540674/
- Jha et al. (2026). “Quantum coherent dynamics in photosynthetic protein complexes.” *Chemical Society Reviews*. Review of excitonic, electronic, vibronic, and system–bath dynamics. https://doi.org/10.1039/D5CS00948K
- “Full microscopic simulations uncover persistent quantum effects in primary photosynthesis” (2025). Reports persistent excitonic coherence in FMO simulations at 77 K and room temperature. https://pmc.ncbi.nlm.nih.gov/articles/PMC13155558/
- “Nature does not rely on long-lived electronic quantum coherence for photosynthetic energy transfer” (2017). Contrasting analysis reporting rapid electronic decoherence and questioning functional significance. https://pmc.ncbi.nlm.nih.gov/articles/PMC5559008/
- “Magnetosensation: the unsolved mystery” (2025/2026 review). Reviews competing mechanisms and unresolved cryptochrome/radical-pair issues. https://doi.org/10.1152/physrev.00032.2025
- “Magnetosensitivity of tightly bound radical pairs in cryptochrome is enabled by the quantum Zeno effect” (2024). https://www.nature.com/articles/s41467-024-55124-x
- “What Computational Simulations Tell Us about Cryptochromes in Magnetoreception” (2026). Discusses photochemistry, spin dynamics, and downstream signaling uncertainties. https://pubmed.ncbi.nlm.nih.gov/42975165/
- “Implausibility of the vibrational theory of olfaction” (2015). Experimental challenge to isotope-based predictions of vibrational olfaction. https://pmc.ncbi.nlm.nih.gov/articles/PMC4450420/
- “A Review of Quantum Principles in Oncology” (2026). Summarizes the evidence gap between tautomeric DNA states and a demonstrated proton-tunnelling-to-mutation causal chain. https://www.mdpi.com/2673-4125/6/5/100

---
**Status:** Research synthesis only. No gameplay code, quantum solver, tests, audits, runtime validation, pull request creation, merge, or main-branch modification is included or claimed.
