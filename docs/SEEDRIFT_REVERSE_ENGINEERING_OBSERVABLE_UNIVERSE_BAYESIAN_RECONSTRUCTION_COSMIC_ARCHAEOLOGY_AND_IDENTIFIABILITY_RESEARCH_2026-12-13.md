# Seedrift Research — Reverse Engineering the Observable Universe: Bayesian Reconstruction, Cosmic Archaeology, Identifiability, and Forward-Model Validation (2026-12-13)

**Status:** research synthesis and architecture specification. This is not a claim that the unique history of the entire universe can be recovered, and it is not a runtime implementation.

## 1. Research objective

Seedrift should treat the real observable universe as a constrained inverse problem. We do not begin by placing stars, galaxies, planets, continents, or organisms into a scene. We begin with observations and ask which physical histories could have generated them.

This is a scientific reconstruction strategy, not literal reversal of time. Physical evolution is generally many-to-one at the level of available observations: information is lost through mixing, nonlinear evolution, projection onto the past light cone, finite resolution, noise, selection effects, and incomplete knowledge of the governing physics. Therefore, the defensible output is usually a probability distribution over histories, not a single recovered movie.

The central loop is:

1. ingest observations with provenance and instrument/selection metadata;
2. define candidate physical models and their validity domains;
3. infer latent states, parameters, and nuisance parameters;
4. evolve each candidate forward through the physical model;
5. synthesize what an observer/instrument would measure;
6. compare synthetic and actual observations;
7. test residuals, posterior predictive adequacy, and independent predictions;
8. retain multiple viable histories where the evidence cannot distinguish them.

## 2. The forward model is the foundation of the inverse problem

An inverse solver cannot compensate for a physically incorrect forward model. For a model family M, physical parameters theta, latent initial/state variables x, nuisance/calibration variables eta, and observed data D, write:

```
D_model = O_eta( R[ F_M(x, theta) ] )
```

where:
- F_M is the physical evolution model;
- R maps physical state to radiation/signals and propagates them along the relevant light cone;
- O_eta represents instrument response, survey mask, selection, calibration, noise, and data processing;
- D_model is the synthetic observation in the same data space as D.

The inference target is conceptually:

```
p(x, theta, eta, M | D)
  proportional to
p(D | x, theta, eta, M)
p(x | theta, M)
p(theta | M)
p(eta | M)
p(M)
```

This is a schematic hierarchical Bayesian model, not a universal likelihood formula. Some problems have tractable likelihoods; others require simulation-based inference, approximate likelihoods, or carefully validated emulators. Priors must be explicit, physically motivated, versioned, and subjected to sensitivity analysis.

**Non-negotiable rule:** compare data with synthetic observations, not with hidden simulator state. A telescope does not directly observe a 3D density field, a star's true age, or a galaxy's complete history. It measures photons, spectra, time series, angles, redshifts, and detector outputs after instrumental and astrophysical transformations.

## 3. Why the inverse is not a simple reverse-time simulation

Several distinct limitations must be represented.

### 3.1 Non-identifiability

Different parameter/state combinations can yield observationally indistinguishable predictions. Examples include:
- cosmological parameter degeneracies where one observable constrains combinations of parameters rather than each separately;
- galaxy stellar-population age–metallicity–dust degeneracies;
- stellar mass, age, distance, extinction, and binary-interaction degeneracies;
- planet mass/radius/composition/atmosphere degeneracies;
- chemical reaction networks where multiple pathways yield the same measured products.

No optimizer or neural network can recover information absent from the data. When parameters are non-identifiable, Seedrift should report the constrained combinations and posterior correlations, not output false precision.

### 3.2 Instability and ill-conditioning

Even if two candidate states produce mathematically different observables, their difference may be smaller than measurement noise, calibration uncertainty, or model discrepancy. Small observational errors can then cause large changes in the inferred history. Regularization or priors can stabilize the problem, but they add assumptions and must be disclosed.

### 3.3 Projection and the past light cone

Astronomical observations are not a simultaneous photograph of the universe. More distant objects are observed at earlier cosmic times. A sky map combines sources at different lookback times, and redshift-space coordinates are not identical to real-space positions. Reconstructing a 3D spatial volume requires geometry, a cosmological model, peculiar-velocity treatment, survey selection, and uncertainty propagation.

