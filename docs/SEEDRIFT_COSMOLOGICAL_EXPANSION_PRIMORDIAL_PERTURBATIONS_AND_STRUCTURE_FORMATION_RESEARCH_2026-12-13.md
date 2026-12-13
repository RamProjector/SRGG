# Seed Rift Research — Cosmological Expansion, Primordial Perturbations, and Structure Formation

**Date:** 2026-12-13  
**Status:** Research synthesis and model/solver requirements. This document does not implement a cosmological Boltzmann solver, N-body code, hydrodynamics, or a unique reconstruction of cosmic history.

## 1. Scope and dependency role

This study consolidates the upstream chain from the homogeneous expanding background to the first nonlinear structures that host galaxies and star formation. It is a Gate 2 dependency: stellar and planetary histories cannot be initialized from arbitrary galaxy or star catalogs if the project intends to model cosmic emergence.

The chain is coupled:

1. The homogeneous expansion determines the time-redshift relation and background energy densities.
2. Primordial perturbations provide initial statistical conditions, not a fully specified list of future objects.
3. Relativistic perturbation evolution tracks radiation, baryons, neutrinos, and dark matter before and around recombination.
4. After recombination, gravitational growth amplifies matter perturbations; collisionless dark matter and baryonic gas do not evolve identically.
5. Gas accretion, shocks, cooling, heating, reionization, feedback, and angular momentum determine whether and where gas becomes star-forming.
6. Galaxy assembly and chemical enrichment feed the initial conditions for molecular clouds and stellar systems.

A single-resolution solver is not sufficient for every stage. Linear perturbation theory, relativistic Boltzmann hierarchies, collisionless N-body dynamics, gas hydrodynamics, radiation transport, and sub-grid closure models solve different regimes and must exchange conservative, versioned state.

## 2. Homogeneous expansion

For a spatially homogeneous and isotropic FLRW spacetime,

\[
ds^2=-c^2dt^2+a^2(t)\left[\frac{dr^2}{1-kr^2}+r^2d\Omega^2\right],
\]

where the scale factor \(a(t)\) is dimensionless under the usual normalization, \(k\) encodes spatial curvature under the chosen coordinate convention, and \(H=\dot a/a\).

With energy density \(\epsilon_i\) and pressure \(p_i\) in SI units, the Friedmann equation is

\[
H^2=\frac{8\pi G}{3c^2}\sum_i\epsilon_i
+\frac{\Lambda c^2}{3}-\frac{kc^2}{a^2}.
\]

The continuity equation for a separately conserved component is

\[
\dot\epsilon_i+3H(\epsilon_i+p_i)=0.
\]

For a component with constant equation-of-state parameter \(w_i=p_i/\epsilon_i\), this gives \(\epsilon_i\propto a^{-3(1+w_i)}\). Radiation scales as \(a^{-4}\), non-relativistic matter as \(a^{-3}\), and a cosmological constant has constant density. Interacting components require source terms whose sum respects total stress-energy conservation.

Redshift is related to scale factor by

\[
1+z=\frac{a_0}{a}.
\]

The background model must record its parameterization, curvature convention, neutrino treatment, radiation content, dark-energy model, and unit convention. A flat six-parameter \(\Lambda\)CDM model is a well-tested reference model, not a metaphysical statement about why the universe exists.

## 3. Observational parameter constraints and model dependence

Planck 2018 full-mission CMB temperature, polarization and lensing analyses found good consistency with spatially flat base-\(\Lambda\)CDM. Under that model, representative reported constraints include \(\Omega_c h^2\simeq0.120\), \(\Omega_b h^2\simeq0.0224\), \(n_s\simeq0.965\), \(H_0\simeq67.4\,\mathrm{km\,s^{-1}\,Mpc^{-1}}\), and \(\Omega_m\simeq0.315\). These are inference results conditional on the model and data combination; they are not direct measurements of every parameter independent of assumptions.

DESI Year 1 BAO results were consistent with flat \(\Lambda\)CDM for the BAO-only baseline fit, while combinations with CMB and supernova data showed dataset- and parameterization-dependent preferences for evolving dark energy. DESI DR2 BAO results (published 2025) provide a larger three-year sample and report consistency with DESI DR1 and SDSS over the overlapping distance-redshift range. The project must pin the exact likelihood release and analysis combination rather than copying a headline parameter value from one release.

