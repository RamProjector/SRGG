

### Universe-generation foundation update 2026-12-15 — linear power-spectrum input contract

Added `engine/crates/seedrift-core/src/cosmological_spectrum.rs`, exporting `LinearPowerSpectrumSpec` with source revision, pivot wavenumber, dimensionless amplitude, scalar spectral index, closed domain checks, a bounded power-law reference evaluator, and canonical serialization. This is the provenance-bearing input boundary needed before a primordial spectrum or transfer-function result can feed the initial-condition generator.

The contract intentionally does not implement CLASS/CAMB, a transfer function, Gaussian random-field realization, FFT, multi-fluid evolution, gauge conversion, or power-spectrum validation. The dated roadmap `docs/ISOVYRA_LINEAR_POWER_SPECTRUM_CONTRACT_AND_FOURIER_ROADMAP_2026-12-15.md` records the equations, references, normalization boundary, Fourier validation ladder, and remaining scientific gaps. The website landing page links this roadmap alongside the Zel'dovich implementation note. The next implementation should add periodic Fourier-mode enumeration and diagnostics with explicit Hermitian symmetry, zero-mean and mass checks, Nyquist/domain rejection, resolution studies, and only then connect sampled spectrum modes to displacements.
