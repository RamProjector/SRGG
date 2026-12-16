//! Versioned input contract for a linear cosmological power spectrum.
//!
//! This module does not implement a Boltzmann transfer function or FFT. It
//! carries the explicitly selected spectrum assumptions that those future
//! stages must consume, and provides a bounded power-law reference evaluator
//! for contract tests and controlled experiments.

use crate::{
    cosmological_fourier::{FourierCoefficient, FourierFieldError, PeriodicFourierField},
    cosmological_run::SourceRevision,
    random::SeededRng,
};

pub const COSMOLOGICAL_SPECTRUM_FORMAT_VERSION: u16 = 1;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TransferFunctionSpecies {
    TotalMatter,
    ColdDarkMatter,
    Baryons,
    ColdDarkMatterPlusBaryons,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TransferFunctionNormalization {
    RelativeToPrimordialCurvature,
    RelativeToReferenceMatterContrast,
}

#[derive(Clone, Debug, PartialEq)]
pub struct TransferFunctionInputContract {
    source: SourceRevision,
    species: TransferFunctionSpecies,
    normalization: TransferFunctionNormalization,
    output_scale_factor: f64,
    minimum_wave_number_m_inverse: f64,
    maximum_wave_number_m_inverse: f64,
}

impl TransferFunctionInputContract {
    pub fn new(
        source: SourceRevision,
        species: TransferFunctionSpecies,
        normalization: TransferFunctionNormalization,
        output_scale_factor: f64,
        minimum_wave_number_m_inverse: f64,
        maximum_wave_number_m_inverse: f64,
    ) -> Result<Self, CosmologicalSpectrumError> {
        let values = [
            output_scale_factor,
            minimum_wave_number_m_inverse,
            maximum_wave_number_m_inverse,
        ];
        if values.iter().any(|value| !value.is_finite()) {
            return Err(CosmologicalSpectrumError::NonFiniteParameter);
        }
        if output_scale_factor <= 0.0
            || minimum_wave_number_m_inverse <= 0.0
            || maximum_wave_number_m_inverse < minimum_wave_number_m_inverse
        {
            return Err(CosmologicalSpectrumError::InvalidParameterRange);
        }
        Ok(Self {
            source,
            species,
            normalization,
            output_scale_factor,
            minimum_wave_number_m_inverse,
            maximum_wave_number_m_inverse,
        })
    }

    pub fn source(&self) -> &SourceRevision {
        &self.source
    }

    pub const fn species(&self) -> TransferFunctionSpecies {
        self.species
    }

    pub const fn normalization(&self) -> TransferFunctionNormalization {
        self.normalization
    }

    pub const fn output_scale_factor(&self) -> f64 {
        self.output_scale_factor
    }

    pub const fn minimum_wave_number_m_inverse(&self) -> f64 {
        self.minimum_wave_number_m_inverse
    }

    pub const fn maximum_wave_number_m_inverse(&self) -> f64 {
        self.maximum_wave_number_m_inverse
    }

    pub fn contains_wave_number(&self, wave_number_m_inverse: f64) -> bool {
        wave_number_m_inverse.is_finite()
            && (self.minimum_wave_number_m_inverse..=self.maximum_wave_number_m_inverse)
                .contains(&wave_number_m_inverse)
    }

    /// Canonical bytes for run identity; this contract carries inputs but does not evaluate T(k).
    pub fn canonical_bytes(&self) -> Vec<u8> {
        let mut bytes = Vec::new();
        bytes.extend_from_slice(b"SDTFC");
        bytes.extend_from_slice(&COSMOLOGICAL_SPECTRUM_FORMAT_VERSION.to_le_bytes());
        bytes.push(match self.species {
            TransferFunctionSpecies::TotalMatter => 0,
            TransferFunctionSpecies::ColdDarkMatter => 1,
            TransferFunctionSpecies::Baryons => 2,
            TransferFunctionSpecies::ColdDarkMatterPlusBaryons => 3,
        });
        bytes.push(match self.normalization {
            TransferFunctionNormalization::RelativeToPrimordialCurvature => 0,
            TransferFunctionNormalization::RelativeToReferenceMatterContrast => 1,
        });
        for value in [
            self.output_scale_factor,
            self.minimum_wave_number_m_inverse,
            self.maximum_wave_number_m_inverse,
        ] {
            bytes.extend_from_slice(&value.to_bits().to_le_bytes());
        }
        bytes.extend_from_slice(&(self.source.id().len() as u32).to_le_bytes());
        bytes.extend_from_slice(self.source.id().as_bytes());
        bytes.extend_from_slice(&self.source.revision().to_le_bytes());
        bytes
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct SampledTransferFunction {
    contract: TransferFunctionInputContract,
    samples: Vec<(f64, f64)>,
}

impl SampledTransferFunction {
    pub fn new(
        contract: TransferFunctionInputContract,
        samples: Vec<(f64, f64)>,
    ) -> Result<Self, CosmologicalSpectrumError> {
        if samples.len() < 2 {
            return Err(CosmologicalSpectrumError::InsufficientTransferSamples);
        }
        let mut previous_wave_number = None;
        for (wave_number, transfer) in &samples {
            if !wave_number.is_finite()
                || !transfer.is_finite()
                || !contract.contains_wave_number(*wave_number)
            {
                return Err(CosmologicalSpectrumError::InvalidTransferSample);
            }
            if previous_wave_number.is_some_and(|previous| *wave_number <= previous) {
                return Err(CosmologicalSpectrumError::UnorderedTransferSamples);
            }
            previous_wave_number = Some(*wave_number);
        }
        Ok(Self { contract, samples })
    }

    pub fn contract(&self) -> &TransferFunctionInputContract {
        &self.contract
    }

    pub fn samples(&self) -> &[(f64, f64)] {
        &self.samples
    }

    /// Interpolate linearly in `ln(k)` and reject all extrapolation.
    pub fn evaluate(&self, wave_number_m_inverse: f64) -> Result<f64, CosmologicalSpectrumError> {
        if !self.contract.contains_wave_number(wave_number_m_inverse) {
            return Err(CosmologicalSpectrumError::WaveNumberOutOfDomain);
        }
        let Some(window) = self
            .samples
            .windows(2)
            .find(|window| wave_number_m_inverse <= window[1].0)
        else {
            return Err(CosmologicalSpectrumError::WaveNumberOutOfDomain);
        };
        let (lower_wave_number, lower_transfer) = window[0];
        let (upper_wave_number, upper_transfer) = window[1];
        let fraction = (wave_number_m_inverse.ln() - lower_wave_number.ln())
            / (upper_wave_number.ln() - lower_wave_number.ln());
        let transfer = lower_transfer + fraction * (upper_transfer - lower_transfer);
        if transfer.is_finite() {
            Ok(transfer)
        } else {
            Err(CosmologicalSpectrumError::NonFiniteEvaluation)
        }
    }

    /// Converts the sampled transfer value to a declared reference density amplitude.
    ///
    /// This is not a physical gauge conversion or matter-spectrum normalization. For a
    /// primordial-curvature-normalized table, the power-law reference amplitude supplies the
    /// square-root primordial factor. A reference-matter-contrast table is already interpreted
    /// as a density-amplitude multiplier and is returned unchanged.
    pub fn reference_density_amplitude_at(
        &self,
        primordial_spectrum: &LinearPowerSpectrumSpec,
        wave_number_m_inverse: f64,
    ) -> Result<f64, CosmologicalSpectrumError> {
        let transfer = self.evaluate(wave_number_m_inverse)?;
        let amplitude = match self.contract.normalization {
            TransferFunctionNormalization::RelativeToPrimordialCurvature => {
                transfer
                    * primordial_spectrum
                        .dimensionless_power_at(wave_number_m_inverse)?
                        .sqrt()
            }
            TransferFunctionNormalization::RelativeToReferenceMatterContrast => transfer,
        };
        if amplitude.is_finite() {
            Ok(amplitude)
        } else {
            Err(CosmologicalSpectrumError::NonFiniteEvaluation)
        }
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct LinearPowerSpectrumSpec {
    source: SourceRevision,
    pivot_wave_number_m_inverse: f64,
    dimensionless_amplitude: f64,
    scalar_spectral_index: f64,
    minimum_wave_number_m_inverse: f64,
    maximum_wave_number_m_inverse: f64,
}

impl LinearPowerSpectrumSpec {
    pub fn new(
        source: SourceRevision,
        pivot_wave_number_m_inverse: f64,
        dimensionless_amplitude: f64,
        scalar_spectral_index: f64,
        minimum_wave_number_m_inverse: f64,
        maximum_wave_number_m_inverse: f64,
    ) -> Result<Self, CosmologicalSpectrumError> {
        let values = [
            pivot_wave_number_m_inverse,
            dimensionless_amplitude,
            scalar_spectral_index,
            minimum_wave_number_m_inverse,
            maximum_wave_number_m_inverse,
        ];
        if values.iter().any(|value| !value.is_finite()) {
            return Err(CosmologicalSpectrumError::NonFiniteParameter);
        }
        if pivot_wave_number_m_inverse <= 0.0
            || dimensionless_amplitude <= 0.0
            || scalar_spectral_index <= 0.0
            || minimum_wave_number_m_inverse <= 0.0
            || maximum_wave_number_m_inverse < minimum_wave_number_m_inverse
            || pivot_wave_number_m_inverse < minimum_wave_number_m_inverse
            || pivot_wave_number_m_inverse > maximum_wave_number_m_inverse
        {
            return Err(CosmologicalSpectrumError::InvalidParameterRange);
        }
        Ok(Self {
            source,
            pivot_wave_number_m_inverse,
            dimensionless_amplitude,
            scalar_spectral_index,
            minimum_wave_number_m_inverse,
            maximum_wave_number_m_inverse,
        })
    }

    pub fn source(&self) -> &SourceRevision {
        &self.source
    }
    pub const fn pivot_wave_number_m_inverse(&self) -> f64 {
        self.pivot_wave_number_m_inverse
    }
    pub const fn dimensionless_amplitude(&self) -> f64 {
        self.dimensionless_amplitude
    }
    pub const fn scalar_spectral_index(&self) -> f64 {
        self.scalar_spectral_index
    }
    pub const fn minimum_wave_number_m_inverse(&self) -> f64 {
        self.minimum_wave_number_m_inverse
    }
    pub const fn maximum_wave_number_m_inverse(&self) -> f64 {
        self.maximum_wave_number_m_inverse
    }

    pub fn contains_wave_number(&self, wave_number_m_inverse: f64) -> bool {
        wave_number_m_inverse.is_finite()
            && (self.minimum_wave_number_m_inverse..=self.maximum_wave_number_m_inverse)
                .contains(&wave_number_m_inverse)
    }

    /// Dimensionless power-law reference evaluator within the declared domain.
    pub fn dimensionless_power_at(
        &self,
        wave_number_m_inverse: f64,
    ) -> Result<f64, CosmologicalSpectrumError> {
        if !self.contains_wave_number(wave_number_m_inverse) {
            return Err(CosmologicalSpectrumError::WaveNumberOutOfDomain);
        }
        let ratio = wave_number_m_inverse / self.pivot_wave_number_m_inverse;
        let power = self.dimensionless_amplitude * ratio.powf(self.scalar_spectral_index - 1.0);
        if !power.is_finite() || power <= 0.0 {
            return Err(CosmologicalSpectrumError::NonFiniteEvaluation);
        }
        Ok(power)
    }

    /// Canonical little-endian bytes for run-manifest provenance.
    pub fn canonical_bytes(&self) -> Vec<u8> {
        let mut bytes = Vec::new();
        bytes.extend_from_slice(b"SDPSP");
        bytes.extend_from_slice(&COSMOLOGICAL_SPECTRUM_FORMAT_VERSION.to_le_bytes());
        for value in [
            self.pivot_wave_number_m_inverse,
            self.dimensionless_amplitude,
            self.scalar_spectral_index,
            self.minimum_wave_number_m_inverse,
            self.maximum_wave_number_m_inverse,
        ] {
            bytes.extend_from_slice(&value.to_bits().to_le_bytes());
        }
        bytes.extend_from_slice(&(self.source.id().len() as u32).to_le_bytes());
        bytes.extend_from_slice(self.source.id().as_bytes());
        bytes.extend_from_slice(&self.source.revision().to_le_bytes());
        bytes
    }

    /// Realize a deterministic 3D Gaussian mode set inside the declared domain.
    ///
    /// The coefficient variance uses the contract's dimensionless power as a
    /// reference normalization. It is not a transfer-function or finite-volume
    /// normalization and must not be used for precision cosmology claims.
    pub fn realize_reference_modes(
        &self,
        cells_per_axis: u32,
        box_size_m: f64,
        seed: u64,
    ) -> Result<PeriodicFourierField, SpectrumRealizationError> {
        if cells_per_axis < 2 || !box_size_m.is_finite() || box_size_m <= 0.0 {
            return Err(SpectrumRealizationError::InvalidGrid);
        }
        let mut coefficients = Vec::new();
        let half = (cells_per_axis / 2) as i32;
        let upper = if cells_per_axis.is_multiple_of(2) {
            half
        } else {
            half + 1
        };
        for x in -half..upper {
            for y in -half..upper {
                for z in -half..upper {
                    let mode = [x, y, z];
                    if mode == [0, 0, 0] {
                        continue;
                    }
                    let opposite = canonical_mode(cells_per_axis, [-x, -y, -z]);
                    if mode > opposite {
                        continue;
                    }
                    let wave_number = (x as f64).hypot((y as f64).hypot(z as f64))
                        * std::f64::consts::TAU
                        / box_size_m;
                    if !self.contains_wave_number(wave_number) {
                        continue;
                    }
                    let power = self
                        .dimensionless_power_at(wave_number)
                        .map_err(SpectrumRealizationError::Spectrum)?;
                    let mut rng = SeededRng::new(mode_seed(seed, mode));
                    let (real, imaginary) = if mode == opposite {
                        (standard_normal(&mut rng) * power.sqrt(), 0.0)
                    } else {
                        let sigma = (0.5 * power).sqrt();
                        (
                            standard_normal(&mut rng) * sigma,
                            standard_normal(&mut rng) * sigma,
                        )
                    };
                    coefficients.push(FourierCoefficient::new(mode, real, imaginary)?);
                    if mode != opposite {
                        coefficients.push(FourierCoefficient::new(opposite, real, -imaginary)?);
                    }
                }
            }
        }
        PeriodicFourierField::new(cells_per_axis, box_size_m, coefficients)
            .map_err(SpectrumRealizationError::Fourier)
    }

    /// Realize modes using a bounded sampled transfer function and the reference adapter.
    pub fn realize_reference_modes_with_transfer(
        &self,
        transfer: &SampledTransferFunction,
        cells_per_axis: u32,
        box_size_m: f64,
        seed: u64,
    ) -> Result<PeriodicFourierField, SpectrumRealizationError> {
        if cells_per_axis < 2 || !box_size_m.is_finite() || box_size_m <= 0.0 {
            return Err(SpectrumRealizationError::InvalidGrid);
        }
        let mut coefficients = Vec::new();
        let half = (cells_per_axis / 2) as i32;
        let upper = if cells_per_axis.is_multiple_of(2) {
            half
        } else {
            half + 1
        };
        for x in -half..upper {
            for y in -half..upper {
                for z in -half..upper {
                    let mode = [x, y, z];
                    if mode == [0, 0, 0] {
                        continue;
                    }
                    let opposite = canonical_mode(cells_per_axis, [-x, -y, -z]);
                    if mode > opposite {
                        continue;
                    }
                    let wave_number = (x as f64).hypot((y as f64).hypot(z as f64))
                        * std::f64::consts::TAU
                        / box_size_m;
                    let amplitude = match transfer.reference_density_amplitude_at(self, wave_number)
                    {
                        Ok(value) => value,
                        Err(CosmologicalSpectrumError::WaveNumberOutOfDomain) => continue,
                        Err(error) => return Err(SpectrumRealizationError::Spectrum(error)),
                    };
                    let power = amplitude * amplitude;
                    let mut rng = SeededRng::new(mode_seed(seed, mode));
                    let (real, imaginary) = if mode == opposite {
                        (standard_normal(&mut rng) * amplitude.abs(), 0.0)
                    } else {
                        let sigma = (0.5 * power).sqrt();
                        (
                            standard_normal(&mut rng) * sigma,
                            standard_normal(&mut rng) * sigma,
                        )
                    };
                    coefficients.push(FourierCoefficient::new(mode, real, imaginary)?);
                    if mode != opposite {
                        coefficients.push(FourierCoefficient::new(opposite, real, -imaginary)?);
                    }
                }
            }
        }
        PeriodicFourierField::new(cells_per_axis, box_size_m, coefficients)
            .map_err(SpectrumRealizationError::Fourier)
    }
}

fn canonical_mode(cells_per_axis: u32, mut mode: [i32; 3]) -> [i32; 3] {
    let half = (cells_per_axis / 2) as i32;
    if cells_per_axis.is_multiple_of(2) {
        for component in &mut mode {
            if *component == half {
                *component = -half;
            }
        }
    }
    mode
}

fn standard_normal(rng: &mut SeededRng) -> f64 {
    let u = (1.0 - rng.next_f64()).max(f64::MIN_POSITIVE);
    let v = rng.next_f64();
    (-2.0 * u.ln()).sqrt() * (std::f64::consts::TAU * v).cos()
}

fn mode_seed(seed: u64, mode: [i32; 3]) -> u64 {
    let mut value = seed ^ 0xD1B5_4A32_D192_ED03;
    for component in mode {
        value ^= (component as i64 as u64).wrapping_add(0x9E37_79B9_7F4A_7C15);
        value = value.rotate_left(27).wrapping_mul(0xBF58_476D_1CE4_E5B9);
    }
    value ^ (value >> 31)
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum CosmologicalSpectrumError {
    NonFiniteParameter,
    InvalidParameterRange,
    WaveNumberOutOfDomain,
    NonFiniteEvaluation,
    InsufficientTransferSamples,
    InvalidTransferSample,
    UnorderedTransferSamples,
}

#[derive(Clone, Debug, PartialEq)]
pub enum SpectrumRealizationError {
    InvalidGrid,
    Spectrum(CosmologicalSpectrumError),
    Fourier(FourierFieldError),
}

impl From<FourierFieldError> for SpectrumRealizationError {
    fn from(error: FourierFieldError) -> Self {
        Self::Fourier(error)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn spectrum() -> LinearPowerSpectrumSpec {
        LinearPowerSpectrumSpec::new(
            SourceRevision::new("planck-linear-baseline", 1).unwrap(),
            0.05,
            2.1e-9,
            0.96,
            0.001,
            10.0,
        )
        .unwrap()
    }

    #[test]
    fn power_law_is_finite_monotonic_and_pivot_normalized() {
        let spec = spectrum();
        assert_eq!(spec.dimensionless_power_at(0.05).unwrap(), 2.1e-9);
        assert!(spec.dimensionless_power_at(0.1).unwrap() < 2.1e-9);
        assert!(spec.dimensionless_power_at(0.0001).is_err());
    }

    #[test]
    fn spectrum_contract_is_canonical_and_rejects_invalid_domains() {
        let first = spectrum();
        let second = spectrum();
        assert_eq!(first.canonical_bytes(), second.canonical_bytes());
        assert_eq!(first.canonical_bytes()[..5], *b"SDPSP");
        assert_eq!(
            LinearPowerSpectrumSpec::new(
                SourceRevision::new("source", 1).unwrap(),
                1.0,
                1.0,
                0.96,
                2.0,
                1.0,
            ),
            Err(CosmologicalSpectrumError::InvalidParameterRange)
        );
    }

    #[test]
    fn transfer_function_contract_is_typed_bounded_and_canonical() {
        let first = TransferFunctionInputContract::new(
            SourceRevision::new("class-reference", 4).unwrap(),
            TransferFunctionSpecies::TotalMatter,
            TransferFunctionNormalization::RelativeToPrimordialCurvature,
            1.0,
            1.0e-4,
            10.0,
        )
        .unwrap();
        let second = first.clone();
        assert_eq!(first, second);
        assert_eq!(first.canonical_bytes(), second.canonical_bytes());
        assert!(first.contains_wave_number(1.0));
        assert!(!first.contains_wave_number(0.0));
        assert_eq!(&first.canonical_bytes()[..5], b"SDTFC");
        assert!(TransferFunctionInputContract::new(
            SourceRevision::new("class-reference", 4).unwrap(),
            TransferFunctionSpecies::TotalMatter,
            TransferFunctionNormalization::RelativeToPrimordialCurvature,
            0.0,
            1.0e-4,
            10.0,
        )
        .is_err());

        let table =
            SampledTransferFunction::new(first, vec![(1.0e-4, 1.0), (1.0, 0.5), (10.0, 0.1)])
                .unwrap();
        assert!((table.evaluate(0.01).unwrap() - 0.75).abs() < 1.0e-12);
        assert!(table.evaluate(1.0e-5).is_err());
        assert_eq!(table.samples().len(), 3);
        assert!(SampledTransferFunction::new(
            table.contract().clone(),
            vec![(1.0, 0.5), (1.0, 0.4)]
        )
        .is_err());
        assert!(
            (table
                .reference_density_amplitude_at(&spectrum(), 0.01)
                .unwrap()
                - 0.75 * 2.1e-9_f64.sqrt() * (0.01_f64 / 0.05).powf((0.96_f64 - 1.0) / 2.0))
            .abs()
                < 1.0e-15
        );
        let first = spectrum()
            .realize_reference_modes_with_transfer(&table, 8, 1.0e3, 42)
            .unwrap();
        let second = spectrum()
            .realize_reference_modes_with_transfer(&table, 8, 1.0e3, 42)
            .unwrap();
        assert_eq!(first, second);
        assert!(first
            .coefficients()
            .iter()
            .any(|coefficient| coefficient.wave_number[2] != 0));
    }

    #[test]
    fn reference_realization_is_deterministic_and_three_dimensional() {
        let spec = spectrum();
        let first = spec.realize_reference_modes(8, 1.0e3, 42).unwrap();
        let second = spec.realize_reference_modes(8, 1.0e3, 42).unwrap();
        assert_eq!(first, second);
        assert_eq!(first.cells_per_axis(), 8);
        assert!(first
            .coefficients()
            .iter()
            .any(|coefficient| coefficient.wave_number[2] != 0));
        assert!(first
            .coefficients()
            .iter()
            .all(|coefficient| coefficient.real.is_finite() && coefficient.imaginary.is_finite()));
    }

    #[test]
    fn overlapping_resolution_shells_reuse_mode_keyed_randomness() {
        let spec = spectrum();
        let lower = spec.realize_reference_modes(3, 1.0e3, 42).unwrap();
        let higher = spec.realize_reference_modes(7, 1.0e3, 42).unwrap();
        let lower_power = lower.estimate_isotropic_power().unwrap();
        let higher_power = higher.estimate_isotropic_power().unwrap();
        let report = crate::compare_overlapping_shells(&lower_power, &higher_power).unwrap();
        assert!(report.matched_shell_count > 0);
        assert_eq!(report.max_relative_difference, 0.0);
    }
}
