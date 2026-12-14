//! Fixed-width NUBASE2026 evaluated nuclear-state record parser.
//!
//! The parser preserves state codes and raw decay text. Supported half-lives are
//! normalized to SI seconds with estimate/approximation flags; decay branches
//! are not inferred or converted into a validated DecayBranchScheme.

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
    Year,
    ScaledYear { multiplier: f64 },
    Day,
    Hour,
    Minute,
    Second,
    Millisecond,
    Microsecond,
    Nanosecond,
    Picosecond,
    Femtosecond,
    Attosecond,
    Zeptosecond,
    Yoctosecond,
}

impl NubaseTimeUnit {
    pub const fn seconds_per_unit(self) -> f64 {
        match self {
            Self::Year => 31_557_600.0,
            Self::ScaledYear { multiplier } => 31_557_600.0 * multiplier,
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
            Self::Zeptosecond => 1.0e-21,
            Self::Yoctosecond => 1.0e-24,
        }
    }

    fn parse(raw: &str) -> Option<Self> {
        match raw.trim() {
            "y" => Some(Self::Year),
            "ky" => Some(Self::ScaledYear { multiplier: 1.0e3 }),
            "My" => Some(Self::ScaledYear { multiplier: 1.0e6 }),
            "Gy" => Some(Self::ScaledYear { multiplier: 1.0e9 }),
            "Ty" => Some(Self::ScaledYear { multiplier: 1.0e12 }),
            "Py" => Some(Self::ScaledYear { multiplier: 1.0e15 }),
            "Ey" => Some(Self::ScaledYear { multiplier: 1.0e18 }),
            "Zy" => Some(Self::ScaledYear { multiplier: 1.0e21 }),
            "Yy" => Some(Self::ScaledYear { multiplier: 1.0e24 }),
            "d" => Some(Self::Day),
            "h" => Some(Self::Hour),
            "m" => Some(Self::Minute),
            "s" => Some(Self::Second),
            "ms" => Some(Self::Millisecond),
            "us" => Some(Self::Microsecond),
            "ns" => Some(Self::Nanosecond),
            "ps" => Some(Self::Picosecond),
            "fs" => Some(Self::Femtosecond),
            "as" => Some(Self::Attosecond),
            "zs" => Some(Self::Zeptosecond),
            "ys" => Some(Self::Yoctosecond),
            _ => None,
        }
    }
}

/// Stable, finite SI-normalized, or deliberately unparsed half-life value.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum NubaseHalfLife {
    Stable,
    Finite {
        seconds: f64,
        uncertainty_seconds: Option<f64>,
        unit: NubaseTimeUnit,
        estimated: bool,
        approximate: bool,
    },
    Unparsed,
}

/// Nominal decay constant derived from a NUBASE half-life.
///
/// The uncertainty is the first-order propagated magnitude of the reported
/// half-life uncertainty. It is not assigned a confidence level and is not
/// automatically treated as a Gaussian standard uncertainty.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct NubaseDecayConstant {
    value_s_inv: f64,
    uncertainty_s_inv: Option<f64>,
    estimated: bool,
    approximate: bool,
}

impl NubaseDecayConstant {
    pub const fn value_s_inv(self) -> f64 {
        self.value_s_inv
    }

    pub const fn uncertainty_s_inv(self) -> Option<f64> {
        self.uncertainty_s_inv
    }

    pub const fn is_estimated(self) -> bool {
        self.estimated
    }

    pub const fn is_approximate(self) -> bool {
        self.approximate
    }
}

