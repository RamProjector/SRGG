//! Typed records for evaluated radioactive-decay branches.
//!
//! This module records nuclear-state identity, complete product lists, branch
//! probabilities, and whether an evaluated scheme is complete. It deliberately
//! does not infer missing branches, renormalize probabilities, or claim that
//! product quantum-number conservation has been validated.

use crate::nuclear::Nuclide;

/// Distinguishes a nuclide's ground state from indexed excited nuclear states.
/// The index is a dataset identity, not an excitation-energy ordering.
#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
pub enum NuclearStateId {
    Ground,
    Isomer { index: u16 },
}

/// Identity of a nuclear state, including its nuclide and state designation.
#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
pub struct NuclearState {
    nuclide: Nuclide,
    state_id: NuclearStateId,
}

impl NuclearState {
    pub const fn new(nuclide: Nuclide, state_id: NuclearStateId) -> Self {
        Self { nuclide, state_id }
    }

    pub const fn nuclide(self) -> Nuclide {
        self.nuclide
    }

    pub const fn state_id(self) -> NuclearStateId {
        self.state_id
    }
}

/// Explicit emitted particle/photon identities for decay-product records.
#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
pub enum DecayParticle {
    Neutron,
    Proton,
    Electron,
    Positron,
    ElectronNeutrino,
    ElectronAntineutrino,
    Gamma,
}

/// One member of a decay branch's complete product set.
#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
pub enum DecayProduct {
    NuclearState(NuclearState),
    Particle(DecayParticle),
}

/// One evaluated decay branch. Products are represented as a set of typed
/// records rather than a daughter-nuclide label alone.
#[derive(Clone, Debug, PartialEq)]
pub struct DecayBranch {
    probability: f64,
    products: Vec<DecayProduct>,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum DecayBranchError {
    InvalidProbability,
    EmptyProducts,
}

/// Whether the listed branch probabilities account for the full decay scheme.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum BranchSchemeCompleteness {
    Complete,
    Incomplete { unaccounted_probability: f64 },
}

/// A decay scheme preserves unaccounted probability instead of silently
/// renormalizing a partial evaluated branch list.
#[derive(Clone, Debug, PartialEq)]
pub struct DecayBranchScheme {
    branches: Vec<DecayBranch>,
    completeness: BranchSchemeCompleteness,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum DecayBranchSchemeError {
    EmptyBranches,
    InvalidUnaccountedProbability,
    ProbabilitySumExceedsOne { listed: f64 },
    ProbabilityTotalMismatch { listed_plus_unaccounted: f64 },
}

/// Absolute tolerance for decimal branch-probability sums.
pub const BRANCH_PROBABILITY_TOLERANCE: f64 = 1.0e-12;

impl DecayBranch {
    pub fn new(probability: f64, products: Vec<DecayProduct>) -> Result<Self, DecayBranchError> {
        if !probability.is_finite() || !(0.0..=1.0).contains(&probability) {
            return Err(DecayBranchError::InvalidProbability);
        }
        if products.is_empty() {
            return Err(DecayBranchError::EmptyProducts);
        }
        Ok(Self {
            probability,
            products,
        })
    }

    pub const fn probability(&self) -> f64 {
        self.probability
    }

    pub fn products(&self) -> &[DecayProduct] {
        &self.products
    }
}

impl DecayBranchScheme {
    pub fn new(
        branches: Vec<DecayBranch>,
        completeness: BranchSchemeCompleteness,
    ) -> Result<Self, DecayBranchSchemeError> {
        if branches.is_empty() {
            return Err(DecayBranchSchemeError::EmptyBranches);
        }

        let listed: f64 = branches.iter().map(DecayBranch::probability).sum();
        if !listed.is_finite() || listed > 1.0 + BRANCH_PROBABILITY_TOLERANCE {
            return Err(DecayBranchSchemeError::ProbabilitySumExceedsOne { listed });
        }

        match completeness {
            BranchSchemeCompleteness::Complete => {
                if (listed - 1.0).abs() > BRANCH_PROBABILITY_TOLERANCE {
                    return Err(DecayBranchSchemeError::ProbabilityTotalMismatch {
                        listed_plus_unaccounted: listed,
                    });
                }
            }
            BranchSchemeCompleteness::Incomplete {
                unaccounted_probability,
            } => {
                if !unaccounted_probability.is_finite()
                    || unaccounted_probability <= 0.0
                    || unaccounted_probability > 1.0
                {
                    return Err(DecayBranchSchemeError::InvalidUnaccountedProbability);
                }
                let total = listed + unaccounted_probability;
                if (total - 1.0).abs() > BRANCH_PROBABILITY_TOLERANCE {
                    return Err(DecayBranchSchemeError::ProbabilityTotalMismatch {
                        listed_plus_unaccounted: total,
                    });
                }
            }
        }

        Ok(Self {
            branches,
            completeness,
        })
    }

