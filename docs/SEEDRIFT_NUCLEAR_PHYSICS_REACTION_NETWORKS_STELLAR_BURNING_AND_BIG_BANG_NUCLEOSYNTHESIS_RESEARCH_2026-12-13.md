# Seed Rift Research — Nuclear Physics, Reaction Networks, Stellar Burning, and Primordial Nucleosynthesis

**Date:** 2026-12-13  
**Status:** Research synthesis and solver requirements; no nuclear network or cosmological nucleosynthesis solver is implemented by this document.

## 1. Why nuclear physics is an upstream dependency

Nuclear reactions connect the fundamental interaction model to the observable chemical composition of the universe. They govern:
- the light-element abundances produced during Big Bang nucleosynthesis (BBN);
- energy generation and neutrino production in stars;
- the creation and destruction of isotopes;
- explosive burning and nucleosynthetic yields;
- radioactive heating and isotope chronometry;
- the chemical inventory supplied to later stellar systems and planets.

A credible universe history therefore needs nuclear reaction data and network solvers, not arbitrary element distributions or procedural abundance tables.

The Particle Data Group's 2025 BBN review describes primordial abundances of deuterium, helium-3, helium-4 and lithium-7 as a deep probe of the early universe. Standard BBN predictions are in overall agreement with inferred primordial abundances, while the lithium discrepancy remains an important unresolved issue. The agreement tests the hot Big Bang framework and constrains deviations; it does not explain the ultimate origin of spacetime or the matter-antimatter asymmetry.

## 2. Nuclear masses, binding energy, and reaction energetics

For a nucleus with proton number (Z), neutron number (N), and mass number (A=Z+N), the nuclear binding energy can be expressed using nuclear masses:

\[
B(Z,N)=\left[Zm_p+Nm_n-m_{\mathrm{nucleus}}(Z,N)\right]c^2.
\]

When neutral atomic masses are used, electron masses and electron binding conventions must be handled consistently. Never mix atomic and nuclear masses without accounting for electrons.

For a reaction with initial and final rest masses, the Q-value is

\[
Q=\left(\sum_{i\in\mathrm{initial}}m_i-
\sum_{f\in\mathrm{final}}m_f\right)c^2.
\]

Positive (Q) means the final rest-mass sum is lower and energy is released; negative (Q) means energy must be supplied. This is a kinematic energy balance, not a reaction-rate prediction. A reaction may be energetically allowed yet extremely slow because of Coulomb barriers, angular momentum, selection rules or small matrix elements.

### Worked scale conversion

Using the CODATA 2022 atomic mass constant energy equivalent,

\[
1\,\mathrm{u}\,c^2=931.49410372(29)\,\mathrm{MeV}.
\]

A mass difference of (0.001\,\mathrm{u}) therefore corresponds to approximately

\[
Q=0.001\times931.49410372\,\mathrm{MeV}
\approx0.931494\,\mathrm{MeV}.
\]

This is a unit-conversion example, not a measured nuclear reaction Q-value. Actual network inputs must use evaluated nuclide masses and their uncertainties from a pinned nuclear-data evaluation.

## 3. Nuclear reaction rates

For two distinct species (i) and (j), with number densities (n_i,n_j), the reaction rate per unit volume is

\[
r_{ij}=\frac{n_i n_j}{1+\delta_{ij}}\langle\sigma v\rangle_{ij}.
\]

The Kronecker factor prevents double-counting identical reactant pairs. The thermally averaged cross section is

\[
\langle\sigma v\rangle=
\left(\frac{8}{\pi\mu}\right)^{1/2}
(k_BT)^{-3/2}
\int_0^\infty \sigma(E)E e^{-E/(k_BT)}\,dE,
\]

for a non-relativistic Maxwell-Boltzmann distribution with reduced mass (mu). This expression is not appropriate without modification for nonthermal distributions, strongly degenerate matter, relativistic regimes or plasma conditions requiring additional corrections.

Charged-particle reactions are suppressed at low energies by Coulomb repulsion. A common astrophysical representation factors the cross section into a slowly varying astrophysical S-factor and a Coulomb penetration term:

\[
\sigma(E)=\frac{S(E)}{E}\exp(-2\pi\eta),
\]

where (eta) is the Sommerfeld parameter. The S-factor is reaction-specific and must come from measured/evaluated data or a justified theoretical model. Resonances, screening, plasma effects and uncertainty correlations can materially affect rates.

## 4. Reaction networks and abundance evolution

Let (Y_i=n_i/n_b) be the abundance of nuclide (i) per baryon, with baryon number density (n_b). A reaction network has the general form

\[
\frac{dY_i}{dt}=\sum_r N_{ir}\,R_r(\mathbf Y,T,\rho),
\]