impl NubaseHalfLife {
    /// Converts an explicitly stable or finite evaluated half-life to
    /// lambda = ln(2) / t. Unparsed/limit-valued entries return None.
    ///
    /// For a finite half-life, the reported absolute uncertainty magnitude is
    /// propagated linearly as |d lambda / d t| delta_t. This is a local
    /// first-order conversion, not a nonlinear interval or distribution model.
    pub fn decay_constant(self) -> Option<NubaseDecayConstant> {
        const LN_2: f64 = std::f64::consts::LN_2;
        match self {
            Self::Stable => Some(NubaseDecayConstant {
                value_s_inv: 0.0,
                uncertainty_s_inv: None,
                estimated: false,
                approximate: false,
            }),
            Self::Finite {
                seconds,
                uncertainty_seconds,
                estimated,
                approximate,
                ..
            } if seconds.is_finite() && seconds > 0.0 => {
                let value_s_inv = LN_2 / seconds;
                let uncertainty_s_inv =
                    uncertainty_seconds.map(|uncertainty| LN_2 * uncertainty / (seconds * seconds));
                if !value_s_inv.is_finite()
                    || uncertainty_s_inv.is_some_and(|value| !value.is_finite())
                {
                    return None;
                }
                Some(NubaseDecayConstant {
                    value_s_inv,
                    uncertainty_s_inv,
                    estimated,
                    approximate,
                })
            }
            Self::Finite { .. } | Self::Unparsed => None,
        }
    }
}

/// Whether a NUBASE intensity describes a decay mode or isotopic abundance.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum NubaseDecayDatumKind {
    DecayMode,
    IsotopicAbundance,
}

/// Parsed intensity syntax. Uncertainties remain in their evaluated raw form;
/// no digit-suffix convention is guessed or converted into an absolute error.
#[derive(Clone, Debug, PartialEq)]
pub enum NubaseDecayIntensity {
    Unspecified,
    Unknown,
    Exact {
        percent: f64,
        uncertainty_raw: Option<String>,
    },
    Approximate {
        percent: f64,
        uncertainty_raw: Option<String>,
    },
    LessThan {
        limit_percent: f64,
        uncertainty_raw: Option<String>,
    },
    GreaterThan {
        limit_percent: f64,
        uncertainty_raw: Option<String>,
    },
    /// Numeric intensity with a source marker whose semantics are not inferred.
    NumericWithMarker {
        percent: f64,
        qualifier: Option<char>,
        marker_raw: String,
        uncertainty_raw: Option<String>,
    },
    Unparsed {
        raw: String,
    },
}

/// One semicolon-delimited datum from the NUBASE decay/abundance field.
#[derive(Clone, Debug, PartialEq)]
pub struct NubaseDecayDatum {
    raw: String,
    mode: String,
    kind: NubaseDecayDatumKind,
    intensity: NubaseDecayIntensity,
    annotation_raw: Option<String>,
}

impl NubaseDecayDatum {
    pub fn raw(&self) -> &str {
        &self.raw
    }
    pub fn mode(&self) -> &str {
        &self.mode
    }
    pub const fn kind(&self) -> NubaseDecayDatumKind {
        self.kind
    }
    pub fn intensity(&self) -> &NubaseDecayIntensity {
        &self.intensity
    }
    pub fn annotation_raw(&self) -> Option<&str> {
        self.annotation_raw.as_deref()
    }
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
    decay_data: Vec<NubaseDecayDatum>,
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

