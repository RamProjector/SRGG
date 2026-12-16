# ISOVYRA Periodic Fourier-Mode Validation and Diagnostics

**Date:** 2026-12-15  
**Status:** Validation contract and coefficient-power diagnostic implemented; physical spectrum estimator remains future work
**Code:** `engine/crates/seedrift-core/src/cosmological_fourier.rs`

## Implemented contract

`PeriodicFourierField` validates a real-valued periodic density-contrast mode set. It records a cubic grid size, physical box size, and canonical sorted Fourier coefficients. The contract enforces:

- finite coefficients and positive grid geometry;
- signed integer modes inside the discrete Nyquist domain;
- canonical treatment of the negative Nyquist representative;
- no duplicate modes;
- an exactly zero \(k=0\) density contrast;
- a Hermitian partner for every non-self-conjugate mode;
- exact complex conjugacy of paired coefficients;
- zero imaginary component for self-conjugate modes;
- canonical little-endian serialization for deterministic replay.

The zero mode is required to vanish because the density contrast is defined relative to the mean. The Hermitian condition is required because the inverse transform of a real field has conjugate-symmetric Fourier coefficients.

## Explicit non-scope

This module validates a mode set and exposes shell-averaged coefficient-power and reference displacement diagnostics. It does not perform an FFT, inverse FFT, physical power-spectrum normalization, deconvolution, window correction, transfer-function calculation, or a complete particle displacement pipeline. It also does not claim that a valid Hermitian mode set is observationally calibrated. Those are separate numerical and scientific gates.

## Discrete coefficient-power diagnostic

`PeriodicFourierField::estimate_isotropic_power` groups non-zero modes by the integer shell \(k_x^2+k_y^2+k_z^2\), computes \(|\delta_k|^2=\operatorname{Re}(\delta_k)^2+\operatorname{Im}(\delta_k)^2\), and reports the shell's mean coefficient power, physical shell wavenumber, and contributing mode count. Shells are sorted deterministically by integer radius. `estimate_isotropic_power_with_nyquist(false)` provides an explicit policy for excluding modes that touch an even grid's Nyquist surface. `DiscretePowerBin::reference_box_scaled_power` additionally applies the explicit reference convention \(V\langle|\delta_k|^2\rangle\) for controlled box-size comparisons.

`compare_overlapping_shells` compares two reports by their integer shell index and returns matched-shell count, mean relative difference, and maximum relative difference. This is a convergence instrument for controlled resolution experiments; it is not an acceptance threshold and does not remove grid-assignment or aliasing systematics.

Nyquist exclusion is a comparison policy, not a physical correction. It prevents a self-conjugate mode on an even coarse grid from being compared directly with an ordinary conjugate pair on a finer grid. Nyquist modes must still be handled explicitly in any production field solve.

## Reference displacement solve

`PeriodicFourierField::solve_reference_displacement` applies the first-order periodic relation

\[
\boldsymbol{\Psi}(\mathbf{k}) = \frac{i\mathbf{k}}{|\mathbf{k}|^2}\,\delta(\mathbf{k}),
\]

to each non-zero integer mode and returns typed three-component complex displacement modes. The zero mode is excluded because the mean displacement is a coordinate-origin choice. Hermitian density pairs produce Hermitian displacement pairs, and each displacement is longitudinal to its wave vector.

This is a mode-by-mode reference solve, not an inverse FFT or a complete Zel'dovich initializer. The mode uses dimensionless integer wave vectors; scale-factor growth, physical box units, transfer functions, particle interpolation, 2LPT, and external displacement validation remain outside the implementation.

`apply_reference_displacement_to_lattice` is the next deliberately narrow bridge. It evaluates the returned complex modes directly on a cubic periodic lattice, applies an explicit dimensionless amplitude, converts lattice coordinates into a declared physical box, and wraps every coordinate with periodic remainder arithmetic. It reports a deterministic `N^3` position array and rejects invalid geometry or non-finite output. The direct mode sum is an inspectable reference calculation with cubic cost in the number of lattice cells and modes; it is not an FFT-based production initializer. The amplitude has no implicit scale-factor, growth-factor, transfer-function, or physical normalization meaning.

`diagnose_periodic_lattice_mass` provides the corresponding particle boundary. Given the displaced positions, box size, particle mass, and expected total mass, it validates that every coordinate lies in the half-open periodic interval \\(0,L\\), reports the particle count and total mass, and returns the signed mass residual. This establishes a conservation diagnostic without silently inferring a particle mass from cosmological parameters. It is a count-and-ledger check, not a density-field reconstruction, collision check, or proof that the displacement map is free of shell crossing.

`reconstruct_reference_density_lattice` now evaluates the validated complex coefficients directly on the periodic `N^3` lattice using the real inverse series and an explicit `N^3` normalization. It returns a deterministic dimensionless density-contrast field, rejects non-finite values, and is tested for zero mean. This is the first field-state reconstruction after Fourier realization, but it is a direct reference sum rather than an FFT, a particle-mesh assignment/deassignment scheme, or a calibrated physical density solver.

`diagnose_reference_density_particle_load` bins supplied periodic particle positions into the same cubic cells and reports particle count, occupied-cell count, minimum/maximum occupancy, mean occupancy, and density-field summary statistics. It is intentionally diagnostic: it does not assert that a displaced particle load reproduces the reconstructed density, because that requires a declared assignment kernel, displacement amplitude, and normalization. It also does not detect shell crossing beyond the reported occupancy pattern.

This diagnostic is intentionally lower-level than a cosmological \(P(k)\) estimator. The box-scaled helper is a declared comparison convention, not a universal physical normalization: it does not infer FFT normalization, correct particle-mesh assignment windows, account for aliasing, or compare against a transfer-function prediction. Its purpose is to make deterministic mode generation measurable before those physical conventions are added.

## Next Fourier work

The next implementation should add physical finite-volume normalization around this diagnostic, then enforce finite-box corrections, an explicit aliasing policy, grid-resolution convergence, and comparison with a trusted external implementation. Acceptance should include zero mean, total-mass conservation, mode-by-mode reality checks, periodic particle-count/mass diagnostics, and Nyquist rejection.

## References

- Peebles (1980), *The Large-Scale Structure of the Universe*, Princeton University Press — Fourier-space density statistics and gravitational instability foundations.
- Hockney & Eastwood (1988), *Computer Simulation Using Particles*, CRC Press — particle-mesh methods, mesh assignment, discrete Fourier methods, and aliasing considerations.
- Hahn & Abel (2011), “Multi-scale initial conditions for cosmological simulations,” *Monthly Notices of the Royal Astronomical Society*, 415, 2101: [arXiv:1103.6031](https://arxiv.org/abs/1103.6031).
- Lesgourgues (2011), “The Cosmic Linear Anisotropy Solving System (CLASS) I,” [arXiv:1104.2932](https://arxiv.org/abs/1104.2932).
- Crocce, Pueblas & Scoccimarro (2006), “Transients from initial conditions in cosmological simulations,” *Monthly Notices of the Royal Astronomical Society*, 373, 369: [Oxford Academic](https://academic.oup.com/mnras/article/373/1/369/1381581).

These references motivate the numerical and cosmological separation of mode validation, spectrum normalization, transfer evolution, particle assignment, and perturbative displacement. They do not validate this standalone Rust contract as a complete cosmological pipeline.