where (N_{ir}) is the net stoichiometric change of nuclide (i) in reaction (r), and (R_r) is the reaction flow per baryon per time. A network must enforce:
- baryon-number conservation for nuclear reactions;
- charge/lepton accounting including weak reactions and emitted leptons;
- energy release and neutrino energy losses;
- positivity of abundances;
- explicit treatment of unstable nuclei and decay branches;
- traceable rate-library versions and validity ranges.

The system is often stiff because reaction timescales span many orders of magnitude. Explicit fixed-step integration is not a general solution. Implicit BDF, Rosenbrock or other stiff integrators may be appropriate, but method choice must be benchmarked for positivity, conservation, accuracy and computational cost.

A network should expose fluxes, not just final abundances. Flux diagnostics identify which reactions control a result and reveal whether a truncated network omits important pathways.

## 5. Big Bang nucleosynthesis

### 5.1 Physical setting

Standard BBN takes place during the early radiation-dominated universe. The PDG 2025 review identifies a characteristic temperature scale around (T\sim1\,\mathrm{MeV}) and age around one second for the onset of the relevant light-element synthesis epoch. The nuclear reactions continue as the universe expands and cools.

A BBN calculation couples:
- the expansion rate (H(T));
- the thermal histories of photons, electrons, positrons, neutrinos and baryons;
- weak neutron-proton interconversion rates;
- neutron decay;
- the deuterium bottleneck and nuclear reaction network;
- nuclear reaction-rate uncertainties;
- observational inference of primordial abundances.

For a homogeneous FLRW background, the Friedmann equation in the conventional form is

\[
H^2=\left(\frac{\dot a}{a}\right)^2
=\frac{8\pi G}{3}\rho+\frac{\Lambda c^2}{3}
-\frac{kc^2}{a^2},
\]

where (ho) is mass-equivalent density in this convention. Equivalent conventions use energy density and place factors of (c) differently; the implementation must declare its convention and dimensional units.

The scale factor relates redshift by (1+z=a_0/a). Thermal evolution and expansion must be solved consistently; temperature is not simply a manually scripted timeline.

### 5.2 Neutron-proton ratio and weak freeze-out

At sufficiently high temperatures, weak reactions interconvert neutrons and protons. In approximate thermal equilibrium,

\[
\frac{n}{p}\approx\exp\left(-\frac{\Delta m c^2}{k_BT}\right),
\]

with neutron-proton mass difference (Delta m=m_n-m_p). As the expansion rate overtakes weak-interaction rates, the ratio departs from equilibrium. Subsequent neutron decay reduces the surviving neutron inventory before and during nucleosynthesis.

This exponential equilibrium relation is only an approximation. Precision BBN requires temperature-dependent weak rates, finite-temperature and radiative corrections, neutrino transport/decoupling assumptions, and a consistent expansion history.

### 5.3 Deuterium bottleneck

Although deuterium is energetically bound, the high photon-to-baryon ratio means energetic photons can photodissociate deuterium for some time after the temperature falls below the deuterium binding energy scale. Efficient synthesis of heavier light nuclei is delayed until the high-energy photon tail is sufficiently depleted. Once deuterium survives, reactions can build helium-3, helium-4 and trace lithium/beryllium isotopes.

A simplistic threshold-only switch is not an adequate BBN model. The bottleneck emerges from the competing rates, thermal photon distribution and expansion.

### 5.4 Observational constraints and known tension

The 2025 PDG review reports overall agreement between standard BBN predictions and inferred primordial abundances for deuterium, helium-3, helium-4 and lithium-7, while the lithium problem remains. A robust implementation must preserve this distinction: concordance for several nuclides does not mean every abundance is resolved.

The baryon-to-photon ratio and effective relativistic energy density affect predicted yields. They should be constrained jointly with CMB evidence and nuclear-rate uncertainties, rather than tuned independently to force agreement.

## 6. Stellar nucleosynthesis

Stellar burning is a different environment from BBN. It occurs in gravitationally confined stellar interiors over evolutionary timescales, with local density, temperature, composition, transport and energy generation coupled to stellar structure.

Important burning regimes include:
- hydrogen burning through the proton-proton chains and, at appropriate temperatures and compositions, the CNO cycles;
- helium burning, including the triple-alpha process and subsequent alpha captures;
- advanced burning stages in sufficiently massive stars, including carbon, neon, oxygen and silicon burning;
- neutron-capture processes, including slow and rapid capture regimes, in appropriate stellar/explosive environments;
- explosive nucleosynthesis in supernovae and other high-energy transients.

Do not encode one fixed sequence for every star. Which burning stages occur, their duration, and their yields depend on mass, composition, rotation, mass loss, binary interaction, magnetic fields, convection, mixing and uncertain reaction rates.

The nuclear network must couple to the stellar energy equation. A simplified local energy balance includes nuclear heating, neutrino losses, and energy transport:

\[
\frac{\partial L}{\partial m}
=\epsilon_{\mathrm{nuc}}-\epsilon_\nu
-T\frac{ds}{dt},
\]