    pub fn decay_data(&self) -> &[NubaseDecayDatum] {
        &self.decay_data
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
        let half_life = parse_half_life(
            &half_life_raw,
            &half_life_unit_raw,
            &half_life_uncertainty_raw,
        );
        let decay_data_raw = field(line, 119, 209).unwrap_or_default().trim().to_owned();
        let decay_data = parse_decay_data(&decay_data_raw);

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
            decay_data_raw,
            decay_data,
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

    // NUBASE uses '#' for TNN estimates and '~' for approximate values.
    // Inequality limits remain unparsed rather than being treated as exact.
    let mut value_text = value_raw.trim();
    let approximate = value_text.starts_with('~');
    if approximate {
        value_text = &value_text[1..];
    }
    let estimated = value_text.ends_with('#');
    if estimated {
        value_text = &value_text[..value_text.len() - 1];
    }
    let Ok(value) = value_text.trim().parse::<f64>() else {
        return NubaseHalfLife::Unparsed;
    };
    if !value.is_finite() || value <= 0.0 {
        return NubaseHalfLife::Unparsed;
    }

    // Some dT fields contain limits/annotations (e.g. ">550ns"). Keep the
    // central half-life usable, but expose no scalar uncertainty in that case.
    let uncertainty = uncertainty_raw
        .trim()
        .parse::<f64>()
        .ok()
        .filter(|value| value.is_finite() && *value >= 0.0)
        .map(|value| value * unit.seconds_per_unit());

    let seconds = value * unit.seconds_per_unit();
    if !seconds.is_finite() || seconds <= 0.0 {
        return NubaseHalfLife::Unparsed;
    }
    NubaseHalfLife::Finite {
        seconds,
        uncertainty_seconds: uncertainty,
        unit,
        estimated,
        approximate,
    }
}

fn parse_decay_data(raw: &str) -> Vec<NubaseDecayDatum> {
    raw.split(';')
        .map(str::trim)
        .filter(|token| !token.is_empty())
        .map(parse_decay_datum)
        .collect()
}

fn parse_decay_datum(raw: &str) -> NubaseDecayDatum {
    let (without_annotation, annotation_raw) = match raw.find('[') {
        Some(index) => (&raw[..index], Some(raw[index..].trim().to_owned())),
        None => (raw, None),
    };
    let token = without_annotation.trim();

    let separator = token.find('=').map(|index| (index, 1));
    let separator = separator.or_else(|| {
        token
            .char_indices()
            .find(|(index, ch)| *index > 0 && matches!(*ch, '~' | '<' | '>'))
            .map(|(index, _)| (index, 0))
    });
    let separator = separator.or_else(|| token.find(char::is_whitespace).map(|index| (index, 1)));

    let (mode, intensity_raw) = match separator {
        Some((index, separator_width)) => (
            token[..index].trim(),
            token[index + separator_width..].trim(),
        ),
        None => (token, ""),
    };
    let mode = mode.to_owned();
    let kind = if mode == "IS" {
        NubaseDecayDatumKind::IsotopicAbundance
    } else {
        NubaseDecayDatumKind::DecayMode
    };

    NubaseDecayDatum {
        raw: raw.to_owned(),
        mode,
        kind,
        intensity: parse_decay_intensity(intensity_raw),
        annotation_raw,
    }
}

fn parse_decay_intensity(raw: &str) -> NubaseDecayIntensity {
    let raw = raw.trim();
    if raw.is_empty() {
        return NubaseDecayIntensity::Unspecified;
    }
    if raw == "?" {
        return NubaseDecayIntensity::Unknown;
    }

    let (qualifier, numeric_raw) = match raw.chars().next().unwrap_or_default() {
        '~' => (Some('~'), raw[1..].trim()),
        '<' => (Some('<'), raw[1..].trim()),
        '>' => (Some('>'), raw[1..].trim()),
        _ => (None, raw),
    };
    if numeric_raw == "?" {
        return NubaseDecayIntensity::Unknown;
    }

    let mut parts = numeric_raw.split_whitespace();
    let Some(value_raw) = parts.next() else {
        return NubaseDecayIntensity::Unparsed {
            raw: raw.to_owned(),
        };
    };
    // The ASCII source uses a trailing '#' on some branch intensities. Keep
    // that marker as raw data; do not assign it an estimated/measured meaning
    // until the evaluation's branch-specific notation is independently clear.
    let (numeric_value_raw, marker_raw) = match value_raw.strip_suffix('#') {
        Some(value) => (value, Some("#".to_owned())),
        None => (value_raw, None),
    };
    let Ok(value) = numeric_value_raw.parse::<f64>() else {
        return NubaseDecayIntensity::Unparsed {
            raw: raw.to_owned(),
        };
    };
    if !value.is_finite() || value < 0.0 {
        return NubaseDecayIntensity::Unparsed {
            raw: raw.to_owned(),
        };
    }
    let uncertainty_raw = parts.next().map(str::to_owned);
    if parts.next().is_some() {
        return NubaseDecayIntensity::Unparsed {
            raw: raw.to_owned(),
        };
    }

    if let Some(marker_raw) = marker_raw {
        return NubaseDecayIntensity::NumericWithMarker {
            percent: value,
            qualifier,
            marker_raw,
            uncertainty_raw,
        };
    }

    match qualifier {
        Some('~') => NubaseDecayIntensity::Approximate {
            percent: value,
            uncertainty_raw,
        },
        Some('<') => NubaseDecayIntensity::LessThan {
            limit_percent: value,
            uncertainty_raw,
        },
        Some('>') => NubaseDecayIntensity::GreaterThan {
            limit_percent: value,
            uncertainty_raw,
        },
        _ => NubaseDecayIntensity::Exact {
            percent: value,
            uncertainty_raw,
        },
    }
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
        assert_eq!(
            parsed[0].half_life(),
            NubaseHalfLife::Finite {
                seconds: 608.84,
                uncertainty_seconds: Some(0.17),
                unit: NubaseTimeUnit::Second,
                estimated: false,
                approximate: false,
            }
        );
    }