### 3.4 Cosmic variance and one observed universe

We observe one realization of the universe, not an ensemble of independent universes. Finite volume and large-scale modes create cosmic variance. Simulations can generate ensembles under a model, but they do not create additional observations of our universe.

### 3.5 Model discrepancy

The selected equations, subgrid closures, astrophysical prescriptions, and instrument models are imperfect. A fit can be numerically excellent while the model is physically wrong or incomplete. Include discrepancy terms or robust alternatives where justified; never allow arbitrary discrepancy to absorb every failure and make the model unfalsifiable.

## 4. Established reconstruction precedent: BORG

A particularly relevant precedent is Bayesian Origin Reconstruction from Galaxies (BORG). BORG uses a physical forward model of gravitational structure formation and Bayesian sampling to infer plausible earlier density fields from observed galaxy distributions. It samples an ensemble of initial conditions compatible with the observations rather than simply integrating the observed galaxy map backwards.

Key research:
- Jasche & Wandelt (2013), * Bayesian physical reconstruction of initial conditions from large-scale structure surveys*, MNRAS 432, 894: https://doi.org/10.1093/mnras/stt449
- Jasche & Lavaux (2019), *Physical Bayesian modelling of the non-linear matter distribution: New insights into the nearby universe*, A&A 625, A64: https://doi.org/10.1051/0004-6361/201834 थाना
- Porqueres et al. (2023), *Field-based physical inference from peculiar velocity tracers*, MNRAS 518, 4191: https://doi.org/10.1093/mnras/stac3346
- Doeser et al. (2024), *Bayesian inference of initial conditions from non-linear cosmic structures using field-level emulators*, MNRAS 535, 1258: https://doi.org/10.1093/mnras/stae2480
- Recent methodological work continues to address the ill-posedness, computational cost, differentiability requirements, and posterior sampling of these high-dimensional reconstructions.

BORG is not a reverse-engineering solution for the entire universe. Its demonstrated scope is constrained cosmological volume/field reconstruction under a specified cosmological model and observational dataset. It is an architectural precedent for Seedrift's inference layer.

## 5. Observational evidence must be joined without erasing its distinct meaning

Seedrift should build a typed observation registry. Each observation record needs:
- source facility/survey and release/version;
- raw or derived data status and exact data product;
- measurement units, coordinate convention, time system, and calibration;
- uncertainty/covariance representation and correlations;
- angular/redshift/temporal/spatial selection function;
- mask, completeness, detection threshold, and censoring;
- foreground/background contamination model;
- processing pipeline and software version;
- likelihood or summary-statistic definition;
- provenance and license/access terms;
- validity caveats and known systematics.

### 5.1 Cosmological probes

| Probe | What it constrains | Main forward-model concerns |
|---|---|---|
| CMB temperature/polarization/lensing | Early plasma physics, geometry, primordial perturbations, integrated matter distribution | Beam, masks, foregrounds, transfer functions, covariance, likelihood |
| BAO | Distance scale and expansion history relative to sound horizon | Reconstruction, tracer bias, redshift-space distortions, survey window |
| Type Ia supernovae | Relative luminosity distance vs redshift | Calibration, selection, population evolution, dust, absolute magnitude degeneracy |
| Weak lensing | Integrated matter distribution and geometry | Shape noise, intrinsic alignments, shear calibration, photo-z, baryonic effects |
| Galaxy clustering/redshift surveys | Growth and geometry; density/velocity statistics | Bias, redshift-space distortions, fiber/target selection, completeness |
| Lyman-alpha forest | Intergalactic neutral-hydrogen absorption and large-scale structure at high redshift | Thermal history, UV background, continuum fitting, resolution, noise |
| Primordial abundances | BBN expansion/particle content and baryon density | Nuclear reaction rates, astrophysical processing, abundance systematics |
| Gravitational waves/standard sirens | Luminosity distance and source population/cosmology | Selection, inclination, waveform systematics, host/redshift association |

