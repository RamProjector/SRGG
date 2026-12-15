# ISOVYRA Zel'dovich Initial Conditions — Implementation and References

**Date:** 2026-12-15  
**Status:** Implemented deterministic reference generator; not a precision cosmology initial-condition pipeline  
**Code:** `engine/crates/seedrift-core/src/cosmological_initial_conditions.rs`

## Scope

This increment adds a manifest-bound first-order Lagrangian perturbation generator for the Rust engine. It creates a periodic particle lattice, applies explicitly supplied dimensionless Fourier-mode amplitudes, derives comoving displacements, and assigns peculiar velocities using the manifest-derived starting scale factor and Hubble rate.

The generator is intentionally narrow. It accepts a caller-specified mode list rather than silently inventing a transfer function or observational posterior. The mode phases are generated from the versioned SplitMix64 engine RNG using the `DensityModes` stream domain. Optional particle-load jitter uses the separate `ParticleLoad` stream domain. A zero jitter fraction produces an exact lattice.

The implemented first-order relation is the Zel'dovich form

\[
\mathbf{x}(t) = \mathbf{q} + D(t)\,\mathbf{s}(\mathbf{q}),
\qquad
\mathbf{v}_{\rm pec}(t) = a(t)H(t)f(t)D(t)\,\mathbf{s}(\mathbf{q}),
\]

where the implementation uses the supplied mode amplitudes, a global displacement scale, and a caller-supplied growth-rate approximation. For each mode, the reference displacement is parallel to its wave-vector direction and has a sinusoidal phase dependence. Positions are wrapped into the periodic box and every particle receives the configured mass.

## Contracts and validation

The generator requires a manifest whose initial-condition method is `ZelDovich`. It rejects empty mode lists, the zero wave-number, non-finite amplitudes, invalid masses, invalid displacement scales, negative growth rates, jitter fractions outside \([0, 0.5]\), invalid resolutions, and invalid cosmological Hubble evaluation.

The test suite verifies:

- exact replay for identical manifest, seed, modes, and options;
- deterministic seed sensitivity when density phases and particle-load jitter change;
- periodic position bounds and finite phase-space values;
- total particle mass conservation for the generated load;
- rejection of a 2LPT manifest by the first-order generator;
- rejection of a zero Fourier mode.

The generator is compatible with the canonical cosmological snapshot format. Generated particles can be checkpointed and restored through `CosmologicalParticleSnapshot`.

## Scientific boundary

This is a verification-oriented reference implementation, not evidence that a generated realization is observationally correct. It does not yet implement:

- a measured or evaluated matter power spectrum;
- a Boltzmann transfer-function calculation;
- Gaussian random-field normalization and covariance checks;
- baryon, radiation, neutrino, or multi-fluid initial conditions;
- second-order Lagrangian perturbation theory (2LPT);
- nested/zoom initial conditions;
- displacement-field Poisson solves from a sampled density grid;
- an adaptive background integrator;
- power-spectrum, cross-spectrum, or halo-statistics validation against an external code.

The manifest may declare `SecondOrderLagrangian`, but this slice correctly refuses to generate it. That enum value is a contract for a future implementation, not a claim that 2LPT exists today. The current cosmological particle-mesh integrator also retains its documented CPU Jacobi reference-solver and explicit-Euler background-update limitations.

## References

1. Zel'dovich, Ya. B. (1970), “Gravitational instability: An approximate theory for large density perturbations,” *Astronomy & Astrophysics*, 5, 84. Bibliographic record: [NASA ADS](https://ui.adsabs.harvard.edu/abs/1970A%26A.....5...84Z).
2. Shandarin, S. F., & Sunyaev, R. A. (2009), “The conjecture of the cosmic web,” *Astronomy & Astrophysics*, 500, 19–20. The commentary identifies the Lagrangian first-order relation and its proper approximation scope: [A&A full text](https://www.aanda.org/articles/aa/full_html/2009/22/aa12144-09/aa12144-09.html).
3. Crocce, M., Pueblas, S., & Scoccimarro, R. (2006), “Transients from initial conditions in cosmological simulations,” *Monthly Notices of the Royal Astronomical Society*, 373(1), 369–381. The paper shows that ZA initial conditions excite transients and that 2LPT reduces them: [Oxford Academic](https://academic.oup.com/mnras/article/373/1/369/1381581).
4. Hahn, O., & Abel, T. (2011), “Multi-scale initial conditions for cosmological simulations,” *Monthly Notices of the Royal Astronomical Society*, 415(3), 2101–2121. MUSIC combines transfer-function convolution, mass conservation, and Lagrangian perturbation methods for multi-scale initial conditions: [arXiv:1103.6031](https://arxiv.org/abs/1103.6031).
5. Planck Collaboration (2020), “Planck 2018 results. VI. Cosmological parameters,” *Astronomy & Astrophysics*, 641, A6. The project website maintains the observational baseline reference: [arXiv:1807.06209](https://arxiv.org/abs/1807.06209).

These sources support the method selection and limitations; they do not validate this implementation. Validation remains an engine responsibility and must include analytic checks, resolution/convergence studies, and comparison against trusted cosmological initial-condition tools before a precision claim is made.

## Repository and website integration

The Rust module is exported from `seedrift-core`. This document is indexed by `site/research/build_index.py` and linked from the public ISOVYRA research surface. The website copy labels the generator as a deterministic reference implementation and keeps the 2LPT, transfer-function, and external-spectrum work visibly unfinished.