    #[test]
    fn normalizes_subsecond_isomer_half_life() {
        let parsed = parse_nubase2026_table(BE12_ISOMER_ROW).expect("valid isomer row");
        let NubaseHalfLife::Finite {
            seconds,
            uncertainty_seconds: Some(uncertainty),
            unit,
            estimated,
            approximate,
        } = parsed[0].half_life()
        else {
            panic!("expected a finite half-life");
        };
        assert!((seconds - 233.0e-9).abs() < 1.0e-20);
        assert!((uncertainty - 7.0e-9).abs() < 1.0e-20);
        assert_eq!(unit, NubaseTimeUnit::Nanosecond);
        assert!(!estimated);
        assert!(!approximate);

        let decay_constant = parsed[0]
            .half_life()
            .decay_constant()
            .expect("finite evaluated half-life converts to a decay constant");
        let expected_rate = std::f64::consts::LN_2 / seconds;
        let expected_uncertainty = std::f64::consts::LN_2 * uncertainty / (seconds * seconds);
        assert!((decay_constant.value_s_inv() - expected_rate).abs() < 1.0e-6);
        assert!(
            (decay_constant.uncertainty_s_inv().unwrap() - expected_uncertainty).abs() < 1.0e-6
        );
    }

    #[test]
    fn stable_marker_is_not_mistaken_for_a_finite_half_life() {
        let parsed = parse_nubase2026_table(C12_STABLE_ROW).expect("valid stable row");
        assert_eq!(parsed[0].half_life(), NubaseHalfLife::Stable);
        assert_eq!(
            parsed[0]
                .half_life()
                .decay_constant()
                .unwrap()
                .value_s_inv(),
            0.0
        );
    }

    #[test]
    fn unknown_or_limit_notation_is_preserved_without_numeric_guessing() {
        assert_eq!(parse_half_life("<1.2", "s", ""), NubaseHalfLife::Unparsed);
        assert_eq!(parse_half_life("1.2", "??", ""), NubaseHalfLife::Unparsed);
        assert_eq!(parse_half_life("?", "s", ""), NubaseHalfLife::Unparsed);
    }

