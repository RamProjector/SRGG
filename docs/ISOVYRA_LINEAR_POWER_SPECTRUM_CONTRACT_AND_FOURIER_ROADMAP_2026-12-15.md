

## Deterministic 3D reference realization update

`LinearPowerSpectrumSpec::realize_reference_modes` now enumerates a three-dimensional periodic Fourier lattice with integer modes `[kx, ky, kz]`. It converts each mode to

\[
k = \frac{2\pi}{L}\sqrt{k_x^2+k_y^2+k_z^2},
\]

filters modes against the declared spectrum domain, draws deterministic Gaussian real and imaginary parts from the engine-owned SplitMix64 stream, and inserts the conjugate partner required for a real density field. Self-conjugate Nyquist modes receive a real coefficient only. The result is passed through `PeriodicFourierField`, so duplicate modes, invalid Nyquist representatives, non-finite values, non-zero mean, and Hermitian inconsistencies remain fail-closed.

This is a reproducible reference realization and a dimensionality/contract test. Its coefficient variance uses the dimensionless power-law value as a deliberately simple normalization convention; it is not yet the finite-volume Fourier normalization used by a precision cosmology code. The implementation still lacks a transfer function, FFT/inverse FFT, measured discrete-power estimator, aliasing/window corrections, multi-fluid perturbation evolution, and external validation. The next gate is to measure the realized discrete spectrum and quantify convergence as box size and grid resolution change.