Implications for Seed Rift:
- Store posterior samples or likelihood provenance, not only a single “best” cosmology.
- Keep data release, covariance, nuisance model, priors, parameterization, and combination explicit.
- Do not silently mix Planck-only, Planck+BAO, DESI DR1, DESI DR2, or supernova combinations.
- Treat tensions and extensions as model-comparison questions, not license to choose whichever parameter set makes a desired simulation.
- Preserve correlations among inferred parameters; independent scalar ranges lose important information.

## 4. Primordial perturbations and statistical initial conditions

A homogeneous background does not form galaxies. Structure grows from perturbations in density, velocity, metric, and species phase-space distributions. For a species with density \(\rho_i\), define a density contrast

\[
\delta_i(\mathbf{x},t)=\frac{\rho_i(\mathbf{x},t)-\bar\rho_i(t)}{\bar\rho_i(t)}.
\]

In linear theory, Fourier modes evolve independently only while perturbations remain small and the chosen perturbation variables/gauge are treated consistently. The primordial curvature perturbation spectrum is commonly parameterized as

\[
\mathcal P_{\mathcal R}(k)=A_s\left(\frac{k}{k_*}\right)^{n_s-1},
\]

for a power-law scalar spectrum around pivot scale \(k_*\). More general models can include running, features, isocurvature modes, tensors, non-Gaussianity, or scale-dependent transfer functions. These are model extensions and must be justified by evidence.

The primordial spectrum is statistical. It does not determine the exact phase realization of every future galaxy. A reproducible simulation must separately record the random realization seed, Fourier convention, box geometry, transfer functions, resolution, and random-number algorithm. Two valid realizations can share the same statistical model and still form different individual structures.

## 5. Linear growth and transfer functions

For sub-horizon, pressureless matter perturbations in the Newtonian regime, neglecting radiation, massive-neutrino scale dependence, and dark-energy clustering, the linear growth equation can be written

\[
\ddot\delta_m+2H\dot\delta_m-4\pi G\bar\rho_m\delta_m=0.
\]

This approximation is not valid at all epochs or scales. Before recombination, baryons are coupled to photons and experience pressure and acoustic oscillations; relativistic species require relativistic perturbation evolution. Massive neutrinos free-stream and suppress clustering below a characteristic scale, making growth scale-dependent. At late times, dark energy changes the expansion friction and gravitational growth history.

A transfer function connects primordial perturbations to later matter perturbations. The matter power spectrum is schematically

\[
P_m(k,z)=P_{\rm prim}(k)\,T_m^2(k)\,D^2(k,z),
\]

where conventions for dimensionful versus dimensionless spectra must be declared. In realistic calculations, species, gauge, normalization, and scale dependence matter; this schematic expression is not a substitute for a Boltzmann-code output.

CLASS and CAMB are established reference implementations for linear cosmological perturbations and CMB-related observables. They should initially be used as independent reference oracles for Seed Rift rather than reimplemented from memory. Any later native Rust solver must reproduce selected reference outputs across a pinned parameter grid and report interpolation, approximation, and numerical errors.

## 6. Recombination, CMB, and baryon acoustic structure

Before recombination, photons and baryons are tightly coupled by Thomson scattering. Acoustic oscillations in the photon-baryon fluid imprint characteristic scales in the CMB and in the later matter distribution. Recombination changes the free-electron abundance and photon mean free path; photons then free-stream to form the observed CMB anisotropy field.

The sound horizon is an integrated propagation distance,

\[
r_s(z)=\int_z^\infty\frac{c_s(z')}{H(z')}\,dz',
\]

with the sound speed and expansion history determined by the coupled thermal background. BAO measurements use the relic acoustic scale as a standard ruler, but distances inferred from BAO depend on the sound-horizon calibration and cosmological model.

CMB anisotropies constrain a combination of early-universe physics, geometry, perturbation initial conditions, recombination, reionization, and foreground modeling. CMB lensing additionally probes integrated matter structure along the line of sight. A simulator should compare predicted spectra and lensing observables with the relevant data products, not merely display a visually plausible microwave background texture.

## 7. From linear perturbations to nonlinear dark-matter structure

When density contrasts become order unity, linear perturbation theory fails. Collisionless cold-dark-matter evolution is described by the collisionless Boltzmann (Vlasov) equation coupled to gravity; N-body methods approximate the phase-space distribution with particles. In a Newtonian periodic comoving simulation, a common Poisson form is

