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

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct DiscretePowerBin {
    pub shell_index: u64,
    pub wave_number_m_inverse: f64,
    pub mean_coefficient_power: f64,
    pub mode_count: u64,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct DisplacementMode {
    pub wave_number: [i32; 3],
    pub real: [f64; 3],
    pub imaginary: [f64; 3],
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct PeriodicLatticeMassReport {
    pub particle_count: u64,
    pub particle_mass_kg: f64,
    pub total_mass_kg: f64,
    pub expected_total_mass_kg: f64,
    pub mass_residual_kg: f64,
    pub positions_within_box: bool,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct PeriodicLoadDiagnostic {
    pub cell_count: u64,
    pub particle_count: u64,
    pub occupied_cell_count: u64,
    pub minimum_cell_occupancy: u64,
    pub maximum_cell_occupancy: u64,
    pub mean_cell_occupancy: f64,
    pub mean_density_contrast: f64,
    pub maximum_absolute_density_contrast: f64,
}

pub fn diagnose_reference_density_particle_load(
    density_contrast: &[f64],
    positions: &[[f64; 3]],
    cells_per_axis: u32,
    box_size_m: f64,
) -> Result<PeriodicLoadDiagnostic, FourierFieldError> {
    if cells_per_axis < 2
        || density_contrast.len() != (cells_per_axis as usize).pow(3)
        || positions.is_empty()
        || !box_size_m.is_finite()
        || box_size_m <= 0.0
    {
        return Err(FourierFieldError::InvalidLoadDiagnostic);
    }
    if density_contrast.iter().any(|value| !value.is_finite()) {
        return Err(FourierFieldError::NonFiniteDensityValue);
    }
    let cells = cells_per_axis as usize;
    let mut occupancy = vec![0_u64; density_contrast.len()];
    for position in positions {
        if position
            .iter()
            .any(|value| !value.is_finite() || !(0.0..box_size_m).contains(value))
        {
            return Err(FourierFieldError::PositionOutsidePeriodicBox);
        }
        let indices = position.map(|value| ((value / box_size_m) * cells as f64).floor() as usize);
        let index = indices[0] * cells * cells + indices[1] * cells + indices[2];
        occupancy[index] = occupancy[index]
            .checked_add(1)
            .ok_or(FourierFieldError::InvalidLoadDiagnostic)?;
    }
    let occupied_cell_count = occupancy.iter().filter(|count| **count > 0).count() as u64;
    let minimum_cell_occupancy = *occupancy.iter().min().unwrap_or(&0);
    let maximum_cell_occupancy = *occupancy.iter().max().unwrap_or(&0);
    let particle_count =
        u64::try_from(positions.len()).map_err(|_| FourierFieldError::InvalidLoadDiagnostic)?;
    let mean_cell_occupancy = particle_count as f64 / occupancy.len() as f64;
    let mean_density_contrast =
        density_contrast.iter().sum::<f64>() / density_contrast.len() as f64;
    let maximum_absolute_density_contrast = density_contrast
        .iter()
        .map(|value| value.abs())
        .fold(0.0, f64::max);
    if !mean_cell_occupancy.is_finite()
        || !mean_density_contrast.is_finite()
        || !maximum_absolute_density_contrast.is_finite()
    {
        return Err(FourierFieldError::NonFiniteLoadDiagnostic);
    }
    Ok(PeriodicLoadDiagnostic {
        cell_count: density_contrast.len() as u64,
        particle_count,
        occupied_cell_count,
        minimum_cell_occupancy,
        maximum_cell_occupancy,
        mean_cell_occupancy,
        mean_density_contrast,
        maximum_absolute_density_contrast,
    })
}

pub fn diagnose_periodic_lattice_mass(
    positions: &[[f64; 3]],
    box_size_m: f64,
    particle_mass_kg: f64,
    expected_total_mass_kg: f64,
) -> Result<PeriodicLatticeMassReport, FourierFieldError> {
    if positions.is_empty()
        || !box_size_m.is_finite()
        || box_size_m <= 0.0
        || !particle_mass_kg.is_finite()
        || particle_mass_kg < 0.0
        || !expected_total_mass_kg.is_finite()
        || expected_total_mass_kg < 0.0
    {
        return Err(FourierFieldError::InvalidMassDiagnostic);
    }
    let positions_within_box = positions.iter().all(|position| {
        position
            .iter()
            .all(|value| value.is_finite() && (0.0..box_size_m).contains(value))
    });
    if !positions_within_box {
        return Err(FourierFieldError::PositionOutsidePeriodicBox);
    }
    let particle_count =
        u64::try_from(positions.len()).map_err(|_| FourierFieldError::InvalidMassDiagnostic)?;
    let total_mass_kg = particle_count as f64 * particle_mass_kg;
    let mass_residual_kg = total_mass_kg - expected_total_mass_kg;
    if !total_mass_kg.is_finite() || !mass_residual_kg.is_finite() {
        return Err(FourierFieldError::NonFiniteMassDiagnostic);
    }
    Ok(PeriodicLatticeMassReport {
        particle_count,
        particle_mass_kg,
        total_mass_kg,
        expected_total_mass_kg,
        mass_residual_kg,
        positions_within_box,
    })
}

/// Applies dimensionless reference displacement modes to a periodic cubic lattice.
pub fn apply_reference_displacement_to_lattice(
    cells_per_axis: u32,
    box_size_m: f64,
    modes: &[DisplacementMode],
    amplitude: f64,
) -> Result<Vec<[f64; 3]>, FourierFieldError> {
    if cells_per_axis < 2 || !box_size_m.is_finite() || box_size_m <= 0.0 || !amplitude.is_finite()
    {
        return Err(FourierFieldError::InvalidDisplacementApplication);
    }
    let cells = cells_per_axis as usize;
    let normalization = (cells_per_axis as f64).powi(3);
    let mut positions = Vec::with_capacity(cells * cells * cells);
    for x in 0..cells {
        for y in 0..cells {
            for z in 0..cells {
                let base = [x as f64, y as f64, z as f64];
                let mut displacement = [0.0; 3];
                for mode in modes {
                    let phase = std::f64::consts::TAU
                        * (mode.wave_number[0] as f64 * base[0]
                            + mode.wave_number[1] as f64 * base[1]
                            + mode.wave_number[2] as f64 * base[2])
                        / cells_per_axis as f64;
                    let (sine, cosine) = phase.sin_cos();
                    for (component, value) in displacement.iter_mut().enumerate() {
                        *value += mode.real[component] * cosine - mode.imaginary[component] * sine;
                    }
                }
                let position = [
                    (box_size_m * (base[0] / cells_per_axis as f64)
                        + amplitude * displacement[0] / normalization)
                        .rem_euclid(box_size_m),
                    (box_size_m * (base[1] / cells_per_axis as f64)
                        + amplitude * displacement[1] / normalization)
                        .rem_euclid(box_size_m),
                    (box_size_m * (base[2] / cells_per_axis as f64)
                        + amplitude * displacement[2] / normalization)
                        .rem_euclid(box_size_m),
                ];
                if position.iter().any(|value| !value.is_finite()) {
                    return Err(FourierFieldError::NonFiniteDisplacedPosition);
                }
                positions.push(position);
            }
        }
    }
    Ok(positions)
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct PowerConvergenceReport {
    pub matched_shell_count: u64,
    pub max_relative_difference: f64,
    pub mean_relative_difference: f64,
}

pub fn compare_overlapping_shells(
    lower_resolution: &[DiscretePowerBin],
    higher_resolution: &[DiscretePowerBin],
) -> Result<PowerConvergenceReport, FourierFieldError> {
    let higher = higher_resolution
        .iter()
        .map(|bin| (bin.shell_index, bin))
        .collect::<BTreeMap<_, _>>();
    let mut count = 0_u64;
    let mut sum = 0.0;
    let mut maximum: f64 = 0.0;
    for lower in lower_resolution {
        let Some(higher) = higher.get(&lower.shell_index) else {
            continue;
        };
        let scale = lower
            .mean_coefficient_power
            .abs()
            .max(higher.mean_coefficient_power.abs());
        if !scale.is_finite() || scale == 0.0 {
            return Err(FourierFieldError::InvalidPowerComparison);
        }
        let relative = (higher.mean_coefficient_power - lower.mean_coefficient_power).abs() / scale;
        if !relative.is_finite() {
            return Err(FourierFieldError::NonFinitePower);
        }
        count += 1;
        sum += relative;
        maximum = maximum.max(relative);
    }
    if count == 0 {
        return Err(FourierFieldError::NoOverlappingShells);
    }
    Ok(PowerConvergenceReport {
        matched_shell_count: count,
        max_relative_difference: maximum,
        mean_relative_difference: sum / count as f64,
    })
}

impl DiscretePowerBin {
    /// Applies the explicit reference convention `V * <|delta_k|^2>`.
    ///
    /// This is useful for comparing fixed coefficient conventions across box
    /// sizes, but it is not a universal cosmological power-spectrum convention.
    pub fn reference_box_scaled_power(&self, box_size_m: f64) -> Result<f64, FourierFieldError> {
        if !box_size_m.is_finite() || box_size_m <= 0.0 {
            return Err(FourierFieldError::InvalidGrid);
        }
        let scaled = self.mean_coefficient_power * box_size_m.powi(3);
        if scaled.is_finite() {
            Ok(scaled)
        } else {
            Err(FourierFieldError::NonFinitePower)
        }
    }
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

    /// Reconstruct a dimensionless density contrast on the periodic lattice.
    ///
    /// This is a direct inverse-series reference calculation, normalized by `N^3`;
    /// it is intentionally not an FFT implementation or a physical density solver.
    pub fn reconstruct_reference_density_lattice(&self) -> Result<Vec<f64>, FourierFieldError> {
        let cells = self.cells_per_axis as usize;
        let normalization = (self.cells_per_axis as f64).powi(3);
        let mut density = Vec::with_capacity(cells * cells * cells);
        for x in 0..cells {
            for y in 0..cells {
                for z in 0..cells {
                    let base = [x as f64, y as f64, z as f64];
                    let mut contrast = 0.0;
                    for coefficient in &self.coefficients {
                        let phase = std::f64::consts::TAU
                            * (coefficient.wave_number[0] as f64 * base[0]
                                + coefficient.wave_number[1] as f64 * base[1]
                                + coefficient.wave_number[2] as f64 * base[2])
                            / self.cells_per_axis as f64;
                        let (sine, cosine) = phase.sin_cos();
                        contrast += coefficient.real * cosine - coefficient.imaginary * sine;
                    }
                    let value = contrast / normalization;
                    if !value.is_finite() {
                        return Err(FourierFieldError::NonFiniteDensityValue);
                    }
                    density.push(value);
                }
            }
        }
        Ok(density)
    }

    /// Solve the periodic first-order displacement relation mode by mode.
    ///
    /// This uses `Psi(k) = i k delta(k) / |k|^2` with integer lattice wave
    /// vectors. The result is a reference dimensionless displacement mode set;
    /// growth factors, physical units, transfer functions, and 2LPT remain
    /// outside this method.
    pub fn solve_reference_displacement(&self) -> Result<Vec<DisplacementMode>, FourierFieldError> {
        self.coefficients
            .iter()
            .filter(|coefficient| coefficient.wave_number != [0, 0, 0])
            .map(|coefficient| {
                let [x, y, z] = coefficient.wave_number;
                let norm_squared = (x as f64).mul_add(
                    x as f64,
                    (y as f64).mul_add(y as f64, (z as f64) * (z as f64)),
                );
                if !norm_squared.is_finite() || norm_squared <= 0.0 {
                    return Err(FourierFieldError::InvalidDisplacementSolve);
                }
                let wave = [x as f64, y as f64, z as f64];
                let real_factor = -coefficient.imaginary / norm_squared;
                let imaginary_factor = coefficient.real / norm_squared;
                let real = wave.map(|component| component * real_factor);
                let imaginary = wave.map(|component| component * imaginary_factor);
                if real
                    .iter()
                    .chain(imaginary.iter())
                    .any(|value| !value.is_finite())
                {
                    return Err(FourierFieldError::NonFiniteDisplacement);
                }
                Ok(DisplacementMode {
                    wave_number: coefficient.wave_number,
                    real,
                    imaginary,
                })
            })
            .collect()
    }

    /// Estimate shell-averaged coefficient power on the represented 3D lattice.
    ///
    /// This diagnoses the stored coefficients; it is not yet a physical power
    /// spectrum estimator with FFT normalization, windows, or deconvolution.
    pub fn estimate_isotropic_power(&self) -> Result<Vec<DiscretePowerBin>, FourierFieldError> {
        self.estimate_isotropic_power_with_nyquist(true)
    }

    /// Estimate shell power while optionally excluding modes touching Nyquist.
    ///
    /// Exclusion is useful for cross-resolution studies because an even-grid
    /// Nyquist mode is self-conjugate while the corresponding lower-wavenumber
    /// mode on a finer grid is not.
    pub fn estimate_isotropic_power_with_nyquist(
        &self,
        include_nyquist: bool,
    ) -> Result<Vec<DiscretePowerBin>, FourierFieldError> {
        let mut shells = BTreeMap::<u64, (f64, u64)>::new();
        for coefficient in &self.coefficients {
            if !include_nyquist
                && self.cells_per_axis.is_multiple_of(2)
                && coefficient
                    .wave_number
                    .iter()
                    .any(|component| component.abs() == (self.cells_per_axis / 2) as i32)
            {
                continue;
            }
            let [x, y, z] = coefficient.wave_number;
            let shell =
                (x as i64).pow(2) as u64 + (y as i64).pow(2) as u64 + (z as i64).pow(2) as u64;
            if shell == 0 {
                continue;
            }
            let power = coefficient.real.mul_add(
                coefficient.real,
                coefficient.imaginary * coefficient.imaginary,
            );
            if !power.is_finite() {
                return Err(FourierFieldError::NonFinitePower);
            }
            let entry = shells.entry(shell).or_insert((0.0, 0));
            entry.0 += power;
            entry.1 += 1;
        }
        if shells.is_empty() {
            return Err(FourierFieldError::NoNonZeroModes);
        }
        shells
            .into_iter()
            .map(|(shell, (sum, count))| {
                let mean = sum / count as f64;
                if !mean.is_finite() {
                    return Err(FourierFieldError::NonFinitePower);
                }
                Ok(DiscretePowerBin {
                    shell_index: shell,
                    wave_number_m_inverse: std::f64::consts::TAU * (shell as f64).sqrt()
                        / self.box_size_m,
                    mean_coefficient_power: mean,
                    mode_count: count,
                })
            })
            .collect()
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
    NoNonZeroModes,
    NonFinitePower,
    InvalidPowerComparison,
    NoOverlappingShells,
    InvalidDisplacementSolve,
    NonFiniteDisplacement,
    InvalidDisplacementApplication,
    NonFiniteDisplacedPosition,
    InvalidMassDiagnostic,
    PositionOutsidePeriodicBox,
    NonFiniteMassDiagnostic,
    NonFiniteDensityValue,
    InvalidLoadDiagnostic,
    NonFiniteLoadDiagnostic,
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

    #[test]
    fn discrete_power_is_shell_averaged_in_three_dimensions() {
        let bins = valid_field().estimate_isotropic_power().unwrap();
        assert_eq!(bins.len(), 2);
        assert_eq!(bins[0].shell_index, 1);
        assert_eq!(bins[0].mode_count, 2);
        assert_eq!(bins[0].mean_coefficient_power, 13.0);
        assert_eq!(bins[1].mode_count, 1);
        assert_eq!(bins[1].mean_coefficient_power, 1.0);
        assert!(bins[0].wave_number_m_inverse < bins[1].wave_number_m_inverse);
        assert_eq!(
            bins[0].reference_box_scaled_power(100.0).unwrap(),
            13_000_000.0
        );
        assert_eq!(
            bins[0].reference_box_scaled_power(0.0),
            Err(FourierFieldError::InvalidGrid)
        );
        assert_eq!(
            valid_field()
                .estimate_isotropic_power_with_nyquist(false)
                .unwrap()
                .len(),
            1
        );
        let report = compare_overlapping_shells(&bins, &bins).unwrap();
        assert_eq!(report.matched_shell_count, 2);
        assert_eq!(report.max_relative_difference, 0.0);
    }

    #[test]
    fn reference_displacement_solve_is_periodic_and_longitudinal() {
        let modes = valid_field().solve_reference_displacement().unwrap();
        let mode = modes
            .iter()
            .find(|mode| mode.wave_number == [1, 0, 0])
            .unwrap();
        assert_eq!(mode.real, [-3.0, 0.0, 0.0]);
        assert_eq!(mode.imaginary, [2.0, 0.0, 0.0]);
        let opposite = modes
            .iter()
            .find(|mode| mode.wave_number == [-1, 0, 0])
            .unwrap();
        assert_eq!(opposite.real, mode.real);
        assert_eq!(opposite.imaginary, mode.imaginary.map(|value| -value));
    }

    #[test]
    fn reference_displacement_application_is_deterministic_and_periodic() {
        let modes = valid_field().solve_reference_displacement().unwrap();
        let first = apply_reference_displacement_to_lattice(8, 100.0, &modes, 10.0).unwrap();
        let second = apply_reference_displacement_to_lattice(8, 100.0, &modes, 10.0).unwrap();
        assert_eq!(first, second);
        assert_eq!(first.len(), 512);
        assert!(first
            .iter()
            .all(|position| position.iter().all(|value| (0.0..100.0).contains(value))));

        let report = diagnose_periodic_lattice_mass(&first, 100.0, 2.5, 512.0 * 2.5).unwrap();
        assert_eq!(report.particle_count, 512);
        assert_eq!(report.total_mass_kg, 1280.0);
        assert_eq!(report.mass_residual_kg, 0.0);
        assert!(report.positions_within_box);

        let mut invalid = first;
        invalid[0][0] = 100.0;
        assert_eq!(
            diagnose_periodic_lattice_mass(&invalid, 100.0, 2.5, 1280.0),
            Err(FourierFieldError::PositionOutsidePeriodicBox)
        );
    }

    #[test]
    fn reference_density_reconstruction_is_finite_deterministic_and_zero_mean() {
        let field = valid_field();
        let first = field.reconstruct_reference_density_lattice().unwrap();
        let second = field.reconstruct_reference_density_lattice().unwrap();
        assert_eq!(first, second);
        assert_eq!(first.len(), 512);
        assert!(first.iter().all(|value| value.is_finite()));
        let mean = first.iter().sum::<f64>() / first.len() as f64;
        assert!(mean.abs() < 1.0e-15);

        let positions = apply_reference_displacement_to_lattice(8, 100.0, &[], 0.0).unwrap();
        let report =
            diagnose_reference_density_particle_load(&first, &positions, 8, 100.0).unwrap();
        assert_eq!(report.cell_count, 512);
        assert_eq!(report.particle_count, 512);
        assert_eq!(report.occupied_cell_count, 512);
        assert_eq!(report.minimum_cell_occupancy, 1);
        assert_eq!(report.maximum_cell_occupancy, 1);
        assert!((report.mean_density_contrast - mean).abs() < 1.0e-15);
    }
}
