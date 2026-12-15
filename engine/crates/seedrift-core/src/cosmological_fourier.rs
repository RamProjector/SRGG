//! Validation contract for periodic real-valued Fourier density fields.
//!
//! This module intentionally validates mode sets rather than implementing an
//! FFT. A real periodic density contrast requires Hermitian coefficients,
//! bounded signed integer modes, and a zero mean mode for mass conservation.

use std::collections::BTreeMap;

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct FourierCoefficient {
    pub wave_number: [i32; 3],
    pub real: f64,
    pub imaginary: f64,
}

impl FourierCoefficient {
    pub fn new(
        wave_number: [i32; 3],
        real: f64,
        imaginary: f64,
    ) -> Result<Self, FourierFieldError> {
        if !real.is_finite() || !imaginary.is_finite() {
            return Err(FourierFieldError::NonFiniteCoefficient);
        }
        Ok(Self {
            wave_number,
            real,
            imaginary,
        })
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct PeriodicFourierField {
    cells_per_axis: u32,
    box_size_m: f64,
    coefficients: Vec<FourierCoefficient>,
}

impl PeriodicFourierField {
    pub fn new(
        cells_per_axis: u32,
        box_size_m: f64,
        coefficients: Vec<FourierCoefficient>,
    ) -> Result<Self, FourierFieldError> {
        if cells_per_axis < 2 || !box_size_m.is_finite() || box_size_m <= 0.0 {
            return Err(FourierFieldError::InvalidGrid);
        }
        let mut by_mode = BTreeMap::new();
        for coefficient in coefficients {
            validate_mode(cells_per_axis, coefficient.wave_number)?;
            if coefficient.wave_number == [0, 0, 0]
                && (coefficient.real != 0.0 || coefficient.imaginary != 0.0)
            {
                return Err(FourierFieldError::NonZeroMeanDensityContrast);
            }
            if by_mode
                .insert(coefficient.wave_number, coefficient)
                .is_some()
            {
                return Err(FourierFieldError::DuplicateMode);
            }
        }
        for coefficient in by_mode.values() {
            let opposite =
                canonical_mode(cells_per_axis, coefficient.wave_number.map(|value| -value))?;
            let Some(conjugate) = by_mode.get(&opposite) else {
                return Err(FourierFieldError::MissingHermitianPartner {
                    wave_number: coefficient.wave_number,
                });
            };
            if coefficient.wave_number == opposite {
                if coefficient.imaginary != 0.0 {
                    return Err(FourierFieldError::NonRealSelfConjugateMode {
                        wave_number: coefficient.wave_number,
                    });
                }
            } else if coefficient.real != conjugate.real
                || coefficient.imaginary != -conjugate.imaginary
            {
                return Err(FourierFieldError::HermitianMismatch {
                    wave_number: coefficient.wave_number,
                });
            }
        }
        Ok(Self {
            cells_per_axis,
            box_size_m,
            coefficients: by_mode.into_values().collect(),
        })
    }

    pub const fn cells_per_axis(&self) -> u32 {
        self.cells_per_axis
    }
    pub const fn box_size_m(&self) -> f64 {
        self.box_size_m
    }
    pub fn coefficients(&self) -> &[FourierCoefficient] {
        &self.coefficients
    }

    pub fn canonical_bytes(&self) -> Vec<u8> {
        let mut bytes = Vec::new();
        bytes.extend_from_slice(b"SDFR");
        bytes.extend_from_slice(&1_u16.to_le_bytes());
        bytes.extend_from_slice(&self.cells_per_axis.to_le_bytes());
        bytes.extend_from_slice(&self.box_size_m.to_bits().to_le_bytes());
        bytes.extend_from_slice(&(self.coefficients.len() as u64).to_le_bytes());
        for coefficient in &self.coefficients {
            for component in coefficient.wave_number {
                bytes.extend_from_slice(&component.to_le_bytes());
            }
            bytes.extend_from_slice(&coefficient.real.to_bits().to_le_bytes());
            bytes.extend_from_slice(&coefficient.imaginary.to_bits().to_le_bytes());
        }
        bytes
    }
}

fn canonical_mode(cells_per_axis: u32, mode: [i32; 3]) -> Result<[i32; 3], FourierFieldError> {
    let half = (cells_per_axis / 2) as i32;
    let mut canonical = mode;
    for component in &mut canonical {
        if *component == half && cells_per_axis.is_multiple_of(2) {
            *component = -half;
        }
    }
    validate_mode(cells_per_axis, canonical)?;
    Ok(canonical)
}

fn validate_mode(cells_per_axis: u32, mode: [i32; 3]) -> Result<(), FourierFieldError> {
    let half = (cells_per_axis / 2) as i32;
    let upper = if cells_per_axis.is_multiple_of(2) {
        half
    } else {
        half + 1
    };
    if mode
        .iter()
        .any(|component| *component < -half || *component >= upper)
    {
        return Err(FourierFieldError::ModeOutsideNyquist { wave_number: mode });
    }
    Ok(())
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum FourierFieldError {
    InvalidGrid,
    NonFiniteCoefficient,
    ModeOutsideNyquist { wave_number: [i32; 3] },
    NonZeroMeanDensityContrast,
    DuplicateMode,
    MissingHermitianPartner { wave_number: [i32; 3] },
    HermitianMismatch { wave_number: [i32; 3] },
    NonRealSelfConjugateMode { wave_number: [i32; 3] },
}

#[cfg(test)]
mod tests {
    use super::*;

    fn valid_field() -> PeriodicFourierField {
        PeriodicFourierField::new(
            8,
            100.0,
            vec![
                FourierCoefficient::new([1, 0, 0], 2.0, 3.0).unwrap(),
                FourierCoefficient::new([-1, 0, 0], 2.0, -3.0).unwrap(),
                FourierCoefficient::new([0, 0, 0], 0.0, 0.0).unwrap(),
                FourierCoefficient::new([-4, 0, 0], 1.0, 0.0).unwrap(),
            ],
        )
        .unwrap()
    }

    #[test]
    fn valid_real_periodic_field_is_canonical_and_sorted() {
        let field = valid_field();
        assert_eq!(field.coefficients()[0].wave_number, [-4, 0, 0]);
        assert_eq!(field.coefficients()[1].wave_number, [-1, 0, 0]);
        assert_eq!(field.canonical_bytes(), valid_field().canonical_bytes());
    }

    #[test]
    fn field_rejects_mean_nyquist_duplicate_and_hermitian_errors() {
        assert_eq!(
            PeriodicFourierField::new(
                8,
                1.0,
                vec![FourierCoefficient::new([4, 0, 0], 1.0, 0.0).unwrap()],
            ),
            Err(FourierFieldError::ModeOutsideNyquist {
                wave_number: [4, 0, 0]
            })
        );
        assert_eq!(
            PeriodicFourierField::new(
                8,
                1.0,
                vec![FourierCoefficient::new([0, 0, 0], 1.0, 0.0).unwrap()],
            ),
            Err(FourierFieldError::NonZeroMeanDensityContrast)
        );
        assert_eq!(
            PeriodicFourierField::new(
                8,
                1.0,
                vec![
                    FourierCoefficient::new([1, 0, 0], 1.0, 0.0).unwrap(),
                    FourierCoefficient::new([-1, 0, 0], 1.0, 1.0).unwrap(),
                ],
            ),
            Err(FourierFieldError::HermitianMismatch {
                wave_number: [-1, 0, 0]
            })
        );
    }
}