    #[test]
    fn supports_yocto_zepto_and_scaled_year_units() {
        let NubaseHalfLife::Finite {
            seconds,
            uncertainty_seconds: Some(uncertainty),
            unit,
            estimated,
            approximate,
        } = parse_half_life("139", "ys", "10")
        else {
            panic!("expected a finite yoctosecond half-life");
        };
        assert!((seconds - 139.0e-24).abs() < 1.0e-34);
        assert!((uncertainty - 10.0e-24).abs() < 1.0e-34);
        assert_eq!(unit, NubaseTimeUnit::Yoctosecond);
        assert!(!estimated);
        assert!(!approximate);
        assert_eq!(
            parse_half_life("1.387", "My", "0.012"),
            NubaseHalfLife::Finite {
                seconds: 1.387 * 1.0e6 * 31_557_600.0,
                uncertainty_seconds: Some(0.012 * 1.0e6 * 31_557_600.0),
                unit: NubaseTimeUnit::ScaledYear { multiplier: 1.0e6 },
                estimated: false,
                approximate: false,
            }
        );
        assert_eq!(
            parse_half_life("49.61", "Gy", "0.08"),
            NubaseHalfLife::Finite {
                seconds: 49.61 * 1.0e9 * 31_557_600.0,
                uncertainty_seconds: Some(0.08 * 1.0e9 * 31_557_600.0),
                unit: NubaseTimeUnit::ScaledYear { multiplier: 1.0e9 },
                estimated: false,
                approximate: false,
            }
        );
    }

    #[test]
    fn preserves_estimated_and_approximate_half_life_qualifiers() {
        assert_eq!(
            parse_half_life("150#", "ys", ""),
            NubaseHalfLife::Finite {
                seconds: 150.0e-24,
                uncertainty_seconds: None,
                unit: NubaseTimeUnit::Yoctosecond,
                estimated: true,
                approximate: false,
            }
        );
        assert_eq!(
            parse_half_life("~200", "ky", ""),
            NubaseHalfLife::Finite {
                seconds: 200.0 * 1.0e3 * 31_557_600.0,
                uncertainty_seconds: None,
                unit: NubaseTimeUnit::ScaledYear { multiplier: 1.0e3 },
                estimated: false,
                approximate: true,
            }
        );
    }

    #[test]
    fn invalid_uncertainty_does_not_erase_a_valid_half_life() {
        assert_eq!(
            parse_half_life("12#", "ms", ">550ns"),
            NubaseHalfLife::Finite {
                seconds: 12.0e-3,
                uncertainty_seconds: None,
                unit: NubaseTimeUnit::Millisecond,
                estimated: true,
                approximate: false,
            }
        );
    }
    #[test]
    fn parses_exact_uncertain_and_unknown_decay_intensities_without_inference() {
        let data = parse_decay_data("B-=100;B-n=16 1;B-2n ?");
        assert_eq!(data.len(), 3);
        assert_eq!(data[0].mode(), "B-");
        assert_eq!(
            data[0].intensity(),
            &NubaseDecayIntensity::Exact {
                percent: 100.0,
                uncertainty_raw: None,
            }
        );
        assert_eq!(
            data[1].intensity(),
            &NubaseDecayIntensity::Exact {
                percent: 16.0,
                uncertainty_raw: Some("1".to_owned()),
            }
        );
        assert_eq!(data[2].intensity(), &NubaseDecayIntensity::Unknown);
    }

    #[test]
    fn parses_approximate_and_limit_qualifiers() {
        let data = parse_decay_data("IT~98.3;B+<1e-6;A>2.0");
        assert_eq!(
            data[0].intensity(),
            &NubaseDecayIntensity::Approximate {
                percent: 98.3,
                uncertainty_raw: None,
            }
        );
        assert_eq!(
            data[1].intensity(),
            &NubaseDecayIntensity::LessThan {
                limit_percent: 1.0e-6,
                uncertainty_raw: None,
            }
        );
        assert_eq!(
            data[2].intensity(),
            &NubaseDecayIntensity::GreaterThan {
                limit_percent: 2.0,
                uncertainty_raw: None,
            }
        );
    }