\[
\nabla_x^2\Phi=4\pi G a^2\bar\rho_m\delta_m,
\]

where \(\mathbf{x}\) is comoving position and the potential convention must be documented. Particle-mesh, tree, and hybrid methods trade force accuracy, resolution, and cost.

The dark-matter halo population is emergent from the initial density field and gravitational evolution. Halo mass functions and clustering statistics are statistical diagnostics, not a fixed list of galaxies. Halo identification itself is algorithm-dependent (for example, friends-of-friends versus spherical-overdensity definitions); record the finder, linking length or overdensity convention, and resolution threshold.

Dark matter's microscopic identity remains unknown. Cold, warm, self-interacting, fuzzy, or other models can change small-scale structure. The baseline model must be treated as a hypothesis with explicit assumptions rather than an established particle identity.

## 8. Baryonic gas, cooling, and galaxy assembly

Baryons fall into evolving gravitational potentials but are not collisionless dark matter. They shock, compress, cool, become multiphase, exchange angular momentum, and interact with radiation and magnetic fields. A minimum gas model needs:
- mass, momentum, and total-energy conservation;
- an equation of state and composition-dependent cooling/heating;
- shock capturing and physically meaningful entropy production;
- chemical composition and non-equilibrium ionization where needed;
- radiation backgrounds, self-shielding, and radiative transfer at appropriate fidelity;
- angular-momentum transport and multiphase gas treatment;
- explicit feedback source terms with energy, momentum, mass, and metal budgets.

A schematic gas energy equation is

\[
\frac{\partial E}{\partial t}
+\nabla\cdot[(E+p)\mathbf v]
= -\rho\mathbf v\cdot\nabla\Phi
+\Gamma-\Lambda_{\rm cool}+S_E,
\]

where \(\Gamma\) and \(\Lambda_{\rm cool}\) denote heating and cooling rates per volume and \(S_E\) collects declared source terms. This is not a complete cosmological hydrodynamics system: expansion terms, magnetic fields, radiation, species equations, and coordinate conventions must be included in the selected formulation.

Galaxy formation is not resolved at all scales by ordinary cosmological boxes. Star formation, stellar evolution, supernovae, black-hole accretion/feedback, and unresolved multiphase structure often require sub-grid or effective models. Those models must be versioned, calibrated against specified observations, carry validity ranges, and expose their uncertainty. Calibration to one observable does not guarantee predictive accuracy for another.

## 9. Reionization and radiation feedback

The first luminous sources ionize and heat the intergalactic medium. Reionization is spatially inhomogeneous and coupled to source formation, escape fractions, radiative transfer, gas clumping, and feedback. It suppresses gas accretion in some low-mass halos and changes the thermal state of the intergalactic medium.

Do not encode a universal instantaneous reionization switch as the physical history. A reduced model may parameterize an ionization history for CMB likelihood calculations, but a spatial galaxy-formation model needs a distinct radiation and ionization treatment with explicit approximations.

## 10. Observable constraints and validation targets

A cosmological implementation should be validated against multiple independent observables:
- CMB temperature and polarization angular power spectra;
- CMB lensing power and reconstruction observables;
- BAO distance ratios and correlation-function/power-spectrum features;
- redshift-space galaxy clustering and growth-rate observables;
- weak and strong gravitational lensing statistics;
- halo mass functions and halo clustering at matched mass definitions;
- Lyman-alpha forest constraints on matter and thermal history;
- intergalactic-medium temperature and ionization histories;
- galaxy stellar mass functions, luminosity functions, gas fractions, metallicities, and star-formation histories.

Observables are affected by selection functions, foregrounds, calibration, nonlinear modeling, and astrophysical nuisance parameters. Validation must use published likelihoods or carefully documented summary statistics, with covariance and selection effects retained.

## 11. Numerical and software architecture requirements

