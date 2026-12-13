# Seedrift Research — Cosmic Origins, Quantum Cosmology, Initial Conditions, and the Emergence of Spacetime (2026-12-13)

**Status:** research synthesis and architecture proposal; not a validated theory of cosmic origins and not a runtime implementation.

## 1. Why this dependency must precede the existing cosmology work

Seedrift's current research increasingly describes later stages—cosmic structure, stars, planetary systems, geochemistry, and life—but those stages presuppose an initial cosmological state. A scientifically honest universe simulation must expose that boundary rather than silently instantiate a ready-made star field or a game-like collection of planets.

The scope here is deliberately divided into:
1. what the hot Big Bang framework robustly describes;
2. what is inferred about still-earlier epochs;
3. candidate quantum-cosmology descriptions of an initial boundary or pre-hot-Big-Bang phase;
4. what remains unknown and therefore cannot be represented as established physics;
5. how Seedrift should encode these epistemic boundaries.

The Big Bang is not an explosion of matter into pre-existing empty space. In standard cosmology, the scale factor of space evolves; the observable universe was once much hotter and denser. Extrapolating classical general relativity backwards reaches a regime where the classical description ceases to be reliable. A mathematical singularity is not a measured physical state and is not, by itself, an explanation of creation.

## 2. Evidence-backed hot Big Bang history

The hot Big Bang framework is supported by several independent observational pillars:
- expansion of the universe, described on large scales by relativistic cosmology;
- the cosmic microwave background (CMB), including its near-blackbody spectrum, anisotropies, and acoustic structure;
- primordial light-element abundances, especially deuterium and helium, consistent with Big Bang nucleosynthesis;
- growth of large-scale structure from small primordial perturbations under gravitational evolution.

The Particle Data Group's 2025 Big-Bang Cosmology review is an appropriate current baseline for the standard model and its evidence. The PDG CMB review summarizes parameter constraints and the success of base-ΛCDM in fitting CMB observations. These are constraints on a cosmological model, not direct observations of the absolute beginning.

### 2.1 A timeline that does not pretend to know more than it does

| Regime / epoch | What can be represented | Epistemic status and limits |
|---|---|---|
| Quantum-gravity regime / putative origin | Candidate boundary conditions, quantum state proposals, or a parameterized unknown boundary | No empirically established complete theory of quantum gravity; do not claim a known physical event at t = 0 |
| Inflationary or other very-early accelerated phase | Model-dependent expansion history and primordial perturbation generation | Inflation is a leading framework with explanatory successes, but the mechanism, field content, duration, and unique model are unsettled; direct primordial tensor evidence remains absent |
| Reheating / transition to hot plasma | Conversion of an assumed inflationary-sector energy into particles and radiation | Depends on the selected early-universe model; microphysics not established |
| Hot radiation-dominated plasma | Relativistic species, thermal history, expansion, reaction rates | Standard framework strongly constrained after the earliest uncertain intervals |
| Big Bang nucleosynthesis | Light-nuclei reaction network and abundance predictions | Quantitatively testable against observed primordial abundances |
| Recombination / photon decoupling | Plasma-to-neutral-atom transition and CMB last-scattering observables | Strongly constrained by CMB data |
| Dark ages, first stars, reionization | Gravitational growth, gas cooling, first luminous objects and ionization | Increasingly complex astrophysical modeling; uncertainties in first-star and feedback details |
| Galaxies and later structure | Dark-matter and baryonic structure formation | Model-dependent subgrid and feedback uncertainties remain |

Do not assign a numerical age to the quantum-gravity boundary as if it were a measured timestamp. The often-quoted Planck time is a scale at which quantum-gravity effects are expected to matter dimensionally; it is not a verified snapshot of creation.

## 3. What could “from nothing” mean?

The phrase conflates different physical and philosophical ideas. Seedrift must keep them separate.

### 3.1 Absolute nothingness

Absolute nothingness means no spacetime, no fields, no laws, no quantum state, no vacuum, and no physical possibilities. Current physical models do not demonstrate a transition from this metaphysical absence into a universe. A quantum vacuum is not nothing: it is a state of a physical theory with structure and laws. A quantum fluctuation presupposes a quantum state and a framework in which fluctuations are defined.

The Stanford Encyclopedia of Philosophy's *Philosophy of Cosmology* explicitly discusses this distinction and the epistemic limits of initial-state explanations. This is not merely word choice: a simulator that starts with a vacuum field or a wave function has already specified a mathematical/physical structure.

### 3.2 Classical singularity

Classical general relativity can yield past-incomplete cosmological solutions under broad conditions. A singularity theorem signals limits to classical spacetime description; it does not provide the missing quantum dynamics or establish that a literal point of infinite density existed as a physical object.

Seedrift must not render the singularity as a tiny ball that explodes. Nor should it claim that the equations are valid arbitrarily close to it.

### 3.3 Quantum vacuum and quantum creation proposals

