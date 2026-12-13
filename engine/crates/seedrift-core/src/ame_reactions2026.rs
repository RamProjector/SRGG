//! Fixed-width AME2026 reaction/separation-energy table parser.
//!
//! Parses the published rct1.mas26 and rct2.mas26 linear-combination tables.
//! The values are in keV. A trailing '#' marks an estimated value; '*' means
//! the value is not calculable. Neither state is coerced to zero.

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Ame2026ReactionTable {
    Table1,
    Table2,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Ame2026ReactionValueStatus {
    Evaluated,
    ExtrapolatedEstimate,
    Unavailable,
    /// Blank source field; kept distinct from the explicit '*' marker.
    Unspecified,
    /// An unclassified literal marker; raw source text is preserved.
    OtherMarker,
}

#[derive(Clone, Debug, PartialEq)]
pub struct Ame2026ReactionValue {
    value_kev: Option<f64>,
    uncertainty_kev: Option<f64>,
    status: Ame2026ReactionValueStatus,
    raw_value: String,
    raw_uncertainty: String,
}

impl Ame2026ReactionValue {
    pub const fn value_kev(&self) -> Option<f64> {
        self.value_kev
    }

    pub const fn uncertainty_kev(&self) -> Option<f64> {
        self.uncertainty_kev
    }

    pub const fn status(&self) -> Ame2026ReactionValueStatus {
        self.status
    }

    pub fn raw_value(&self) -> &str {
        &self.raw_value
    }

    pub fn raw_uncertainty(&self) -> &str {
        &self.raw_uncertainty
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct Ame2026ReactionEntry {
    mass_number: u16,
    proton_number: u16,
    element_symbol: String,
    table: Ame2026ReactionTable,
    values: [Ame2026ReactionValue; 6],
    source_line_number: usize,
}

impl Ame2026ReactionEntry {
    pub const fn mass_number(&self) -> u16 {
        self.mass_number
    }

    pub const fn proton_number(&self) -> u16 {
        self.proton_number
    }

    pub fn element_symbol(&self) -> &str {
        &self.element_symbol
    }

    pub const fn table(&self) -> Ame2026ReactionTable {
        self.table
    }

    /// Table 1: S(2n), S(2p), Q(alpha), Q(2beta-), Q(epsilon-p), Q(beta-n).
    /// Table 2: S(n), S(p), Q(4beta-), Q(d,alpha), Q(p,alpha), Q(n,alpha).
    pub const fn values(&self) -> &[Ame2026ReactionValue; 6] {
        &self.values
    }

    pub const fn source_line_number(&self) -> usize {
        self.source_line_number
    }
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub enum Ame2026ReactionParseError {
    InvalidIdentity {
        line_number: usize,
        raw_line: String,
    },
    InvalidReactionValue {
        line_number: usize,
        column: usize,
        raw: String,
        raw_line: String,
    },
    InvalidReactionUncertainty {
        line_number: usize,
        column: usize,
        raw: String,
        raw_line: String,
    },
}

/// Parses an official AME2026 rct1/rct2 fixed-width table.
/// Header and page-control lines are skipped; malformed data-like identities
/// and malformed numeric fields are errors rather than silently dropped rows.
pub fn parse_ame2026_reaction_table(
    input: &str,
    table: Ame2026ReactionTable,
) -> Result<Vec<Ame2026ReactionEntry>, Ame2026ReactionParseError> {
    let mut entries = Vec::new();

    for (line_index, line) in input.lines().enumerate() {
        let line_number = line_index + 1;
        let tokens: Vec<&str> = line.split_whitespace().collect();
        let control_offset = usize::from(line.starts_with('0') || line.starts_with('1'));
        if tokens.len() < control_offset + 3 {
            continue;
        }

        let mass_field = tokens[control_offset];
        let element_field = tokens[control_offset + 1];
        let proton_field = tokens[control_offset + 2];
        if element_field.len() > 3
            || !element_field
                .chars()
                .all(|character| character.is_ascii_alphabetic())
        {
            continue;
        }
        let identity = (
            mass_field.parse::<u16>(),
            proton_field.parse::<u16>(),
            !element_field.is_empty(),
        );
        let (mass_number, proton_number) = match identity {
            (Ok(a), Ok(z), true) => (a, z),
            (Err(_), Err(_), _) => continue,
            _ => {
                return Err(Ame2026ReactionParseError::InvalidIdentity {
                    line_number,
                    raw_line: line.to_owned(),
                })
            }
        };
        if mass_number < proton_number || element_field.len() > 3 {
            return Err(Ame2026ReactionParseError::InvalidIdentity {
                line_number,
                raw_line: line.to_owned(),
            });
        }

        let mut data = tokens.into_iter().skip(control_offset + 3);
        let mut values = Vec::with_capacity(6);
        for column in 0..6 {
            let Some(value_raw) = data.next() else {
                values.push(Ame2026ReactionValue {
                    value_kev: None,
                    uncertainty_kev: None,
                    status: Ame2026ReactionValueStatus::Unspecified,
                    raw_value: String::new(),
                    raw_uncertainty: String::new(),
                });
                continue;
            };

            if value_raw == "*" {
                values.push(Ame2026ReactionValue {
                    value_kev: None,
                    uncertainty_kev: None,
                    status: Ame2026ReactionValueStatus::Unavailable,
                    raw_value: value_raw.to_owned(),
                    raw_uncertainty: String::new(),
                });
                continue;
            }
            if value_raw == "-" {
                values.push(Ame2026ReactionValue {
                    value_kev: None,
                    uncertainty_kev: None,
                    status: Ame2026ReactionValueStatus::OtherMarker,
                    raw_value: value_raw.to_owned(),
                    raw_uncertainty: String::new(),
                });
                continue;
            }

            let (value_kev, value_estimated) = parse_reaction_number(value_raw).ok_or(
                Ame2026ReactionParseError::InvalidReactionValue {
                    line_number,
                    column: column + 1,
                    raw: value_raw.to_owned(),
                    raw_line: line.to_owned(),
                },
            )?;
            let uncertainty_raw = data.next().unwrap_or("");
            let (uncertainty_kev, uncertainty_estimated, other_uncertainty_marker) =
                match uncertainty_raw {
                    "" | "*" => (None, false, false),
                    "-" => (None, false, true),
                    raw => {
                        let (value, estimated) = parse_reaction_number(raw).ok_or(
                            Ame2026ReactionParseError::InvalidReactionUncertainty {
                                line_number,
                                column: column + 1,
                                raw: raw.to_owned(),
                                raw_line: line.to_owned(),
                            },
                        )?;
                        (value, estimated, false)
                    }
                };

            let status = if other_uncertainty_marker {
                Ame2026ReactionValueStatus::OtherMarker
            } else if value_estimated || uncertainty_estimated {
                Ame2026ReactionValueStatus::ExtrapolatedEstimate
            } else {
                Ame2026ReactionValueStatus::Evaluated
            };
            values.push(Ame2026ReactionValue {
                value_kev,
                uncertainty_kev,
                status,
                raw_value: value_raw.to_owned(),
                raw_uncertainty: uncertainty_raw.to_owned(),
            });
        }

        let values: [Ame2026ReactionValue; 6] = values
            .try_into()
            .expect("exactly six AME2026 reaction columns are parsed");
        entries.push(Ame2026ReactionEntry {
            mass_number,
            proton_number,
            element_symbol: element_field.to_owned(),
            table,
            values,
            source_line_number: line_number,
        });
    }

    Ok(entries)
}

fn parse_reaction_number(raw: &str) -> Option<(Option<f64>, bool)> {
    if raw == "*" {
        return Some((None, false));
    }
    if raw.is_empty() || raw.contains('*') {
        return None;
    }
    let estimated = raw.contains('#');
    let normalized = raw.replace('#', "");
    let value = normalized.parse::<f64>().ok()?;
    value.is_finite().then_some((Some(value), estimated))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn table_row(a: u16, symbol: &str, z: u16, fields: [(&str, &str); 6]) -> String {
        let mut row = format!("0{a:>3} {symbol:<3}{z:>3} ");
        for (value, uncertainty) in fields {
            row.push_str(&format!("{value:>12}{uncertainty:>10}"));
        }
        row
    }

    #[test]
    fn parses_official_table_two_deuterium_separation_values() {
        // AME2026 rct2, 2H: S(n)=S(p)=2224.57 keV.
        let row = table_row(
            2,
            "H",
            1,
            [
                ("2224.57", "0.00"),
                ("2224.57", "0.00"),
                ("*", ""),
                ("23846.53", "0.00"),
                ("*", ""),
                ("*", ""),
            ],
        );
        let parsed = parse_ame2026_reaction_table(&row, Ame2026ReactionTable::Table2)
            .expect("valid official-format row");
        assert_eq!(parsed.len(), 1);
        assert_eq!(parsed[0].mass_number(), 2);
        assert_eq!(parsed[0].proton_number(), 1);
        assert_eq!(parsed[0].values()[0].value_kev(), Some(2224.57));
        assert_eq!(parsed[0].values()[1].value_kev(), Some(2224.57));
        assert_eq!(
            parsed[0].values()[2].status(),
            Ame2026ReactionValueStatus::Unavailable
        );
        assert_eq!(parsed[0].values()[0].uncertainty_kev(), Some(0.0));
    }

    #[test]
    fn parses_helium_four_alpha_q_zero_from_official_table_one_convention() {
        // AME2026 rct1 lists Q(alpha)=0.0 keV for the helium-4 reference row.
        let row = table_row(
            4,
            "He",
            2,
            [
                ("*", ""),
                ("*", ""),
                ("0.0", "0.0"),
                ("*", ""),
                ("*", ""),
                ("-34313#", "2000#"),
            ],
        );
        let parsed =
            parse_ame2026_reaction_table(&row, Ame2026ReactionTable::Table1).expect("valid row");
        assert_eq!(parsed[0].values()[2].value_kev(), Some(0.0));
        assert_eq!(
            parsed[0].values()[2].status(),
            Ame2026ReactionValueStatus::Evaluated
        );
    }

    #[test]
    fn parses_helium_four_neutron_and_proton_separation_benchmarks() {
        // AME2026 rct2, 4He: S(n)=20577.62 keV, S(p)=19813.87 keV.
        let row = table_row(
            4,
            "He",
            2,
            [
                ("20577.62", "0.00"),
                ("19813.87", "0.00"),
                ("*", ""),
                ("0.0", "0.0"),
                ("0.0", "0.0"),
                ("0.0", "0.0"),
            ],
        );
        let parsed =
            parse_ame2026_reaction_table(&row, Ame2026ReactionTable::Table2).expect("valid row");
        assert_eq!(parsed[0].values()[0].value_kev(), Some(20577.62));
        assert_eq!(parsed[0].values()[1].value_kev(), Some(19813.87));
    }

    #[test]
    fn preserves_estimated_marker_and_does_not_confuse_it_with_decimal() {
        let row = table_row(
            5,
            "He",
            2,
            [
                ("-25907#", "2003#"),
                ("*", ""),
                ("735.00", "20.00"),
                ("*", ""),
                ("*", ""),
                ("*", ""),
            ],
        );
        let parsed = parse_ame2026_reaction_table(&row, Ame2026ReactionTable::Table1)
            .expect("estimated values are valid");
        let value = &parsed[0].values()[0];
        assert_eq!(value.value_kev(), Some(-25907.0));
        assert_eq!(value.uncertainty_kev(), Some(2003.0));
        assert_eq!(
            value.status(),
            Ame2026ReactionValueStatus::ExtrapolatedEstimate
        );
        assert_eq!(value.raw_value(), "-25907#");
        assert_eq!(value.raw_uncertainty(), "2003#");
    }

    #[test]
    fn preserves_blank_and_star_fields_as_different_states() {
        let row = table_row(
            2,
            "H",
            1,
            [
                ("*", ""),
                ("2224.57", "0.00"),
                ("*", ""),
                ("*", ""),
                ("*", ""),
                ("", ""),
            ],
        );
        let parsed = parse_ame2026_reaction_table(&row, Ame2026ReactionTable::Table2)
            .expect("trailing blank fields remain explicit states");
        assert_eq!(
            parsed[0].values()[0].status(),
            Ame2026ReactionValueStatus::Unavailable
        );
        assert_eq!(parsed[0].values()[1].value_kev(), Some(2224.57));
        assert_eq!(parsed[0].values()[1].uncertainty_kev(), Some(0.0));
        assert_eq!(
            parsed[0].values()[5].status(),
            Ame2026ReactionValueStatus::Unspecified
        );
    }

    #[test]
    fn preserves_unclassified_dash_marker_without_assigning_meaning() {
        let row = table_row(
            4,
            "Li",
            3,
            [
                ("*", ""),
                ("2390.48", "212.13"),
                ("-", ""),
                ("*", ""),
                ("3084.41", "212.13"),
                ("*", ""),
            ],
        );
        let parsed = parse_ame2026_reaction_table(&row, Ame2026ReactionTable::Table1)
            .expect("unclassified dash marker is preserved");
        assert_eq!(
            parsed[0].values()[2].status(),
            Ame2026ReactionValueStatus::OtherMarker
        );
        assert_eq!(parsed[0].values()[2].raw_value(), "-");
        assert_eq!(parsed[0].values()[2].value_kev(), None);
    }

    #[test]
    fn rejects_malformed_numeric_values_in_data_rows() {
        let row = table_row(
            2,
            "H",
            1,
            [
                ("not-a-number", "0.00"),
                ("2224.57", "0.00"),
                ("*", ""),
                ("*", ""),
                ("*", ""),
                ("*", ""),
            ],
        );
        assert_eq!(
            parse_ame2026_reaction_table(&row, Ame2026ReactionTable::Table2),
            Err(Ame2026ReactionParseError::InvalidReactionValue {
                line_number: 1,
                column: 1,
                raw: "not-a-number".to_owned(),
                raw_line: row.clone()
            })
        );
    }

    #[test]
    fn distinguishes_unavailable_value_from_zero_energy() {
        let row = table_row(
            4,
            "He",
            2,
            [
                ("*", ""),
                ("*", ""),
                ("0.0", "0.0"),
                ("*", ""),
                ("*", ""),
                ("*", ""),
            ],
        );
        let parsed =
            parse_ame2026_reaction_table(&row, Ame2026ReactionTable::Table1).expect("valid row");
        assert_eq!(parsed[0].values()[0].value_kev(), None);
        assert_eq!(parsed[0].values()[2].value_kev(), Some(0.0));
        assert_eq!(
            parsed[0].values()[2].status(),
            Ame2026ReactionValueStatus::Evaluated
        );
    }
}