with the precise form depending on the chosen stellar-structure variables and energy-generation convention. The equation is not a complete stellar evolution model; hydrostatic structure, transport, composition mixing and boundary conditions are also required.

## 7. Radioactive decay and isotope evolution

For a single isolated nuclide with decay constant (lambda),

\[
N(t)=N_0e^{-\lambda t},
\qquad
t_{1/2}=\frac{\ln2}{\lambda}.
\]

For coupled decay chains, solve a system of linear or coupled abundance equations. Branching fractions, daughter production, energy spectra and neutrino losses must be included where relevant.

Radioactive isotopes contribute to:
- stellar and interstellar chemical evolution;
- radiogenic heating of planetesimals and planetary interiors;
- isotope chronometry;
- radiolysis and radiation-driven chemistry;
- observational signatures in stellar remnants and explosive transients.

A decay half-life alone does not specify the deposited heat. Energy partition among photons, charged particles, recoil and neutrinos, plus material absorption and escape, determines local heating.

## 8. Nuclear data and parameter provenance

A nuclear reaction-data record must contain:
- stable reaction identifier and reactant/product nuclide identities;
- evaluated mass, half-life, branching ratio or rate source;
- evaluation/library release and retrieval date;
- energy and temperature validity range;
- units and convention for the rate;
- uncertainty representation and cross-reaction covariance where available;
- experimental versus evaluated versus theoretical status;
- interpolation/extrapolation policy;
- checksum or immutable source identity.

NIST CODATA 2022 is appropriate for fundamental constants and unit conversions, not a substitute for a nuclear reaction evaluation. Nuclear masses and reaction rates require dedicated evaluated nuclear-data sources. A future registry should compare and pin the relevant release rather than scrape values into unversioned constants.

## 9. Numerical acceptance requirements

A nuclear network must not be accepted solely because it produces plausible abundance curves.

### Code verification
- reaction stoichiometry and nuclide indexing tests;
- baryon and charge accounting for every reaction;
- analytic one-step decay and two-member decay-chain solutions;
- exact Q-value and unit-conversion tests;
- detailed-balance tests where forward/reverse rates are both represented;
- independent reaction-rate evaluation comparisons.

### Solution verification
- timestep and tolerance refinement;
- stiff-solver convergence and failure diagnostics;
- positivity under supported conditions;
- conservation residuals across the full network;
- network truncation and isotope-set sensitivity;
- energy-generation and neutrino-loss budget closure.

### Physical validation
- BBN abundance comparison against an independently documented reference calculation and observational likelihood;
- stellar benchmark tracks and selected nucleosynthetic yields;
- radioactive decay standards;
- held-out reaction measurements where possible.

### Uncertainty quantification
- correlated rate uncertainties;
- mass and half-life uncertainty;
- screening and plasma-model uncertainty;
- initial composition and thermodynamic trajectory uncertainty;
- numerical and network truncation error;
- model-form differences between stellar mixing and explosion prescriptions.

A network must report which uncertainty dominates each output. It must not collapse all uncertainties into one unqualified error bar.

## 10. Recommended dependency sequence

1. Complete a versioned nuclide identity and mass-data schema.
2. Implement reaction stoichiometry and exact conservation accounting.
3. Implement analytic radioactive decay and decay-chain benchmarks.
4. Add thermally averaged reaction-rate evaluation with pinned data and uncertainty.
5. Build a small stiff network with manufactured and published benchmark cases.
6. Implement BBN only after the cosmological background and weak-rate inputs are validated.
7. Couple stellar networks to a validated stellar structure and transport solver.
8. Feed isotope yields into galactic chemical evolution and later stellar-system initial compositions.

This order avoids writing a BBN code whose expansion history or rate data are unverified, and avoids treating stellar yields as independent of stellar structure.

## 11. References

1. B. D. Fields, P. Molaro and S. Sarkar, Particle Data Group, *Big-Bang Nucleosynthesis*, Review of Particle Physics 2025, revised August 2025: https://pdg.lbl.gov/2025/reviews/rpp2025-rev-bbang-nucleosynthesis.pdf
2. NIST, *CODATA Recommended Values of the Fundamental Physical Constants: 2022*: https://physics.nist.gov/cuu/Constants/index.html
3. NIST, CODATA 2022 full adjustment paper and tables: https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=958143
4. JINA Reaclib nuclear reaction-rate database: https://reaclib.jinaweb.org/
5. NuDat 3 / National Nuclear Data Center: https://www.nndc.bnl.gov/nudat3/
6. K. A. Olive et al. (Particle Data Group), *Review of Particle Physics*: https://pdg.lbl.gov/

## Scope statement

This document consolidates established nuclear-physics equations and the current BBN/steller-nucleosynthesis dependency chain. It does not implement a nuclear reaction network, prove a unique cosmic initial condition, solve the lithium problem, or provide a complete stellar evolution model. The next engineering increment should be a small reaction-network verification kernel with analytic decay tests and explicit conservation accounting.