Some quantum-cosmology proposals use a quantum state, path integral, tunneling boundary condition, or vacuum-like configuration to assign amplitudes/probabilities to possible universes. These are mathematical frameworks, not established observations of a universe emerging from absolute nothingness. Their predictions depend on assumptions about the action, contour, boundary conditions, degrees of freedom, and interpretation of probability.

### 3.4 No-boundary proposal

The Hartle–Hawking no-boundary proposal treats the universe quantum mechanically and defines a wave function through a sum over regular geometries without a past boundary in the relevant formulation. It aims to provide a quantum theory of initial conditions and avoid a classical Big Bang singularity in the model. It does not mean that an experimentally observed universe appeared from literal nothing. The proposal has technical issues and competing interpretations; it remains a research program.

A useful review is Jean-Luc Lehners, *Review of the No-Boundary Wave Function*, Physics Reports 1022 (2023), arXiv:2303.08802. It surveys canonical and path-integral approaches, minisuperspace, perturbations, classicality, and Picard–Lefschetz methods.

### 3.5 Tunneling proposals

Vilenkin-style tunneling proposals use a quantum boundary condition to describe nucleation/creation of an expanding universe. The word “nothing” in this context is technical and does not automatically mean metaphysical nothingness. Such proposals are not experimentally established and should not be promoted to canonical Seedrift physics.

### 3.6 Bounce and pre-Big-Bang families

Loop quantum cosmology and other quantum-gravity-inspired approaches sometimes replace a classical singularity with a bounce from a contracting phase. Other proposals include ekpyrotic/cyclic scenarios, emergent-universe models, and string-inspired pre-Big-Bang scenarios. These are distinct hypotheses with different assumptions and observational consequences. None is currently established as the actual history of our universe.

A bounce model is not a license to assert an earlier universe as fact. A contracting phase, if represented, must be explicitly tagged as a selected hypothesis with its own initial/boundary conditions and observational constraints.

## 4. Inflation: useful, but not a proven origin story

Inflation is a family of early accelerated-expansion models. It can account for several otherwise puzzling features of the observable universe and provides a mechanism by which quantum fluctuations can seed primordial density perturbations. However:
- no unique inflaton field or potential has been identified;
- the inflationary energy scale and reheating details are model-dependent;
- primordial gravitational waves from inflation have not been detected;
- alternative early-universe mechanisms exist for some explanatory targets;
- inflation does not, by itself, explain why there is a universe, why its laws hold, or what preceded inflation.

The 2025 Particle Data Group review of inflation should be used as a current technical baseline. It discusses the need for a dynamical exit/reheating mechanism and the role of fluctuations in generating structure. Seedrift should represent inflation as a selectable model family, not a mandatory cinematic event or an established absolute beginning.

## 5. What the evidence actually constrains

The CMB constrains the background cosmology and statistical properties of primordial perturbations. Big Bang nucleosynthesis constrains the early thermal history and baryon density through light-element yields. Large-scale structure constrains how perturbations grow. These observations do not directly measure the wave function of the universe, the pre-inflationary state, or an absolute creation event.

A practical reference set:
- Particle Data Group, *Big-Bang Cosmology*, 2025 review: https://pdg.lbl.gov/2025/reviews/rpp2025-rev-bbang-cosmology.pdf
- Particle Data Group, *Inflation*, 2025 review: https://pdg.lbl.gov/2025/reviews/rpp2025-rev-inflation.pdf
- Particle Data Group, *Cosmic Microwave Background*, 2025 review: https://pdg.lbl.gov/2025/reviews/rpp2024-rev-cosmic-microwave-background.pdf
- Planck Collaboration, *Planck 2018 results. VI. Cosmological parameters*, A&A 641, A6 (2020): https://doi.org/10.1051/0004-6361/201833910
- J.-L. Lehners, *Review of the No-Boundary Wave Function*, Physics Reports 1022 (2023): https://doi.org/10.1016/j.physrep.2023.06.002 ; arXiv:2303.08802 https://arxiv.org/abs/2303.08802
- Stanford Encyclopedia of Philosophy, *Philosophy of Cosmology*: https://plato.stanford.edu/entries/cosmology/

## 6. Seedrift architecture: no prebuilt universe and no false certainty

The universe should not be populated by pre-authored stars, planets, continents, or organisms. It should be generated through a chain of model states and physical transitions. But this does not mean the software can derive existence from literal nothing using known equations. The first executable state must be an explicit model boundary.

### 6.1 Cosmological model manifest

Every run should declare:
- cosmological model family and version (e.g. baseline ΛCDM background);
- spatial topology and curvature assumptions;
- expansion-history parameters and parameter covariance;
- matter/radiation/relativistic-species content;
- dark-matter and dark-energy parameterization;
- primordial perturbation spectrum, statistical assumptions, and random-field realization;
- inflation/reheating model, if selected;
- earliest supported epoch and reason for choosing it;
- unsupported/unknown earlier regime;
- observational datasets, likelihoods, calibration provenance, and parameter posterior;
- numerical method, resolution, random seed/stream version, and reproducibility scope.

