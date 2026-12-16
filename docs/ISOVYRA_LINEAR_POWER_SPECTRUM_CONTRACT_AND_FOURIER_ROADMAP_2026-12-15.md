# ISOVYRA Linear Power-Spectrum Contract and Fourier Roadmap

**Date:** 2026-12-15  
**Status:** Contract implemented; transfer-function and FFT backends remain future work  
**Code:** `engine/crates/seedrift-core/src/cosmological_spectrum.rs`

## Implemented contract

`LinearPowerSpectrumSpec` records a source revision, pivot wavenumber, dimensionless amplitude, scalar spectral index, and a closed wavenumber domain. It provides:

- finite and positive parameter validation;
- pivot inclusion and minimum/maximum wavenumber ordering;
- fail-closed domain checks;
- a bounded power-law reference evaluator,
  \[
  \Delta^2(k)=A_s\left(k/k_\star\right)^{n_s-1},
  \]
  only inside the declared domain;
- canonical little-endian serialization for provenance and run identity.

This is an input contract and controlled reference evaluator. It is not a CLASS/CAMB replacement, does not compute a transfer function, and does not claim that the power-law extrapolation is a complete matter spectrum.

## Relationship to initial conditions

The current Zel'dovich generator accepts explicit Fourier-mode amplitudes and remains intentionally independent of this spectrum contract. The next integration step should define how a selected primordial spectrum, cosmological transfer function, species content, normalization convention, and random-field realization become a density-mode set. That conversion must pin units and normalization before it is allowed to feed particle displacements.

The required Fourier validation ladder is:

1. periodic-grid mode enumeration and Nyquist/domain rejection;
2. deterministic complex-mode generation with explicit Hermitian symmetry;
3. zero-mean density realization and mass-conservation check;
4. measured discrete power spectrum against the declared spectrum with finite-volume and window-function corrections;
5. displacement-field Poisson solve and gradient/periodicity checks;
6. resolution and box-size convergence;
7. comparison against an external trusted initial-condition implementation.

## Scientific limits

The contract deliberately leaves the following unresolved:

- baryon, CDM, radiation, neutrino, and total-matter transfer functions;
- gauge choice and the mapping between primordial curvature and late-time matter perturbations;
- radiation-era and massive-neutrino evolution;
- observational posterior covariance and model discrepancy;
- finite-box, aliasing, deconvolution, and window-function corrections;
- 2LPT and higher-order Lagrangian displacement fields;
- nested refinement and multi-scale consistency.

No generated realization should be described as Planck-matched merely because it uses a Planck-inspired pivot amplitude or spectral index. The source revision and transfer-function source must remain explicit in the run manifest.

## References