1. **Background integrator:** solve and test \(a(t)\), \(H(a)\), component densities, and cosmic time/redshift conversions.
2. **Linear reference stage:** generate CLASS/CAMB reference grids for pinned cosmological parameter sets and observables.
3. **Initial-condition generator:** create reproducible Gaussian or explicitly non-Gaussian realizations from a specified primordial spectrum and transfer functions.
4. **Linear-to-nonlinear transition:** establish resolution and starting-redshift criteria; quantify transients from initial-condition order and particle load.
5. **Collisionless gravity:** compare force and time integration against standard N-body benchmarks; test mass and momentum behavior and convergence.
6. **Hydrodynamics:** use shock tubes, Sedov-Taylor blast waves, Jeans tests, hydrostatic equilibria, and cosmological expansion tests before coupling to gravity.
7. **Radiation and chemistry:** validate ionization, cooling, and heating separately before coupling them to gas dynamics.
8. **Sub-grid models:** keep model parameters, calibration datasets, validity ranges, and uncertainty in a versioned registry.
9. **End-to-end evidence:** compare predicted observables with data and maintain a machine-readable VVUQ record.

The solver hierarchy must be scale-aware. A full relativistic Boltzmann hierarchy is not interchangeable with Newtonian N-body gravity; N-body gravity is not a gas solver; a gas solver is not a radiation-transport solver; and sub-grid prescriptions are not first-principles derivations.

## 12. Open questions and limits

- The physical identity and non-gravitational interactions of dark matter remain unknown.
- The origin and detailed mechanism of primordial perturbations are not observationally reconstructed uniquely.
- Inflation is a leading framework for explaining several perturbation properties, but the inflaton sector and detailed mechanism are not established.
- The cosmological constant problem and the physical nature of dark energy remain unresolved.
- Galaxy formation depends on unresolved and uncertain baryonic processes.
- The Hubble and structure-growth tensions depend on datasets, systematics, and model assumptions; no single discrepancy should be hard-coded as a settled new law.
- A classical cosmological simulation does not explain the origin of spacetime from absolute nothingness. Quantum cosmology remains a distinct, unresolved research domain.

## 13. Recommended dependency sequence

1. Pin a baseline cosmological parameter posterior and exact dataset combination.
2. Implement and independently test the homogeneous FLRW background and time-redshift mapping.
3. Build a CLASS/CAMB comparison harness before writing a native perturbation solver.
4. Validate primordial spectrum sampling and reproducible initial-condition generation.
5. Validate linear growth and transfer functions against reference outputs.
6. Add collisionless N-body gravity and standard convergence benchmarks.
7. Add baryonic hydrodynamics and thermal/chemical evolution only after isolated validation.
8. Couple reionization and feedback with explicit energy/mass/momentum accounting.
9. Validate galaxy statistics and their uncertainty before feeding star-forming gas into the stellar lifecycle model.
10. Close the Gate 2 interface to Gate 3 with a time-dependent, composition-bearing gas and stellar-environment boundary condition.

## 14. References

1. Planck Collaboration, *Planck 2018 results. VI. Cosmological parameters*, A&A 641, A6 (2020), arXiv:1807.06209: https://arxiv.org/abs/1807.06209
2. D. Blas, J. Lesgourgues and T. Tram, *The Cosmic Linear Anisotropy Solving System (CLASS). Part II: Approximation schemes*, JCAP 07 (2011) 034, arXiv:1104.2933: https://arxiv.org/abs/1104.2933
3. CLASS project and current release documentation: https://class-code.net/
4. A. Lewis, A. Challinor and A. Lasenby, *Efficient computation of CMB anisotropies in closed FRW models*, ApJ 538 (2000), arXiv:astro-ph/9911177: https://arxiv.org/abs/astro-ph/9911177
5. CAMB source and reference documentation: https://github.com/cmbant/CAMB
6. A. G. Adame et al. (DESI Collaboration), *DESI 2024 VI: cosmological constraints from the measurements of baryon acoustic oscillations*, JCAP 02 (2025) 021: https://doi.org/10.1088/1475-7516/2025/02/021
7. M. Abdul Karim et al. (DESI Collaboration), *DESI DR2 results. II. Measurements of baryon acoustic oscillations and cosmological constraints*, Phys. Rev. D 112, 083515 (2025): https://doi.org/10.1103/tr6y-kpc6
8. D. Huterer, *Growth of cosmic structure*, Astronomy and Astrophysics Review 31, 2 (2023): https://doi.org/10.1007/s00159-023-00147-4

## Scope statement

This document consolidates a dependency chain and implementation requirements for cosmological expansion and structure formation. It does not solve the origin of the universe, identify dark matter, prove inflation, uniquely reconstruct cosmic initial conditions, or implement a validated cosmological simulation. Gate 2 remains open until the background, perturbation, nonlinear gravity, baryonic, and observable-validation stages have executable evidence.