A parameter posterior is not the same thing as a single “true” parameter set. Runs should sample from documented distributions or expose a clearly labeled fiducial realization.

### 6.2 Two separate modes

**Evidence-constrained forward cosmology:** Start at the earliest epoch for which the chosen effective equations and calibrated inputs are defensible. Evolve expansion, radiation/matter content, perturbations, nucleosynthesis, recombination, and structure formation with explicit approximation boundaries.

**Quantum-cosmology research sandbox:** Allow experimental implementations of no-boundary, tunneling, bounce, or other proposals only behind separate model identifiers. These must never silently overwrite the evidence-constrained baseline. Their output is a conditional consequence of assumptions, not a claim that the proposal is true.

### 6.3 Causal generation pipeline

The forward pipeline should be dependency-driven:

1. Boundary/model declaration and uncertainty sample.
2. Background spacetime expansion and thermal history.
3. Quantum/primordial perturbation prescription (where the model supports it).
4. Radiation and matter evolution.
5. Primordial nucleosynthesis and abundance fields.
6. Recombination and radiation transport.
7. Gravitational growth of dark-matter and baryonic structure.
8. Gas dynamics, cooling, feedback, and star formation.
9. Stellar evolution and nucleosynthesis.
10. Planetary disks, planet formation, and planetary evolution.
11. Geochemistry, prebiotic networks, and possible life histories.

Each stage consumes the previous stage's state and provenance. No stage may inject a star, planet, or organism simply to make a scene visually interesting. A visualization may use a statistically sampled representative volume, but it must disclose its scale, selection function, and coarse-graining.

### 6.4 Conservation and constraint caveats

Do not naively impose a single global Newtonian energy-conservation ledger on an expanding relativistic universe. In general relativity, covariant local conservation is expressed through stress-energy conservation, while a globally conserved total energy need not be definable in a generic dynamical spacetime. The cosmological background equations and perturbation equations must preserve their appropriate constraints. Numerical drift should be reported as numerical error, not patched by inventing physical energy.

### 6.5 Scale and representation

A full universe cannot be simulated particle-by-particle. The engine needs a hierarchy:
- relativistic background and linear perturbation solvers;
- particle-mesh / N-body gravity for nonlinear dark-matter structure;
- hydrodynamics and radiation/chemistry closures for baryons;
- subgrid models with calibrated uncertainty;
- zoom regions and adaptive resolution;
- transfer contracts preserving appropriate moments, fields, constraints, and provenance.

A visually continuous 3D universe can be rendered from these fields, but the renderer is a projection of model state—not the source of physical objects.

## 7. Validation ladder

Before any claim of cosmological implementation, require:
1. analytic homogeneous-background solutions and Friedmann-equation residuals;
2. independent comparison against a trusted background solver for selected parameter sets;
3. linear growth-factor and transfer-function benchmarks;
4. primordial power-spectrum statistics and random-field ensemble checks;
5. BBN abundance comparisons to published reference calculations;
6. recombination history and CMB observables against established codes/data;
7. N-body test problems, convergence, force accuracy, and power-spectrum comparisons;
8. baryonic closure and feedback validation against observations, with uncertainty;
9. cross-resolution and zoom-boundary consistency;
10. end-to-end provenance and reproducibility tests.

CLASS and CAMB can be external benchmark oracles where appropriate; they should not become mandatory runtime dependencies by assumption. Matching a benchmark is verification against that benchmark, not proof that the underlying cosmological model is the true origin of the universe.

## 8. Explicit unknowns and prohibited claims

Current unresolved areas include:
- the correct quantum theory of gravity;
- whether time or classical spacetime has a meaningful continuation before the hot Big Bang;
- whether inflation occurred and, if so, its exact mechanism;
- the physical origin of primordial perturbations;
- the matter-antimatter asymmetry mechanism;
- the identity and microphysics of dark matter;
- the nature of dark energy;
- whether any bounce, cyclic, no-boundary, tunneling, or emergent-universe proposal describes reality.

Seedrift must not claim:
- that the Big Bang is experimentally proven creation from absolute nothing;
- that a vacuum fluctuation is literally nothing;
- that the Planck time is an observed first instant;
- that inflation or a specific quantum-cosmology proposal is settled fact;
- that simulated random initial conditions are a reconstruction of the unique actual universe;
- that rendering a 3D star field constitutes cosmological simulation.

## 9. Research conclusion and next dependency

This work establishes a scientifically cautious origin boundary and a design for separating evidence-constrained cosmology from speculative quantum-cosmology experiments. It does **not** solve the origin of the universe, validate a quantum-gravity theory, or implement cosmology in Rust.

The next work should not jump to another downstream domain. It should complete the Gate 0 foundations closure (constitutive-model provenance, integrated VVUQ, cross-domain constraint handling), then produce a minimal Rust cosmological-background prototype with analytic/CLASS-oracle comparisons before attempting 3D structure formation. In parallel, the quantum-cosmology sandbox can be specified as a separate research module, but only after choosing a mathematically explicit proposal and its assumptions.
