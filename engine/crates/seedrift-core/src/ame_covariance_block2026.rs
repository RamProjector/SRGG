//! Selected, symmetric covariance blocks from the official AME2026 archive.
//!
//! The source stores one lower-triangle orientation in nu^2, where
//! nu = 1e-9 u. This API assembles only the requested block, preserves signed
//! off-diagonal values, and refuses incomplete or duplicated selected pairs.

use crate::ame_covariance2026::{
    parse_ame2026_covariance_line, Ame2026CovarianceCode, Ame2026CovarianceEntry,
    Ame2026CovarianceParseError,
};
use crate::mass::MassCovariance3;
use std::collections::{BTreeMap, BTreeSet};
use std::io::BufRead;

#[derive(Clone, Debug, Eq, PartialEq)]
pub enum Ame2026CovarianceBlockError {
    EmptySelection,
    DuplicateSelectedCode { code: u32 },
    DuplicateCovariancePair { first: u32, second: u32 },
    MissingCovariancePair { first: u32, second: u32 },
    InvalidCovarianceValue { first: u32, second: u32 },
    MissingSelectedCode { code: u32 },
    InvalidThreeMassSelection,
}

#[derive(Debug)]
pub enum Ame2026CovarianceBlockReadError {
    Io(std::io::Error),
    Parse(Ame2026CovarianceParseError),
    Block(Ame2026CovarianceBlockError),
}

#[derive(Clone, Debug, PartialEq)]
pub struct Ame2026CovarianceBlock {
    codes: Vec<Ame2026CovarianceCode>,
    covariance_nu2: Vec<Vec<f64>>,
    source_line_numbers: Vec<Vec<usize>>,
}

impl Ame2026CovarianceBlock {
    /// Scans a covariance source once while retaining only records needed for
    /// the requested block. Memory use is proportional to the selected block,
    /// not the full AME2026 archive.
    pub fn from_reader<R: BufRead>(
        selected_codes: &[Ame2026CovarianceCode],
        reader: R,
    ) -> Result<Self, Ame2026CovarianceBlockReadError> {
        if selected_codes.is_empty() {
            return Err(Ame2026CovarianceBlockReadError::Block(
                Ame2026CovarianceBlockError::EmptySelection,
            ));
        }

        let mut selected = BTreeSet::new();
        for code in selected_codes {
            if !selected.insert(code.raw()) {
                return Err(Ame2026CovarianceBlockReadError::Block(
                    Ame2026CovarianceBlockError::DuplicateSelectedCode { code: code.raw() },
                ));
            }
        }

        let mut entries = Vec::with_capacity(selected_codes.len() * (selected_codes.len() + 1) / 2);
        for (index, line) in reader.lines().enumerate() {
            let line = line.map_err(Ame2026CovarianceBlockReadError::Io)?;
            let line_number = index + 1;
            if let Some(entry) = parse_ame2026_covariance_line(&line, line_number)
                .map_err(Ame2026CovarianceBlockReadError::Parse)?
            {
                let first = entry.first().raw();
                let second = entry.second().raw();
                if selected.contains(&first) && selected.contains(&second) {
                    entries.push(entry);
                }
            }
        }

        Self::from_entries(selected_codes, entries).map_err(Ame2026CovarianceBlockReadError::Block)
    }

    /// Builds a complete symmetric block in the exact order of selected_codes.
    ///
    /// Entries outside the requested block are ignored. Every diagonal and
    /// off-diagonal pair inside the block must occur exactly once. Input entries
    /// are expected to have been parsed by the AME2026 line parser.
    pub fn from_entries<I>(
        selected_codes: &[Ame2026CovarianceCode],
        entries: I,
    ) -> Result<Self, Ame2026CovarianceBlockError>
    where
        I: IntoIterator<Item = Ame2026CovarianceEntry>,
    {
        if selected_codes.is_empty() {
            return Err(Ame2026CovarianceBlockError::EmptySelection);
        }

        let mut selected = BTreeSet::new();
        for code in selected_codes {
            if !selected.insert(code.raw()) {
                return Err(Ame2026CovarianceBlockError::DuplicateSelectedCode {
                    code: code.raw(),
                });
            }
        }

        let mut selected_pairs = BTreeMap::new();
        for entry in entries {
            let first = entry.first().raw();
            let second = entry.second().raw();
            if !selected.contains(&first) || !selected.contains(&second) {
                continue;
            }
            let key = (first.max(second), first.min(second));
            let value = entry.covariance_nu2();
            if !value.is_finite() || (first == second && value < 0.0) {
                return Err(Ame2026CovarianceBlockError::InvalidCovarianceValue { first, second });
            }
            if selected_pairs
                .insert(key, (value, entry.source_line_number()))
                .is_some()
            {
                return Err(Ame2026CovarianceBlockError::DuplicateCovariancePair {
                    first: key.0,
                    second: key.1,
                });
            }
        }

        let mut matrix = vec![vec![0.0; selected_codes.len()]; selected_codes.len()];
        let mut line_numbers = vec![vec![0; selected_codes.len()]; selected_codes.len()];
        for i in 0..selected_codes.len() {
            for j in 0..=i {
                let first = selected_codes[i].raw();
                let second = selected_codes[j].raw();
                let key = (first.max(second), first.min(second));
                let (value, line_number) = selected_pairs.get(&key).copied().ok_or(
                    Ame2026CovarianceBlockError::MissingCovariancePair {
                        first: key.0,
                        second: key.1,
                    },
                )?;
                matrix[i][j] = value;
                matrix[j][i] = value;
                line_numbers[i][j] = line_number;
                line_numbers[j][i] = line_number;
            }
        }

        Ok(Self {
            codes: selected_codes.to_vec(),
            covariance_nu2: matrix,
            source_line_numbers: line_numbers,
        })
    }

