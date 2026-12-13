//! Fixed-width AME2026 atomic-mass table parser.
//!
//! The parser follows the published AME2026 Fortran field layout. It is
//! deliberately version-specific: AME2026 changed field widths relative to
//! older evaluations, so older AME tables must not be parsed with this schema.

use crate::decay_scheme::{NuclearState, NuclearStateId};
use crate::nuclear::Nuclide;

use crate::mass::{
    MassConvention, MassDataStatus, MassEvaluation, MassRecord, MassRecordError,
};

#[derive(Clone, Debug, PartialEq)]
pub struct Ame2026MassEntry {
    record: MassRecord,
    source_line_number: usize,
    element_symbol: String,
}

impl Ame2026MassEntry {
    pub const fn record(&self) -> MassRecord {
        self.record
    }

    pub const fn source_line_number(&self) -> usize {
        self.source_line_number
    }

    pub fn element_symbol(&self) -> &str {
        &self.element_symbol
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Ame2026ParseError {
    InvalidRow { line_number: usize },
    InvalidNuclide { line_number: usize },
    InconsistentMassNumber { line_number: usize },
    MissingAtomicMass { line_number: usize },
    InvalidAtomicMass { line_number: usize },
    InvalidMassUncertainty { line_number: usize },
    InvalidMassRecord {
        line_number: usize,
        source: MassRecordError,
    },
}

/// Parses AME2026's fixed-width `mass_1.mas26.txt` distribution.
///
/// Atomic masses are stored as an integer-u field plus a fractional micro-u
/// field; their uncertainties are in micro-u. The function does not accept
/// whitespace-delimited approximations and does not parse older AME layouts.
pub fn parse_ame2026_mass_table(
    input: &str,
) -> Result<Vec<Ame2026MassEntry>, Ame2026ParseError> {
    let mut entries = Vec::new();

    for (line_index, line) in input.lines().enumerate() {
        let line_number = line_index + 1;
        if line.len() < 19 {
            continue;
        }

        let neutron_field = field(line, 4, 9).unwrap_or_default().trim();
        let proton_field = field(line, 9, 14).unwrap_or_default().trim();
        let mass_number_field = field(line, 14, 19).unwrap_or_default().trim();

        let parsed_identity = (
            neutron_field.parse::<u16>(),
            proton_field.parse::<u16>(),
            mass_number_field.parse::<u16>(),
        );
        let (neutrons, protons, mass_number) = match parsed_identity {
            (Ok(neutrons), Ok(protons), Ok(mass_number)) => {
                (neutrons, protons, mass_number)
            }
            (Err(_), Err(_), Err(_)) => continue,
            _ => return Err(Ame2026ParseError::InvalidRow { line_number }),
        };

        if u32::from(neutrons) + u32::from(protons) != u32::from(mass_number) {
            return Err(Ame2026ParseError::InconsistentMassNumber { line_number });
        }

        let padded_line = format!("{line:<135}");
        let line = padded_line.as_str();

        let element_symbol = field(line, 20, 23)
            .unwrap_or_default()
            .trim()
            .to_owned();
        if element_symbol.is_empty() {
            return Err(Ame2026ParseError::InvalidRow { line_number });
        }

        let mass_integer_field = field(line, 106, 109)
            .unwrap_or_default()
            .trim();
        let mass_fraction_field = field(line, 110, 123).unwrap_or_default();
        let mass_uncertainty_field = field(line, 123, 135).unwrap_or_default();
        let mass_excess_field = field(line, 28, 42).unwrap_or_default();

        let mass_integer = parse_numeric_field(mass_integer_field)
            .and_then(|value| u32::try_from(value).ok())
            .ok_or(Ame2026ParseError::InvalidAtomicMass { line_number })?;
        let (mass_fraction_micro_u, mass_fraction_estimated) =
            parse_required_float(mass_fraction_field)
                .ok_or(Ame2026ParseError::MissingAtomicMass { line_number })?;
        let mass_u = f64::from(mass_integer) + mass_fraction_micro_u / 1_000_000.0;

        let (mass_uncertainty_u, uncertainty_estimated) =
            match parse_optional_float(mass_uncertainty_field) {
                Some((value, estimated)) => (Some(value / 1_000_000.0), estimated),
                None if mass_uncertainty_field.trim().is_empty()
                    || mass_uncertainty_field.contains('*') =>
                {
                    (None, false)
                }
                None => return Err(Ame2026ParseError::InvalidMassUncertainty { line_number }),
            };

        let estimated = mass_integer_field.contains('#')
            || mass_fraction_estimated
            || uncertainty_estimated
            || mass_excess_field.contains('#');
        let data_status = if estimated {
            MassDataStatus::ExtrapolatedEstimate
        } else {
            MassDataStatus::Evaluated
        };

        let nuclide = Nuclide::new(protons, neutrons)
            .map_err(|_| Ame2026ParseError::InvalidNuclide { line_number })?;
        let state = NuclearState::new(nuclide, NuclearStateId::Ground);
        let record = MassRecord::new(
            state,
            MassConvention::NeutralAtom,
            mass_u,
            mass_uncertainty_u,
            MassEvaluation::Ame2026,
            data_status,
        )
        .map_err(|source| Ame2026ParseError::InvalidMassRecord {
            line_number,
            source,
        })?;

        entries.push(Ame2026MassEntry {
            record,
            source_line_number: line_number,
            element_symbol,
        });
    }

    Ok(entries)
}

fn field(line: &str, start: usize, end: usize) -> Option<&str> {
    line.get(start..end)
}

fn parse_numeric_field(field: &str) -> Option<i64> {
    let normalized = field.replace('#', "").trim().replace(' ', "");
    if normalized.is_empty() || normalized.contains('*') {
        return None;
    }
    normalized.parse::<i64>().ok()
}

fn parse_optional_float(field: &str) -> Option<(f64, bool)> {
    let estimated = field.contains('#');
    let normalized = field.replace('#', "").trim().replace(' ', "");
    if normalized.is_empty() || normalized.contains('*') {
        return None;
    }
    normalized
        .parse::<f64>()
        .ok()
        .filter(|value| value.is_finite() && *value >= 0.0)
        .map(|value| (value, estimated))
}

fn parse_required_float(field: &str) -> Option<(f64, bool)> {
    parse_optional_float(field).filter(|(value, _)| *value >= 0.0)
}

#[cfg(test)]
mod tests {
    use super::*;

    const NEUTRON_ROW: &str = "0  1    1    0    1  n         8071.31807     0.00044       0.0        0.0     B-    782.3470     0.0004    1 008664.91590     0.00047";
    const CARBON_12_ROW: &str = "0  6    6    6   12 C             0.0         0.0        7680.1446     0.0002  B- -17338.0679     0.9999   12 000000.0         0.0";

    #[test]
    fn parses_official_ame2026_fixed_width_neutron_and_carbon_rows() {
        let parsed = parse_ame2026_mass_table(&format!(
            "AME2026 header\n{NEUTRON_ROW}\n{CARBON_12_ROW}\n"
        ))
        .expect("valid AME2026 rows");

        assert_eq!(parsed.len(), 2);
        assert_eq!(parsed[0].element_symbol(), "n");
        assert_eq!(parsed[0].record().state().nuclide().proton_number(), 0);
        assert_eq!(parsed[0].record().state().nuclide().neutron_number(), 1);
        assert!((parsed[0].record().mass_u() - 1.008_664_915_90).abs() < 1.0e-12);
        assert!(
            (parsed[0]
                .record()
                .standard_uncertainty_u()
                .expect("AME uncertainty")
                - 4.7e-10)
                .abs()
                < 1.0e-15
        );
        assert_eq!(parsed[0].source_line_number(), 2);
        assert_eq!(parsed[1].record().state().nuclide().mass_number(), 12);
        assert_eq!(parsed[1].record().mass_u(), 12.0);
        assert_eq!(parsed[1].record().standard_uncertainty_u(), Some(0.0));
    }

    #[test]
    fn retains_ame_estimate_marker_as_extrapolated_status() {
        let mut estimated_bytes = format!("{NEUTRON_ROW:<135}").into_bytes();
        estimated_bytes[28..42].copy_from_slice(b" 8071#        ");
        estimated_bytes[110..123].copy_from_slice(b"008664.91590#");
        let estimated_row =
            String::from_utf8(estimated_bytes).expect("ASCII AME2026 fixture");
        let parsed = parse_ame2026_mass_table(&estimated_row).expect("valid estimated row");
        assert_eq!(parsed.len(), 1);
        assert_eq!(
            parsed[0].record().data_status(),
            MassDataStatus::ExtrapolatedEstimate
        );
        assert!((parsed[0].record().mass_u() - 1.008_664_915_90).abs() < 1.0e-12);
    }

    #[test]
    fn rejects_inconsistent_mass_number_and_missing_atomic_mass() {
        let inconsistent = NEUTRON_ROW.replacen("    1", "    2", 1);
        assert_eq!(
            parse_ame2026_mass_table(&inconsistent),
            Err(Ame2026ParseError::InconsistentMassNumber { line_number: 1 })
        );

        let missing_mass = format!(
            "{}{}{}",
            &NEUTRON_ROW[..110],
            "*************",
            &NEUTRON_ROW[123..]
        );
        assert_eq!(
            parse_ame2026_mass_table(&missing_mass),
            Err(Ame2026ParseError::MissingAtomicMass { line_number: 1 })
        );
    }
}