    #[test]
    fn distinguishes_isotopic_abundance_from_decay_modes() {
        let data = parse_decay_data("IS=99.9855 78;B-=100");
        assert_eq!(data[0].kind(), NubaseDecayDatumKind::IsotopicAbundance);
        assert_eq!(data[1].kind(), NubaseDecayDatumKind::DecayMode);
        assert_eq!(
            data[0].intensity(),
            &NubaseDecayIntensity::Exact {
                percent: 99.9855,
                uncertainty_raw: Some("78".to_owned()),
            }
        );
    }

    #[test]
    fn retains_state_specific_decay_annotation_and_original_token() {
        let data = parse_decay_data("IT=100[gs=0,m=100]");
        assert_eq!(data[0].raw(), "IT=100[gs=0,m=100]");
        assert_eq!(data[0].mode(), "IT");
        assert_eq!(data[0].annotation_raw(), Some("[gs=0,m=100]"));
        assert_eq!(
            data[0].intensity(),
            &NubaseDecayIntensity::Exact {
                percent: 100.0,
                uncertainty_raw: None,
            }
        );
    }

    #[test]
    fn parses_whitespace_unknowns_and_unquantified_modes() {
        let data = parse_decay_data("B- ?;A");
        assert_eq!(data[0].mode(), "B-");
        assert_eq!(data[0].intensity(), &NubaseDecayIntensity::Unknown);
        assert_eq!(data[1].mode(), "A");
        assert_eq!(data[1].intensity(), &NubaseDecayIntensity::Unspecified);
    }
    #[test]
    fn parses_official_nubase2026_very_short_and_geological_half_life_rows() {
        // Verbatim fixed-width examples from the published NUBASE2026 ASCII table.
        let rows = [
            "004 0010   4H      24620        100                                   139     ys 10     2-            91               n=100",
            "040 0190   40K    -33535.50       0.06                                  1.266 Gy 0.004  4-*           15               IS=0.0117 1;B-=89.59 5;EC=10.41 5",
            "128 0520   128Te  -88993.8        0.7                                   2.17  Yy 0.20   0+            15               IS=31.74 8;2B-=100",
        ];
        let entries = parse_nubase2026_table(&rows.join("\n")).expect("official NUBASE rows");
        assert_eq!(entries.len(), 3);

        let NubaseHalfLife::Finite { seconds, unit, .. } = entries[0].half_life() else {
            panic!("expected a finite yoctosecond half-life");
        };
        assert_eq!(unit, NubaseTimeUnit::Yoctosecond);
        assert!((seconds - 139.0e-24).abs() < 1.0e-34);

        let NubaseHalfLife::Finite { seconds, unit, .. } = entries[1].half_life() else {
            panic!("expected a finite gigayear half-life");
        };
        assert_eq!(unit, NubaseTimeUnit::ScaledYear { multiplier: 1.0e9 });
        assert!((seconds - 1.266 * 1.0e9 * 31_557_600.0).abs() < 1.0);

        let NubaseHalfLife::Finite { seconds, unit, .. } = entries[2].half_life() else {
            panic!("expected a finite yottayear half-life");
        };
        assert_eq!(unit, NubaseTimeUnit::ScaledYear { multiplier: 1.0e24 });
        assert!((seconds - 2.17 * 1.0e24 * 31_557_600.0).abs() < 1.0e20);
        assert_eq!(entries[1].decay_data().len(), 3);
        assert_eq!(
            entries[1].decay_data()[0].kind(),
            NubaseDecayDatumKind::IsotopicAbundance
        );
        assert_eq!(entries[1].decay_data()[1].mode(), "B-");
        assert_eq!(entries[1].decay_data()[2].mode(), "EC");
    }