- Planck Collaboration (2020), “Planck 2018 results. VI. Cosmological parameters,” *Astronomy & Astrophysics*, 641, A6: [arXiv:1807.06209](https://arxiv.org/abs/1807.06209).
- Lesgourgues (2011), “The Cosmic Linear Anisotropy Solving System (CLASS) I,” [arXiv:1104.2932](https://arxiv.org/abs/1104.2932).
- Ma & Bertschinger (1995), “Cosmological perturbation theory in the synchronous and conformal Newtonian gauges,” *Astrophysical Journal*, 455, 7: [NASA ADS record](https://ui.adsabs.harvard.edu/abs/1995ApJ...455....7M).
- Hahn & Abel (2011), “Multi-scale initial conditions for cosmological simulations,” *Monthly Notices of the Royal Astronomical Society*, 415, 2101: [arXiv:1103.6031](https://arxiv.org/abs/1103.6031).
- Crocce, Pueblas & Scoccimarro (2006), “Transients from initial conditions in cosmological simulations,” *Monthly Notices of the Royal Astronomical Society*, 373, 369: [Oxford Academic](https://academic.oup.com/mnras/article/373/1/369/1381581).

The references justify the separation between a primordial/spectral input contract, transfer-function evolution, Lagrangian displacement construction, and validation. They do not constitute validation of this Rust implementation.

## Deterministic 3D reference realization update

`LinearPowerSpectrumSpec::realize_reference_modes` now enumerates a three-dimensional periodic Fourier lattice with integer modes `[kx, ky, kz]`. It converts each mode to

\[
k = \frac{2\pi}{L}\sqrt{k_x^2+k_y^2+k_z^2},
\]

filters modes against the declared spectrum domain, draws deterministic Gaussian real and imaginary parts from the engine-owned SplitMix64 stream, and inserts the conjugate partner required for a real density field. Self-conjugate Nyquist modes receive a real coefficient only. The result is passed through `PeriodicFourierField`, so duplicate modes, invalid Nyquist representatives, non-finite values, non-zero mean, and Hermitian inconsistencies remain fail-closed.

This is a reproducible reference realization and a dimensionality/contract test. Its coefficient variance uses the dimensionless power-law value as a deliberately simple normalization convention; it is not yet the finite-volume Fourier normalization used by a precision cosmology code. The implementation still lacks a transfer function, FFT/inverse FFT, measured discrete-power estimator, aliasing/window corrections, multi-fluid perturbation evolution, and external validation. The next gate is to measure the realized discrete spectrum and quantify convergence as box size and grid resolution change.

The realization stream is now keyed by the canonical integer mode and seed rather than by traversal order. Consequently, modes represented in both a lower-resolution and higher-resolution grid receive identical reference draws, allowing overlapping-shell comparisons to isolate resolution changes. This is a deterministic experiment-design property, not a claim that the fields are physically converged.

## Typed transfer-function input boundary

`TransferFunctionInputContract` now records the provenance source revision, selected species (`total matter`, `cold dark matter`, `baryons`, or `cold dark matter plus baryons`), normalization convention, output scale factor, and finite wavenumber domain. Its canonical bytes can bind these choices into a reproducible run identity, and its domain predicate fails closed outside the declared interval.

This contract deliberately carries assumptions without evaluating a transfer function. It is not a CLASS or CAMB backend, does not choose a gauge, does not derive species transfer functions, and does not convert primordial curvature into matter density. A future backend must provide sampled or evaluable transfer data with units, interpolation/error policy, cosmological parameter provenance, and independent validation before it can feed the displacement pipeline.

`SampledTransferFunction` now provides that data boundary in its smallest deterministic form: at least two finite, strictly increasing samples inside the contract domain, with linear interpolation in `ln(k)` and explicit rejection of out-of-domain queries. It does not extrapolate, smooth, estimate interpolation uncertainty, or alter the sample normalization. The table is therefore suitable for controlled engine tests and adapter integration, not yet for precision cosmology.

`reference_density_amplitude_at` is the first explicit adapter from the primordial reference spectrum and sampled transfer value to a density-mode amplitude. For a table declared relative to primordial curvature it returns

\[
\delta_{\rm ref}(k)=T(k)\sqrt{\Delta^2_{\mathcal R}(k)},
\]

while a table declared relative to a reference matter contrast returns its sampled amplitude unchanged. Both branches are intentionally named reference conventions. This is not a gauge transformation, growth-factor calculation, matter-power normalization, or validated physical initial-condition pipeline.

`LinearPowerSpectrumSpec::realize_reference_modes_with_transfer` now consumes the bounded sampled table. It uses the adapter's reference amplitude at each 3D lattice wavenumber, derives the corresponding coefficient variance, keys Gaussian draws by the canonical mode and seed, retains explicit Nyquist/self-conjugate handling, and rebuilds Hermitian partners before passing the set through `PeriodicFourierField`. Modes outside the shared table domain are skipped; malformed transfer samples fail closed.

This is the first deterministic generator path that connects a transfer-table input to Fourier density coefficients, but it remains a reference realization. It does not add finite-volume normalization, species evolution, gauge conversion, FFT synthesis, 2LPT, or external power-spectrum validation.
