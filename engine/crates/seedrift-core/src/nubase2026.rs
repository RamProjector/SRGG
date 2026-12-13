//! Fixed-width NUBASE2026 evaluated nuclear-state record parser.
//!
//! The parser preserves state codes and raw decay text. It does not convert
//! half-lives, infer missing branches, or turn raw branching text into a
//! validated DecayBranchScheme.

use crate::decay_scheme::{NuclearState, NuclearStateId};
use crate::nuclear::Nuclide;

#[derive(Clone, Debug, PartialEq)]
pub struct NubaseNumericField {
    raw: String,
    value: Option<f64>,
    estimated: bool,
}

impl NubaseNumericField {
    pub fn raw(&self) -> &str {
        &self.raw
    }

    pub const fn value(&self) -> Option<f64> {
        self.value
    }

    pub const fn is_estimated(&self) -> bool {
        self.estimated
    }
}


/// SI conversion for a NUBASE half-life unit. The year uses the Julian-year
/// convention (365.25 days); the original unit and text remain available.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum NubaseTimeUnit {
    Year, Day, Hour, Minute, Second, Millisecond, Microsecond,
    Nanosecond, Picosecond, Femtosecond, Attosecond,
}

impl NubaseTimeUnit {
    pub const fn seconds_per_unit(self) -> f64 {
        match self {
            Self::Year => 31_557_600.0,
            Self::Day => 86_400.0,
            Self::Hour => 3_600.0,
            Self::Minute => 60.0,
            Self::Second => 1.0,
            Self::Millisecond => 1.0e-3,
            Self::Microsecond => 1.0e-6,
            Self::Nanosecond => 1.0e-9,
            Self::Picosecond => 1.0e-12,
            Self::Femtosecond => 1.0e-15,
            Self::Attosecond => 1.0e-18,
        }
    }

    fn parse(raw: &str) -> Option<Self> {
        match raw.trim() {
            "y" => Some(Self::Year), "d" => Some(Self::Day),
            "h" => Some(Self::Hour), "m" => Some(Self::Minute),
            "s" => Some(Self::Second), "ms" => Some(Self::Millisecond),
            "us" => Some(Self::Microsecond), "ns" => Some(Self::Nanosecond),
            "ps" => Some(Self::Picosecond), "fs" => Some(Self::Femtosecond),
            "as" => Some(Self::Attosecond), _ => None,
        }
    }
}

/// Stable, finite SI-normalized, or deliberately unparsed half-life value.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum NubaseHalfLife {
    Stable,
    Finite { seconds: f64, uncertainty_seconds: Option<f64>, unit: NubaseTimeUnit },
    Unparsed,
}

#[derive(Clone, Debug, PartialEq)]
pub struct Nubase2026Entry {
    state: NuclearState,
    state_index: u16,
    state_symbol: Option<char>,
    element_label: String,
    mass_excess_kev: NubaseNumericField,
    mass_excess_uncertainty_kev: NubaseNumericField,
    excitation_energy_kev: NubaseNumericField,
    excitation_energy_uncertainty_kev: NubaseNumericField,
    excitation_origin: String,
    isomer_order_uncertain: bool,
    isomer_order_reversed: bool,
    half_life_raw: String,
    half_life_unit_raw: String,
    half_life_uncertainty_raw: String,
    half_life: NubaseHalfLife,
    spin_parity_raw: String,
    ensdf_year_raw: String,
    decay_data_raw: String,
    source_line_number: usize,
}

impl Nubase2026Entry {
    pub const fn state(&self) -> NuclearState {
        self.state
    }

    pub const fn state_index(&self) -> u16 {
        self.state_index
    }

    pub const fn state_symbol(&self) -> Option<char> {
        self.state_symbol
    }

    pub fn element_label(&self) -> &str {
        &self.element_label
    }

    pub const fn mass_excess_kev(&self) -> &NubaseNumericField {
        &self.mass_excess_kev
    }

    pub const fn mass_excess_uncertainty_kev(&self) -> &NubaseNumericField {
        &self.mass_excess_uncertainty_kev
    }