    pub fn branches(&self) -> &[DecayBranch] {
        &self.branches
    }

    pub const fn completeness(&self) -> BranchSchemeCompleteness {
        self.completeness
    }

    pub fn listed_probability(&self) -> f64 {
        self.branches.iter().map(DecayBranch::probability).sum()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::nuclear::Nuclide;

    fn state(z: u16, n: u16, state_id: NuclearStateId) -> NuclearState {
        NuclearState::new(Nuclide::new(z, n).expect("valid nuclide"), state_id)
    }

    fn branch(probability: f64, products: Vec<DecayProduct>) -> DecayBranch {
        DecayBranch::new(probability, products).expect("valid branch")
    }

    #[test]
    fn ground_state_and_isomer_are_distinct_identities() {
        let nuclide = Nuclide::new(27, 33).expect("valid nuclide");
        let ground = NuclearState::new(nuclide, NuclearStateId::Ground);
        let isomer = NuclearState::new(nuclide, NuclearStateId::Isomer { index: 1 });
        assert_ne!(ground, isomer);
    }

    #[test]
    fn branch_retains_all_typed_products() {
        let daughter = state(27, 33, NuclearStateId::Ground);
        let products = vec![
            DecayProduct::NuclearState(daughter),
            DecayProduct::Particle(DecayParticle::Electron),
            DecayProduct::Particle(DecayParticle::ElectronAntineutrino),
        ];
        let value = branch(1.0, products.clone());
        assert_eq!(value.products(), products);
    }

    #[test]
    fn accepts_complete_competing_branches_without_renormalizing() {
        let products = vec![DecayProduct::Particle(DecayParticle::Gamma)];
        let scheme = DecayBranchScheme::new(
            vec![branch(0.7, products.clone()), branch(0.3, products)],
            BranchSchemeCompleteness::Complete,
        )
        .expect("complete scheme");
        assert_eq!(scheme.branches().len(), 2);
        assert!((scheme.listed_probability() - 1.0).abs() <= BRANCH_PROBABILITY_TOLERANCE);
    }

    #[test]
    fn incomplete_scheme_requires_explicit_missing_probability() {
        let scheme = DecayBranchScheme::new(
            vec![branch(
                0.8,
                vec![DecayProduct::Particle(DecayParticle::Gamma)],
            )],
            BranchSchemeCompleteness::Incomplete {
                unaccounted_probability: 0.2,
            },
        )
        .expect("explicitly incomplete scheme");
        assert_eq!(
            scheme.completeness(),
            BranchSchemeCompleteness::Incomplete {
                unaccounted_probability: 0.2,
            }
        );
        assert_eq!(scheme.listed_probability(), 0.8);
    }

    #[test]
    fn rejects_incomplete_scheme_disguised_as_complete() {
        let result = DecayBranchScheme::new(
            vec![branch(
                0.8,
                vec![DecayProduct::Particle(DecayParticle::Gamma)],
            )],
            BranchSchemeCompleteness::Complete,
        );
        assert!(matches!(
            result,
            Err(DecayBranchSchemeError::ProbabilityTotalMismatch { .. })
        ));
    }

    #[test]
    fn rejects_inconsistent_missing_probability() {
        let result = DecayBranchScheme::new(
            vec![branch(
                0.8,
                vec![DecayProduct::Particle(DecayParticle::Gamma)],
            )],
            BranchSchemeCompleteness::Incomplete {
                unaccounted_probability: 0.1,
            },
        );
        assert!(matches!(
            result,
            Err(DecayBranchSchemeError::ProbabilityTotalMismatch { .. })
        ));
    }

    #[test]
    fn rejects_invalid_branch_probabilities_and_empty_products() {
        for probability in [-0.1, 1.1, f64::NAN, f64::INFINITY] {
            assert_eq!(
                DecayBranch::new(
                    probability,
                    vec![DecayProduct::Particle(DecayParticle::Gamma)]
                ),
                Err(DecayBranchError::InvalidProbability)
            );
        }
        assert_eq!(
            DecayBranch::new(1.0, vec![]),
            Err(DecayBranchError::EmptyProducts)
        );
    }

    #[test]
    fn rejects_branch_sums_above_one() {
        let result = DecayBranchScheme::new(
            vec![
                branch(0.7, vec![DecayProduct::Particle(DecayParticle::Gamma)]),
                branch(0.4, vec![DecayProduct::Particle(DecayParticle::Neutron)]),
            ],
            BranchSchemeCompleteness::Incomplete {
                unaccounted_probability: 0.0,
            },
        );
        assert!(matches!(
            result,
            Err(DecayBranchSchemeError::ProbabilitySumExceedsOne { .. })
        ));
    }
}
