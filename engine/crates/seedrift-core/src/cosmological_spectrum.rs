//! Versioned input contract for a linear cosmological power spectrum.
//!
//! This module does not implement a Boltzmann transfer function or FFT. It
//! carries the explicitly selected spectrum assumptions that those future
//! stages must consume, and provides a bounded power-law reference evaluator
//! for contract tests and controlled experiments.

use crate::cosmological_run::SourceRevision;

pub const COSMOLOGICAL_SPECTRUM_FORMAT_VERSION: u16 = 1;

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
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum CosmologicalSpectrumError {
    NonFiniteParameter,
    InvalidParameterRange,
    WaveNumberOutOfDomain,
    NonFiniteEvaluation,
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
}