    pub fn codes(&self) -> &[Ame2026CovarianceCode] {
        &self.codes
    }

    /// Returns a covariance in the source's nano-amu-squared unit (nu^2).
    pub fn covariance_nu2(&self, row: usize, column: usize) -> Option<f64> {
        self.covariance_nu2
            .get(row)
            .and_then(|values| values.get(column))
            .copied()
    }

    /// Returns a covariance converted to unified atomic mass unit squared (u^2).
    pub fn covariance_u2(&self, row: usize, column: usize) -> Option<f64> {
        self.covariance_nu2(row, column)
            .map(|value| value * 1.0e-18)
    }

    pub fn dimension(&self) -> usize {
        self.codes.len()
    }

    /// Returns the original AME2026 physical line for this covariance element.
    /// Both symmetric positions report the same source line.
    pub fn source_line_number(&self, row: usize, column: usize) -> Option<usize> {
        self.source_line_numbers
            .get(row)
            .and_then(|values| values.get(column))
            .copied()
    }

    /// Maps this block into the mass-calculation input order without assuming
    /// independence. The requested codes must be present in the block.
    pub fn mass_covariance3(
        &self,
        first: Ame2026CovarianceCode,
        second: Ame2026CovarianceCode,
        third: Ame2026CovarianceCode,
    ) -> Result<MassCovariance3, Ame2026CovarianceBlockError> {
        let requested = [first, second, third];
        let mut indices = [0usize; 3];
        for (slot, code) in requested.iter().enumerate() {
            indices[slot] = self
                .codes
                .iter()
                .position(|candidate| candidate == code)
                .ok_or(Ame2026CovarianceBlockError::MissingSelectedCode { code: code.raw() })?;
        }
        if indices[0] == indices[1] || indices[0] == indices[2] || indices[1] == indices[2] {
            return Err(Ame2026CovarianceBlockError::InvalidThreeMassSelection);
        }
        let c01 = self
            .covariance_u2(indices[0], indices[1])
            .expect("validated block index");
        let c02 = self
            .covariance_u2(indices[0], indices[2])
            .expect("validated block index");
        let c12 = self
            .covariance_u2(indices[1], indices[2])
            .expect("validated block index");
        MassCovariance3::new(c01, c02, c12)
            .map_err(|_| Ame2026CovarianceBlockError::InvalidThreeMassSelection)
    }