Do not average incompatible probes into one number before modeling their different systematics and shared dependencies. Joint inference needs a joint covariance/likelihood or a defensible factorization.

### 5.2 Current data example: DESI DR2

The DESI collaboration's DR2 publications page records releases from March 2025 and July 30, 2026, including BAO and Lyman-alpha forest cosmological analyses, plus released cosmology chains and posterior maximization products. The July 2026 Lyman-alpha full-shape analysis reports improved precision and a central result moving toward the fiducial ΛCDM prediction compared with an earlier BAO-only measurement; it does not settle the nature of dark energy. Seedrift must ingest the actual released chains, likelihood assumptions, and data products, not a headline or a single preferred parameter value.

Sources:
- DESI DR2 publications and data products: https://data.desi.lbl.gov/doc/papers/dr2/
- DESI 30 July 2026 Lyman-alpha results overview: https://www.desi.lbl.gov/2026/07/30/new-desi-dr2-lyman-alpha-results-shed-light-on-dark-energy/
- DESI DR1 cosmological constraints paper collection: https://iopscience.iop.org/collections/jcap-240419-01

The 2026 result is a good example of why Seedrift needs data-release versioning and model-comparison provenance: a new observable and fuller analysis can change the strength and direction of an inference without making the previous measurement fraudulent or the new model automatically true.

## 6. Cosmic archaeology: reconstructing history from surviving records

The inverse framework extends beyond cosmological parameters.

### 6.1 Galaxy archaeology

Galaxies retain partially mixed records of their histories:
- stellar ages and age distributions;
- elemental and isotopic abundance patterns;
- spatial metallicity gradients;
- stellar kinematics and orbital actions;
- gas fractions, phases, and inflows/outflows;
- star-formation histories;
- satellite populations and merger debris.

These observables jointly constrain assembly histories, but none is a perfect timestamp. Stellar populations are mixtures; abundances reflect nucleosynthetic yields, delay-time distributions, gas flows, mixing, and selection. Chemical evolution must be modeled with conservation of each tracked element and explicit source terms.

Recent 2026 work on extragalactic chemical archaeology uses oxygen metallicity gradients and simulations to reconstruct a spiral galaxy's growth over billions of years. This is a promising method, not a universal unique reconstruction technique:
https://current.fas.harvard.edu/stories/new-space-archaeology-uncovers-billions-years-of-galactic-history

JWST and ALMA observations of early galaxies are another example of combining complementary spectral windows. Recent review:
https://www.nature.com/articles/s41550-025-02726-0

### 6.2 Stellar archaeology

A star's present spectrum, luminosity, oscillations, rotation, magnetic activity, and chemical composition constrain its internal state and evolutionary history. Inference must account for:
- stellar evolution model uncertainty;
- atmosphere and radiative-transfer models;
- opacity and equation-of-state inputs;
- nuclear reaction rates;
- convection and mixing prescriptions;
- mass loss, rotation, magnetic fields, and binary interaction;
- distance, extinction, and observational selection.

A measured abundance is not automatically the star's birth abundance; diffusion, dredge-up, and stellar evolution can alter surface composition.

### 6.3 Planetary and geochemical archaeology

Planetary histories can be constrained from:
- isotope systems and radiometric ages;
- elemental and mineralogical composition;
- crater populations and impact chronology;
- orbital architecture and resonances;
- volatile inventories and isotopic fractionation;
- mantle, crust, and atmospheric signatures;
- meteorites and returned samples.

The inverse model must consider open-system behavior, differentiation, alteration, impacts, atmospheric escape, and sampling bias. A present-day planetary state rarely uniquely identifies its full past.

### 6.4 Life's history

The fossil record, phylogenies, molecular clocks, comparative genomics, and geochemical biosignatures constrain evolutionary history, but each has distinct limitations. Molecular-clock dates depend on calibrations and evolutionary models; horizontal gene transfer and extinction complicate phylogenetic reconstruction; ancient biosignatures may be ambiguous. Life's origin is not currently reconstructable as a single confirmed pathway from available evidence.

## 7. Inference methods: use the simplest method that honestly solves the problem

### 7.1 Explicit likelihood and Bayesian sampling

