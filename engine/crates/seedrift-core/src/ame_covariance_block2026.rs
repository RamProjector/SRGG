//! Selected, symmetric covariance blocks from the official AME2026 archive.
//!
//! The source stores one lower-triangle orientation in nu^2, where
//! nu = 1e-9 u. This API assembles only the requested block, preserves signed
//! off-diagonal values, and refuses incomplete or duplicated selected pairs.

use crate::ame_covariance2026::{Ame2026CovarianceCode, Ame2026CovarianceEntry};
use std::collections::{BTreeMap, BTreeSet};

#[derive(Clone, Debug, Eq, PartialEq)]
pub enum Ame2026CovarianceBlockError {
    EmptySelection,
    DuplicateSelectedCode { code: u32 },
    DuplicateCovariancePair { first: u32, second: u32 },
    MissingCovariancePair { first: u32, second: u32 },
    InvalidCovarianceValue { first: u32, second: u32 },
}

#[derive(Clone, Debug, PartialEq)]
pub struct Ame2026CovarianceBlock {
    codes: Vec<Ame2026CovarianceCode>,
    covariance_nu2: Vec<Vec<f64>>,
}

impl Ame2026CovarianceBlock {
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
                return Err(Ame2026CovarianceBlockError::InvalidCovarianceValue {
                    first,
                    second,
                });
            }
            if selected_pairs.insert(key, value).is_some() {
                return Err(Ame2026CovarianceBlockError::DuplicateCovariancePair {
                    first: key.0,
                    second: key.1,
                });
            }
        }

        let mut matrix = vec![vec![0.0; selected_codes.len()]; selected_codes.len()];
        for i in 0..selected_codes.len() {
            for j in 0..=i {
                let first = selected_codes[i].raw();
                let second = selected_codes[j].raw();
                let key = (first.max(second), first.min(second));
                let value = selected_pairs.get(&key).copied().ok_or(
                    Ame2026CovarianceBlockError::MissingCovariancePair {
                        first: key.0,
                        second: key.1,
                    },
                )?;
                matrix[i][j] = value;
                matrix[j][i] = value;
            }
        }

        Ok(Self {
            codes: selected_codes.to_vec(),
            covariance_nu2: matrix,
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
        self.covariance_nu2(row, column).map(|value| value * 1.0e-18)
    }

    pub fn dimension(&self) -> usize {
        self.codes.len()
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
        assert_eq!(block.covariance_u2(0, 1), Some(-1.0e-22));
        assert_eq!(block.covariance_u2(0, 0), Some(6.9260708e-22));
        assert_eq!(block.as_matrix_u2()[0][1], block.as_matrix_u2()[1][0]);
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