    /// Returns the complete matrix in u^2, preserving signed off-diagonal terms.
    pub fn as_matrix_u2(&self) -> Vec<Vec<f64>> {
        self.covariance_nu2
            .iter()
            .map(|row| row.iter().map(|value| value * 1.0e-18).collect())
            .collect()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ame_covariance2026::parse_ame2026_covariance_line;

    fn entry(first: u32, second: u32, value: f64, line: usize) -> Ame2026CovarianceEntry {
        let text = format!("{first} {second} {value}");
        parse_ame2026_covariance_line(&text, line)
            .expect("valid covariance syntax")
            .expect("covariance record")
    }

    #[test]
    fn reader_extracts_only_selected_records_and_keeps_source_lines() {
        let codes = [
            Ame2026CovarianceCode::from_raw(30020).unwrap(),
            Ame2026CovarianceCode::from_raw(30010).unwrap(),
        ];
        let source = concat!(
            "AME covariance header\n",
            "30020 30020 0.7\n",
            "40020 40020 9.9\n",
            "30020 30010 -0.2\n",
            "30010 30010 0.6\n",
        );
        let block =
            Ame2026CovarianceBlock::from_reader(&codes, std::io::Cursor::new(source)).unwrap();

        assert_eq!(block.dimension(), 2);
        assert_eq!(block.source_line_number(0, 1), Some(4));
        assert_eq!(block.covariance_nu2(0, 1), Some(-0.2));
    }

    #[test]
    fn assembles_symmetric_block_and_preserves_negative_covariance() {
        let codes = [
            Ame2026CovarianceCode::from_raw(30020).unwrap(),
            Ame2026CovarianceCode::from_raw(30010).unwrap(),
        ];
        let block = Ame2026CovarianceBlock::from_entries(
            &codes,
            [
                entry(30020, 30020, 0.00069260708, 1),
                entry(30020, 30010, -0.0001, 2),
                entry(30010, 30010, 0.00055600220, 3),
            ],
        )
        .unwrap();

        assert_eq!(block.dimension(), 2);
        assert_eq!(block.codes(), &codes);
        assert_eq!(block.covariance_nu2(0, 1), Some(-0.0001));
        assert_eq!(block.covariance_nu2(1, 0), Some(-0.0001));
        assert!((block.covariance_u2(0, 1).unwrap() + 1.0e-22).abs() < 1.0e-37);
        assert!((block.covariance_u2(0, 0).unwrap() - 6.9260708e-22).abs() < 1.0e-36);
        assert_eq!(block.as_matrix_u2()[0][1], block.as_matrix_u2()[1][0]);
        assert_eq!(block.source_line_number(0, 1), Some(2));
        assert_eq!(block.source_line_number(1, 0), Some(2));
    }

    #[test]
    fn maps_selected_covariance_to_mass_calculation_order() {
        let codes = [
            Ame2026CovarianceCode::from_raw(30020).unwrap(),
            Ame2026CovarianceCode::from_raw(30010).unwrap(),
            Ame2026CovarianceCode::from_raw(10000).unwrap(),
        ];
        let block = Ame2026CovarianceBlock::from_entries(
            &codes,
            [
                entry(30020, 30020, 0.7, 1),
                entry(30020, 30010, 0.4, 2),
                entry(30020, 10000, -0.2, 3),
                entry(30010, 30010, 0.6, 4),
                entry(30010, 10000, 0.1, 5),
                entry(10000, 10000, 0.5, 6),
            ],
        )
        .unwrap();

        let mapped = block
            .mass_covariance3(codes[2], codes[0], codes[1])
            .unwrap();
        assert!((mapped.first_second_u2() + 2.0e-19).abs() < 1.0e-34);
        assert!((mapped.first_third_u2() - 1.0e-19).abs() < 1.0e-34);
        assert!((mapped.second_third_u2() - 4.0e-19).abs() < 1.0e-34);
    }

    #[test]
    fn mass_mapping_rejects_missing_or_repeated_requested_codes() {
        let codes = [
            Ame2026CovarianceCode::from_raw(30020).unwrap(),
            Ame2026CovarianceCode::from_raw(30010).unwrap(),
            Ame2026CovarianceCode::from_raw(10000).unwrap(),
        ];
        let block = Ame2026CovarianceBlock::from_entries(
            &codes,
            [
                entry(30020, 30020, 0.7, 1),
                entry(30020, 30010, 0.4, 2),
                entry(30020, 10000, -0.2, 3),
                entry(30010, 30010, 0.6, 4),
                entry(30010, 10000, 0.1, 5),
                entry(10000, 10000, 0.5, 6),
            ],
        )
        .unwrap();

        let absent = Ame2026CovarianceCode::from_raw(20010).unwrap();
        assert_eq!(
            block.mass_covariance3(codes[0], codes[1], absent),
            Err(Ame2026CovarianceBlockError::MissingSelectedCode { code: 20010 })
        );
        assert_eq!(
            block.mass_covariance3(codes[0], codes[0], codes[2]),
            Err(Ame2026CovarianceBlockError::InvalidThreeMassSelection)
        );
    }

    #[test]
    fn ignores_unselected_records_but_requires_every_selected_pair() {
        let codes = [
            Ame2026CovarianceCode::from_raw(30020).unwrap(),
            Ame2026CovarianceCode::from_raw(30010).unwrap(),
        ];
        let result = Ame2026CovarianceBlock::from_entries(
            &codes,
            [
                entry(30020, 30020, 0.1, 1),
                entry(30010, 30010, 0.2, 2),
                entry(40020, 40020, 0.3, 3),
            ],
        );
        assert_eq!(
            result,
            Err(Ame2026CovarianceBlockError::MissingCovariancePair {
                first: 30020,
                second: 30010,
            })
        );
    }

    #[test]
    fn rejects_empty_and_duplicate_selections() {
        assert_eq!(
            Ame2026CovarianceBlock::from_entries(&[], []),
            Err(Ame2026CovarianceBlockError::EmptySelection)
        );
        let code = Ame2026CovarianceCode::from_raw(30020).unwrap();
        assert_eq!(
            Ame2026CovarianceBlock::from_entries(&[code, code], []),
            Err(Ame2026CovarianceBlockError::DuplicateSelectedCode { code: 30020 })
        );
    }

    #[test]
    fn rejects_duplicate_selected_covariance_pairs() {
        let code = Ame2026CovarianceCode::from_raw(30020).unwrap();
        assert_eq!(
            Ame2026CovarianceBlock::from_entries(
                &[code],
                [entry(30020, 30020, 0.1, 1), entry(30020, 30020, 0.1, 2)],
            ),
            Err(Ame2026CovarianceBlockError::DuplicateCovariancePair {
                first: 30020,
                second: 30020,
            })
        );
    }
}