    #[test]
    fn parses_official_nubase2026_limit_and_approximate_branch_syntax() {
        let row = "014 0040   14Be    39830         70                                     4.53  ms 0.27   0+            90               B-=100;B-n=86 6;B-2n=5 2;B-t=0.02 1;B-A<0.004";
        let entries = parse_nubase2026_table(row).expect("official NUBASE branch row");
        assert_eq!(entries.len(), 1);
        let branches = entries[0].decay_data();
        assert_eq!(branches.len(), 5);
        assert_eq!(branches[4].mode(), "B-A");
        assert_eq!(
            branches[4].intensity(),
            &NubaseDecayIntensity::LessThan {
                limit_percent: 0.004,
                uncertainty_raw: None,
            }
        );
    }
    #[test]
    fn preserves_real_nubase_approximate_and_unknown_branch_qualifiers() {
        // NUBASE2026 entries use '~' for approximate intensities and '?' for
        // branches whose intensity is not quantified.
        let data = parse_decay_data("B+~100;B+p=?;p~0;SF ?");
        assert_eq!(data.len(), 4);
        assert_eq!(
            data[0].intensity(),
            &NubaseDecayIntensity::Approximate {
                percent: 100.0,
                uncertainty_raw: None,
            }
        );
        assert_eq!(data[1].intensity(), &NubaseDecayIntensity::Unknown);
        assert_eq!(
            data[2].intensity(),
            &NubaseDecayIntensity::Approximate {
                percent: 0.0,
                uncertainty_raw: None,
            }
        );
        assert_eq!(data[3].mode(), "SF");
        assert_eq!(data[3].intensity(), &NubaseDecayIntensity::Unknown);
    }

    #[test]
    fn preserves_trailing_branch_markers_without_interpreting_them() {
        let data = parse_decay_data("A=3.310e-5#;B+~88.7#;A~7.7e-9#;B+=20#");
        assert_eq!(data.len(), 4);
        assert_eq!(
            data[0].intensity(),
            &NubaseDecayIntensity::NumericWithMarker {
                percent: 3.310e-5,
                qualifier: None,
                marker_raw: "#".to_owned(),
                uncertainty_raw: None,
            }
        );
        assert_eq!(
            data[1].intensity(),
            &NubaseDecayIntensity::NumericWithMarker {
                percent: 88.7,
                qualifier: Some('~'),
                marker_raw: "#".to_owned(),
                uncertainty_raw: None,
            }
        );
        assert_eq!(
            data[2].intensity(),
            &NubaseDecayIntensity::NumericWithMarker {
                percent: 7.7e-9,
                qualifier: Some('~'),
                marker_raw: "#".to_owned(),
                uncertainty_raw: None,
            }
        );
        assert_eq!(
            data[3].intensity(),
            &NubaseDecayIntensity::NumericWithMarker {
                percent: 20.0,
                qualifier: None,
                marker_raw: "#".to_owned(),
                uncertainty_raw: None,
            }
        );
    }

    #[test]
    fn preserves_scientific_notation_and_asymmetric_evaluated_uncertainty_raw() {
        // Syntax occurs in the published table, e.g. e+<5.7e-6 and
        // B+3p=0.029 +38-19. The asymmetric uncertainty is intentionally raw.
        let data = parse_decay_data("e+<5.7e-6;B+3p=0.029 +38-19");
        assert_eq!(
            data[0].intensity(),
            &NubaseDecayIntensity::LessThan {
                limit_percent: 5.7e-6,
                uncertainty_raw: None,
            }
        );
        assert_eq!(
            data[1].intensity(),
            &NubaseDecayIntensity::Exact {
                percent: 0.029,
                uncertainty_raw: Some("+38-19".to_owned()),
            }
        );
    }

    #[test]
    fn preserves_official_state_specific_branch_annotation() {
        // The NUBASE ASCII table includes bracketed state-specific notes such
        // as B-=100[gs=0,m=100].
        let data = parse_decay_data("B-=100[gs=0,m=100]");
        assert_eq!(data.len(), 1);
        assert_eq!(data[0].mode(), "B-");
        assert_eq!(data[0].annotation_raw(), Some("[gs=0,m=100]"));
        assert_eq!(
            data[0].intensity(),
            &NubaseDecayIntensity::Exact {
                percent: 100.0,
                uncertainty_raw: None,
            }
        );
    }
}