    pub const fn excitation_energy_kev(&self) -> &NubaseNumericField {
        &self.excitation_energy_kev
    }

    pub const fn excitation_energy_uncertainty_kev(&self) -> &NubaseNumericField {
        &self.excitation_energy_uncertainty_kev
    }

    pub fn excitation_origin(&self) -> &str {
        &self.excitation_origin
    }

    pub const fn isomer_order_uncertain(&self) -> bool {
        self.isomer_order_uncertain
    }

    pub const fn isomer_order_reversed(&self) -> bool {
        self.isomer_order_reversed
    }

    pub fn half_life_raw(&self) -> &str {
        &self.half_life_raw
    }

    pub fn half_life_unit_raw(&self) -> &str {
        &self.half_life_unit_raw
    }

    pub fn half_life_uncertainty_raw(&self) -> &str {
        &self.half_life_uncertainty_raw
    }

    pub const fn half_life(&self) -> NubaseHalfLife {
        self.half_life
    }

    pub fn spin_parity_raw(&self) -> &str {
        &self.spin_parity_raw
    }

    pub fn ensdf_year_raw(&self) -> &str {
        &self.ensdf_year_raw
    }

    pub fn decay_data_raw(&self) -> &str {
        &self.decay_data_raw
    }

    pub const fn source_line_number(&self) -> usize {
        self.source_line_number
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Nubase2026ParseError {
    InvalidRow { line_number: usize },
    InvalidStateCode { line_number: usize },
    InvalidNuclide { line_number: usize },
}

/// Parses the fixed-width NUBASE2026 `nubase.mas26.txt` table.
///
/// Raw state indices/symbols, half-life strings, spin/parity text, and decay
/// data are retained. In particular, the parser does not guess whether
/// ambiguous p/q/r/x state labels are isomers or levels.
pub fn parse_nubase2026_table(input: &str) -> Result<Vec<Nubase2026Entry>, Nubase2026ParseError> {
    let mut entries = Vec::new();

    for (line_index, line) in input.lines().enumerate() {
        let line_number = line_index + 1;
        if line.len() < 8 {
            continue;
        }

        let mass_number_field = field(line, 0, 3).unwrap_or_default().trim();
        let state_code_field = field(line, 4, 8).unwrap_or_default().trim();
        let parsed_mass_number = mass_number_field.parse::<u16>();
        let parsed_state_code = parse_state_code(state_code_field);

        let (mass_number, proton_number, state_index) =
            match (parsed_mass_number, parsed_state_code) {
                (Ok(mass_number), Ok((proton_number, state_index))) => {
                    (mass_number, proton_number, state_index)
                }
                (Err(_), Err(_)) => continue,
                _ => return Err(Nubase2026ParseError::InvalidRow { line_number }),
            };

        let Some(neutron_number) = mass_number.checked_sub(proton_number) else {
            return Err(Nubase2026ParseError::InvalidNuclide { line_number });
        };

        let padded_line = format!("{line:<209}");
        let line = padded_line.as_str();
        let element_label = field(line, 11, 16).unwrap_or_default().trim().to_owned();
        if element_label.is_empty() {
            return Err(Nubase2026ParseError::InvalidRow { line_number });
        }

        let state_symbol = field(line, 16, 17)
            .unwrap_or_default()
            .trim()
            .chars()
            .next();
        let state_id = if state_index == 0 {
            NuclearStateId::Ground
        } else if matches!(state_symbol, Some('m' | 'n')) {
            NuclearStateId::Isomer { index: state_index }
        } else {
            NuclearStateId::Evaluated {
                index: state_index,
                symbol: state_symbol,
            }
        };

        let nuclide = Nuclide::new(proton_number, neutron_number)
            .map_err(|_| Nubase2026ParseError::InvalidNuclide { line_number })?;
        let state = NuclearState::new(nuclide, state_id);

        let half_life_raw = field(line, 69, 78).unwrap_or_default().trim().to_owned();
        let half_life_unit_raw = field(line, 78, 80).unwrap_or_default().trim().to_owned();
        let half_life_uncertainty_raw = field(line, 81, 88).unwrap_or_default().trim().to_owned();
        let half_life = parse_half_life(&half_life_raw, &half_life_unit_raw, &half_life_uncertainty_raw);

        entries.push(Nubase2026Entry {
            state,
            state_index,
            state_symbol,
            element_label,
            mass_excess_kev: numeric_field(field(line, 18, 31).unwrap_or_default()),
            mass_excess_uncertainty_kev: numeric_field(field(line, 31, 42).unwrap_or_default()),
            excitation_energy_kev: numeric_field(field(line, 42, 54).unwrap_or_default()),
            excitation_energy_uncertainty_kev: numeric_field(
                field(line, 54, 65).unwrap_or_default(),
            ),
            excitation_origin: field(line, 65, 67).unwrap_or_default().trim().to_owned(),
            isomer_order_uncertain: field(line, 67, 68).unwrap_or_default().contains('*'),
            isomer_order_reversed: field(line, 68, 69).unwrap_or_default().contains('&'),
            half_life_raw,
            half_life_unit_raw,
            half_life_uncertainty_raw,
            half_life,
            spin_parity_raw: field(line, 88, 102).unwrap_or_default().trim().to_owned(),
            ensdf_year_raw: field(line, 102, 104).unwrap_or_default().trim().to_owned(),
            decay_data_raw: field(line, 119, 209).unwrap_or_default().trim().to_owned(),
            source_line_number: line_number,
        });
    }

    Ok(entries)
}


fn parse_half_life(value_raw: &str, unit_raw: &str, uncertainty_raw: &str) -> NubaseHalfLife {
    if value_raw.eq_ignore_ascii_case("stbl") {
        return NubaseHalfLife::Stable;
    }
    let Some(unit) = NubaseTimeUnit::parse(unit_raw) else {
        return NubaseHalfLife::Unparsed;
    };
    let Ok(value) = value_raw.parse::<f64>() else {
        return NubaseHalfLife::Unparsed;
    };
    if !value.is_finite() || value <= 0.0 {
        return NubaseHalfLife::Unparsed;
    }
    let uncertainty = if uncertainty_raw.is_empty() || uncertainty_raw == "-" {
        None
    } else {
        match uncertainty_raw.parse::<f64>() {
            Ok(value) if value.is_finite() && value >= 0.0 => Some(value * unit.seconds_per_unit()),
            _ => return NubaseHalfLife::Unparsed,
        }
    };
    let seconds = value * unit.seconds_per_unit();
    if !seconds.is_finite() || seconds <= 0.0 {
        return NubaseHalfLife::Unparsed;
    }
    NubaseHalfLife::Finite { seconds, uncertainty_seconds: uncertainty, unit }
}

fn parse_state_code(value: &str) -> Result<(u16, u16), ()> {
    if value.len() != 4 || !value.is_ascii() {
        return Err(());
    }
    let proton_number = value[..3].trim().parse::<u16>().map_err(|_| ())?;
    let state_index = value[3..4].parse::<u16>().map_err(|_| ())?;
    Ok((proton_number, state_index))
}

fn field(line: &str, start: usize, end: usize) -> Option<&str> {
    line.get(start..end)
}

fn numeric_field(raw: &str) -> NubaseNumericField {
    let raw = raw.trim().to_owned();
    let estimated = raw.contains('#');
    let normalized = raw.replace(['#', ' '], "");
    let value = if normalized.is_empty() || normalized.contains('*') {
        None
    } else {
        normalized
            .parse::<f64>()
            .ok()
            .filter(|value| value.is_finite())
    };
    NubaseNumericField {
        raw,
        value,
        estimated,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const NEUTRON_ROW: &str =
        "001 0000   1n       8071.318071   0.000440                            608.84   s 0.17   1/2+*         05               B-=100";
    const LI6_IAS_ROW: &str =
        "006 0038   6Li  i  17649.76       0.10     3562.88       0.10          55.8   as 1.2    0+      T=1   01               IT=100";
    const BE12_ISOMER_ROW: &str =
        "012 0041   12Be m  27328.8        2.1      2251          1            233     ns 7      0+            17               IT=100";
    const C12_STABLE_ROW: &str =
        "012 0060   12C         0.0        0.0                                 stbl              0+            17               IS=98.94 6";

    #[test]
    fn parses_ground_state_mass_half_life_and_decay_text() {
        let parsed =
            parse_nubase2026_table(&format!("# NUBASE header\n{NEUTRON_ROW}\n{C12_STABLE_ROW}"))
                .expect("valid NUBASE rows");

        assert_eq!(parsed.len(), 2);
        assert_eq!(parsed[0].state().state_id(), NuclearStateId::Ground);
        assert_eq!(parsed[0].mass_excess_kev().value(), Some(8071.318071));
        assert_eq!(parsed[0].half_life_raw(), "608.84");
        assert_eq!(parsed[0].half_life_unit_raw(), "s");
        assert_eq!(parsed[0].decay_data_raw(), "B-=100");
        assert_eq!(parsed[1].half_life_raw(), "stbl");
        assert_eq!(parsed[1].decay_data_raw(), "IS=98.94 6");
    }

    #[test]
    fn preserves_ambiguous_isobaric_analogue_state_code() {
        let parsed = parse_nubase2026_table(LI6_IAS_ROW).expect("valid IAS row");
        assert_eq!(parsed.len(), 1);
        assert_eq!(
            parsed[0].state().state_id(),
            NuclearStateId::Evaluated {
                index: 8,
                symbol: Some('i'),
            }
        );
        assert_eq!(parsed[0].excitation_energy_kev().value(), Some(3562.88));
        assert_eq!(parsed[0].half_life_unit_raw(), "as");
    }

    #[test]
    fn maps_explicit_m_n_codes_to_isomer_identity() {
        let parsed = parse_nubase2026_table(BE12_ISOMER_ROW).expect("valid isomer row");
        assert_eq!(parsed.len(), 1);
        assert_eq!(
            parsed[0].state().state_id(),
            NuclearStateId::Isomer { index: 1 }
        );
        assert_eq!(parsed[0].excitation_energy_kev().value(), Some(2251.0));
        assert_eq!(parsed[0].half_life_unit_raw(), "ns");
    }

    #[test]
    fn preserves_estimated_values_and_unknown_numeric_fields() {
        let estimated = "003 0030   3Li       28670#       2000#                                                    3/2-#         15               p=100";
        let parsed = parse_nubase2026_table(estimated).expect("valid estimated NUBASE row");
        assert_eq!(parsed.len(), 1);
        assert!(parsed[0].mass_excess_kev().is_estimated());
        assert_eq!(parsed[0].mass_excess_kev().value(), Some(28670.0));
        assert_eq!(parsed[0].excitation_energy_kev().value(), None);
    }
    #[test]
    fn normalizes_seconds_and_uncertainty_to_si() {
        let parsed = parse_nubase2026_table(NEUTRON_ROW).expect("valid neutron row");
        assert_eq!(parsed[0].half_life(), NubaseHalfLife::Finite {
            seconds: 608.84, uncertainty_seconds: Some(0.17), unit: NubaseTimeUnit::Second,
        });
    }

    #[test]
    fn normalizes_subsecond_isomer_half_life() {
        let parsed = parse_nubase2026_table(BE12_ISOMER_ROW).expect("valid isomer row");
        assert_eq!(parsed[0].half_life(), NubaseHalfLife::Finite {
            seconds: 233.0e-9, uncertainty_seconds: Some(7.0e-9), unit: NubaseTimeUnit::Nanosecond,
        });
    }

    #[test]
    fn stable_marker_is_not_mistaken_for_a_finite_half_life() {
        let parsed = parse_nubase2026_table(C12_STABLE_ROW).expect("valid stable row");
        assert_eq!(parsed[0].half_life(), NubaseHalfLife::Stable);
    }

    #[test]
    fn unknown_or_limit_notation_is_preserved_without_numeric_guessing() {
        assert_eq!(parse_half_life("<1.2", "s", ""), NubaseHalfLife::Unparsed);
        assert_eq!(parse_half_life("1.2", "??", ""), NubaseHalfLife::Unparsed);
        assert_eq!(parse_half_life("?", "s", ""), NubaseHalfLife::Unparsed);
    }

}
