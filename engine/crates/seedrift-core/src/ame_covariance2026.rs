//! Streaming-friendly parser for the official AME2026 covariance.mas26 file.
//!
//! The source stores covariances in nu^2, where nu = 1e-9 u. It lists one
//! triangular orientation of each covariance pair. This module parses individual
//! lines so large archives can be audited with a buffered reader.

#[derive(Clone, Copy, Debug, Eq, PartialEq, Ord, PartialOrd, Hash)]
pub enum Ame2026CovarianceCode {
    Nuclide {
        mass_number: u16,
        proton_number: u16,
        isomer: u8,
    },
    PionPlus,
    PionMinus,
}

impl Ame2026CovarianceCode {
    pub fn from_raw(raw: u32) -> Result<Self, Ame2026CovarianceParseError> {
        match raw {
            11 => return Ok(Self::PionPlus),
            12 => return Ok(Self::PionMinus),
            _ => {}
        }

        let mass_number = raw / 10_000;
        let proton_number = (raw % 10_000) / 10;
        let isomer = (raw % 10) as u8;
        if mass_number == 0 || mass_number > u32::from(u16::MAX) || proton_number > mass_number {
            return Err(Ame2026CovarianceParseError::InvalidNuclideCode { raw });
        }

        Ok(Self::Nuclide {
            mass_number: mass_number as u16,
            proton_number: proton_number as u16,
            isomer,
        })
    }

