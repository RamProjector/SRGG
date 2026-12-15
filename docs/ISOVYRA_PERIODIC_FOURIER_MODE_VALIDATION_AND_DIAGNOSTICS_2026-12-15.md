# ISOVYRA Periodic Fourier-Mode Validation and Diagnostics

**Date:** 2026-12-15  
**Status:** Validation contract implemented; FFT and spectrum estimator remain future work  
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

This module validates a mode set; it does not perform an FFT, inverse FFT, deconvolution, window correction, power-spectrum estimation, transfer-function calculation, or particle displacement solve. It also does not claim that a valid Hermitian mode set is observationally calibrated. Those are separate numerical and scientific gates.

## Next Fourier work

The next implementation should add a deterministic complex-mode realization from a declared spectrum, enforce conjugate pairing at generation time, and provide discrete power-spectrum diagnostics. Acceptance should include zero mean, total-mass conservation, mode-by-mode reality checks, Nyquist rejection, finite-box corrections, aliasing policy, grid-resolution convergence, and comparison with a trusted external implementation.

## References

- Peebles (1980), *The Large-Scale Structure of the Universe*, Princeton University Press — Fourier-space density statistics and gravitational instability foundations.
- Hockney & Eastwood (1988), *Computer Simulation Using Particles*, CRC Press — particle-mesh methods, mesh assignment, discrete Fourier methods, and aliasing considerations.
- Hahn & Abel (2011), “Multi-scale initial conditions for cosmological simulations,” *Monthly Notices of the Royal Astronomical Society*, 415, 2101: [arXiv:1103.6031](https://arxiv.org/abs/1103.6031).
- Lesgourgues (2011), “The Cosmic Linear Anisotropy Solving System (CLASS) I,” [arXiv:1104.2932](https://arxiv.org/abs/1104.2932).
- Crocce, Pueblas & Scoccimarro (2006), “Transients from initial conditions in cosmological simulations,” *Monthly Notices of the Royal Astronomical Society*, 373, 369: [Oxford Academic](https://academic.oup.com/mnras/article/373/1/369/1381581).

These references motivate the numerical and cosmological separation of mode validation, spectrum normalization, transfer evolution, particle assignment, and perturbative displacement. They do not validate this standalone Rust contract as a complete cosmological pipeline.