Where a trustworthy likelihood is available, use established sampling and parameter-estimation methods. Preserve posterior chains, convergence diagnostics, effective sample sizes, prior sensitivity, covariance, and likelihood decomposition.

### 7.2 Field-level inference

When spatial correlations contain information that summary statistics discard, infer fields directly (e.g. density and velocity fields) using differentiable or otherwise sampleable forward models. This is computationally expensive and depends on the forward approximation's accuracy.

### 7.3 Simulation-based inference (SBI)

When the likelihood is intractable but forward simulations are possible, SBI can learn posterior, likelihood, or likelihood-ratio estimators from parameterized simulations. It is not magic reverse engineering: inference is only as trustworthy as the simulator coverage, observational model, training distribution, diagnostics, and validation.

Required SBI checks:
- simulation-based calibration (SBC) under the assumed generative model;
- posterior coverage and rank statistics;
- held-out simulation tests and out-of-distribution detection;
- sensitivity to prior boundaries and summary compression;
- posterior predictive checks;
- comparison to known analytic/tractable cases;
- calibration under model mismatch and observational systematics;
- explicit failure if the observed data lie outside validated simulator support.

Recent work explores multi-fidelity transfer learning to reduce the cost of high-fidelity cosmological simulations, but low/high-fidelity mismatch must be quantified and the posterior validated against high-fidelity cases:
https://academic.oup.com/mnras/article/542/4/3231/8245134

A 2026 review emphasizes SBI diagnostics and simulation-budget limitations:
https://arxiv.org/abs/2605.10719

### 7.4 Emulators

An emulator approximates a forward solver for speed. It must have a training domain, error model, version, and out-of-domain guard. Never extrapolate silently beyond the training distribution. A fast inaccurate emulator can produce a confidently wrong posterior.

### 7.5 Model comparison

Compare model families using predictive adequacy and appropriately defined evidence/criteria, with care about prior dependence and approximation error. A more flexible model can fit more data without being a better explanation. Reserve independent observations for predictive checks when possible.

## 8. Seedrift inverse-model architecture

Propose the following independent layers:

1. **Observation Catalog** — immutable dataset identity, release, schema, units, calibration, uncertainty, masks, selection and provenance.
2. **Physical Model Registry** — equations, parameterization, closures, calibration sources, validity range, model discrepancy, uncertainty and version.
3. **Forward Simulator** — evolves physical state with solver contracts and produces latent physical observables.
4. **Observation Operator** — light-cone projection, radiation/chemistry/stellar population synthesis as appropriate, instrument response, survey selection and noise.
5. **Inference Engine** — likelihood-based sampling or SBI, priors, nuisance parameters, model families and posterior storage.
6. **Diagnostics and Falsification** — convergence, identifiability, posterior predictive checks, residual maps, independent validation and failure reporting.
7. **Reconstruction Ensemble** — multiple plausible histories, not a single deterministic timeline.
8. **Provenance Graph** — each inferred value linked to observations, model versions, priors, solver versions, random streams and derived transformations.
9. **Visualization** — render posterior samples and uncertainty fields; do not replace uncertainty with one cinematic history.

Each inference result should state: what is directly measured, what is derived under a model, what is inferred probabilistically, what is prior-dominated, what is unidentifiable, and what is unknown.

## 9. Cross-domain reconstruction contract

For every domain, define:
- observable vector and measurement process;
- latent state and parameter vector;
- forward equations and numerical approximation;
- boundary/initial conditions;
- nuisance and calibration parameters;
- prior information and its provenance;
- likelihood or simulation-based discrepancy;
- identifiable parameter combinations;
- uncertainty and model discrepancy;
- independent validation data;
- posterior predictive acceptance criteria;
- failure conditions and out-of-domain behavior.

The same contract applies from cosmology to stellar interiors, planetary geology, geochemistry, and biology, but the equations and evidence differ. Do not force one universal inverse algorithm onto all domains.

## 10. Proposed staged reconstruction program

### Stage A — foundation before inference
Finish Gate 0: constitutive-model provenance, numerical and stochastic semantics, cross-domain conservation/constraint review, and integrated VVUQ. The inverse layer inherits all these contracts.