    pub const fn raw(self) -> u32 {
        match self {
            Self::Nuclide {
                mass_number,
                proton_number,
                isomer,
            } => mass_number as u32 * 10_000 + proton_number as u32 * 10 + isomer as u32,
            Self::PionPlus => 11,
            Self::PionMinus => 12,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Ame2026CovarianceEntry {
    first: Ame2026CovarianceCode,
    second: Ame2026CovarianceCode,
    covariance_nu2: f64,
    source_line_number: usize,
}

impl Ame2026CovarianceEntry {
    pub const fn first(self) -> Ame2026CovarianceCode {
        self.first
    }

    pub const fn second(self) -> Ame2026CovarianceCode {
        self.second
    }

    pub const fn covariance_nu2(self) -> f64 {
        self.covariance_nu2
    }

    /// Converts nano-amu squared (nu^2) to unified atomic mass unit squared.
    pub const fn covariance_u2(self) -> f64 {
        self.covariance_nu2 * 1e-18
    }

    pub const fn source_line_number(self) -> usize {
        self.source_line_number
    }

    pub const fn is_variance(self) -> bool {
        self.first.raw() == self.second.raw()
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Ame2026CovarianceParseError {
    InvalidNuclideCode {
        raw: u32,
    },
    InvalidCovarianceValue {
        line_number: usize,
    },
    InvalidLowerTriangleOrder {
        line_number: usize,
        first: u32,
        second: u32,
    },
    NegativeVariance {
        line_number: usize,
    },
    InvalidRecord {
        line_number: usize,
    },
}

/// Parses one covariance source line. Blank/header/comment lines return None.
/// Numeric-looking malformed records return an error rather than being skipped.
pub fn parse_ame2026_covariance_line(
    line: &str,
    line_number: usize,
) -> Result<Option<Ame2026CovarianceEntry>, Ame2026CovarianceParseError> {
    let tokens: Vec<&str> = line.split_whitespace().collect();
    if tokens.is_empty() {
        return Ok(None);
    }
    if tokens[0].parse::<u32>().is_err() {
        return Ok(None);
    }
    if tokens.len() != 3 {
        return Err(Ame2026CovarianceParseError::InvalidRecord { line_number });
    }

    let first_raw = tokens[0]
        .parse::<u32>()
        .map_err(|_| Ame2026CovarianceParseError::InvalidRecord { line_number })?;
    let second_raw = tokens[1]
        .parse::<u32>()
        .map_err(|_| Ame2026CovarianceParseError::InvalidRecord { line_number })?;
    let covariance_nu2 = tokens[2]
        .parse::<f64>()
        .map_err(|_| Ame2026CovarianceParseError::InvalidCovarianceValue { line_number })?;
    if !covariance_nu2.is_finite() {
        return Err(Ame2026CovarianceParseError::InvalidCovarianceValue { line_number });
    }
    if first_raw < second_raw {
        return Err(Ame2026CovarianceParseError::InvalidLowerTriangleOrder {
            line_number,
            first: first_raw,
            second: second_raw,
        });
    }
    if first_raw == second_raw && covariance_nu2 < 0.0 {
        return Err(Ame2026CovarianceParseError::NegativeVariance { line_number });
    }

    Ok(Some(Ame2026CovarianceEntry {
        first: Ame2026CovarianceCode::from_raw(first_raw)?,
        second: Ame2026CovarianceCode::from_raw(second_raw)?,
        covariance_nu2,
        source_line_number: line_number,
    }))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_published_neutron_hydrogen_and_tritium_covariance_records() {
        let variance =
            parse_ame2026_covariance_line("     10000               10000           0.22302790", 6)
                .expect("variance row")
                .expect("data record");
        assert!(variance.is_variance());
        assert_eq!(variance.first().raw(), 10000);
        assert_eq!(variance.covariance_nu2(), 0.22302790);

        let covariance = parse_ame2026_covariance_line(
            "     30020               30010           0.46663699E-03",
            16,
        )
        .expect("covariance row")
        .expect("data record");
        assert_eq!(covariance.first().raw(), 30020);
        assert_eq!(covariance.second().raw(), 30010);
        assert!((covariance.covariance_nu2() - 0.00046663699).abs() < 1e-15);
        assert!((covariance.covariance_u2() - 4.6663699e-22).abs() < 1e-36);
    }

    #[test]
    fn decodes_nuclide_and_special_particle_codes() {
        assert_eq!(
            Ame2026CovarianceCode::from_raw(160080),
            Ok(Ame2026CovarianceCode::Nuclide {
                mass_number: 16,
                proton_number: 8,
                isomer: 0,
            })
        );
        assert_eq!(
            Ame2026CovarianceCode::from_raw(11),
            Ok(Ame2026CovarianceCode::PionPlus)
        );
        assert_eq!(
            Ame2026CovarianceCode::from_raw(12),
            Ok(Ame2026CovarianceCode::PionMinus)
        );
    }

    #[test]
    fn rejects_non_lower_triangle_order_and_negative_variance() {
        assert_eq!(
            parse_ame2026_covariance_line("10000 10010 0.1", 10),
            Err(Ame2026CovarianceParseError::InvalidLowerTriangleOrder {
                line_number: 10,
                first: 10000,
                second: 10010,
            })
        );
        assert_eq!(
            parse_ame2026_covariance_line("10000 10000 -0.1", 11),
            Err(Ame2026CovarianceParseError::NegativeVariance { line_number: 11 })
        );
    }

    #[test]
    fn rejects_invalid_codes_and_non_finite_covariance() {
        assert_eq!(
            Ame2026CovarianceCode::from_raw(999),
            Err(Ame2026CovarianceParseError::InvalidNuclideCode { raw: 999 })
        );
        assert_eq!(
            parse_ame2026_covariance_line("10000 10000 NaN", 12),
            Err(Ame2026CovarianceParseError::InvalidCovarianceValue { line_number: 12 })
        );
    }

    #[test]
    fn skips_headers_and_blank_lines_but_rejects_malformed_numeric_rows() {
        assert_eq!(
            parse_ame2026_covariance_line("Variances and Covariances in nano-amu**2", 1),
            Ok(None)
        );
        assert_eq!(parse_ame2026_covariance_line("   ", 2), Ok(None));
        assert_eq!(
            parse_ame2026_covariance_line("10000 10000", 3),
            Err(Ame2026CovarianceParseError::InvalidRecord { line_number: 3 })
        );
    }
}