### Stage B — reproducible cosmological background inference
Implement or bind a minimal Rust forward background solver only after its equations and tests are specified. Fit a small, explicit parameter set to published expansion-history constraints. Compare against independent trusted codes and released likelihood/chain products. Keep the inference driver separate from the physical solver.

### Stage C — linear perturbations and CMB/BAO observables
Add transfer functions and linear growth, then synthetic observables and likelihood interfaces. Validate independently before nonlinear structure.

### Stage D — constrained initial density field
Study BORG's architecture and data assumptions; reproduce a small published/mock benchmark before designing a Seedrift-native field-level reconstruction. Do not claim to reconstruct the actual full universe from a toy cube.

### Stage E — nonlinear structure and cosmic archaeology
Use ensembles of forward simulations and observational operators. Incorporate galaxies, Lyman-alpha forest, lensing, and chemical/stellar archaeology as their forward models become validated.

### Stage F — stars, planets, geochemistry, and life
Infer distributions of possible histories from observations and physical models. Do not let downstream evidence retroactively force an unsupported unique cosmic origin.

### Stage G — quantum-cosmology hypotheses
Keep early-origin proposals in a separate model-comparison sandbox. They can only be assessed against actual derived predictions and available observations; they cannot be chosen because their animation looks compelling.

## 11. Research conclusion

Reverse engineering is a powerful way to organize Seedrift, and there is a mature scientific precedent in Bayesian physical reconstruction of cosmological initial conditions. But the object reconstructed is a posterior ensemble conditional on a model, observations, priors, and observational operators—not a guaranteed exact copy of every event in the universe.

The immediate priority remains Gate 0, especially constitutive-model provenance and integrated VVUQ. The next implementation target should be a small, benchmarked Rust forward cosmological background model, paired with an independently validated inference harness. Do not begin with a visually rich universe renderer or a machine-learning model that guesses histories without a validated forward physical model.

## 12. References

1. Planck Collaboration (2020), *Planck 2018 results. VI. Cosmological parameters*, A&A 641, A6. https://doi.org/10.1051/0004-6361/201833910
2. DESI Collaboration, DR2 publication/data index (releases March 2025 and July 2026). https://data.desi.lbl.gov/doc/papers/dr2/
3. DESI Collaboration (2026), Lyman-alpha forest full-shape cosmological results overview. https://www.desi.lbl.gov/2026/07/30/new-desi-dr2-lyman-alpha-results-shed-light-on-dark-energy/
4. Jasche & Wandelt (2013), Bayesian physical reconstruction of initial conditions from large-scale structure surveys. https://doi.org/10.1093/mnras/stt449
5. Jasche & Lavaux (2019), Physical Bayesian modelling of the non-linear matter distribution. https://doi.org/10.1051/0004-6361/201834464
6. Porqueres et al. (2023), Field-based physical inference from peculiar velocity tracers. https://doi.org/10.1093/mnras/stac3346
7. Doeser et al. (2024), Bayesian inference of initial conditions from non-linear cosmic structures using field-level emulators. https://doi.org/10.1093/mnras/stae2480
8. Cranmer, Brehmer & Louppe (2020), The frontier of simulation-based inference. https://doi.org/10.1073/pnas.1912789117
9. Thiele (2026), Machine Learning Techniques for Astrophysics and Cosmology: Simulation-Based Inference. https://arxiv.org/abs/2605.10719
10. MNRAS (2025), Transfer learning for multifidelity simulation-based inference in cosmology. https://doi.org/10.1093/mnras/staf1436
11. Nature Astronomy (2025), The early Universe with JWST and ALMA. https://www.nature.com/articles/s41550-025-02726-0
12. Harvard Center for Astrophysics (2026), New space archaeology uncovers billions of years of galactic history. https://current.fas.harvard.edu/stories/new-space-archaeology-uncovers-billions-years-of-galactic-history

**Corrections to preserve during implementation:** DOI for Jasche & Lavaux (2019) is 10.1051/0004-6361/201834464; verify bibliographic metadata from the publisher before treating any reference list as final. Research artifact does not implement or validate any of these methods.
