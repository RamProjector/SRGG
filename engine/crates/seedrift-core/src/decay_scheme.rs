//! Typed records for evaluated radioactive-decay branches.
//!
//! This module records nuclear-state identity, complete product lists, branch
//! probabilities, and whether an evaluated scheme is complete. It deliberately
//! does not infer missing branches, renormalize probabilities, or claim that
//! product quantum-number conservation has been validated.

use crate::nuclear::Nuclide;

/// Distinguishes a nuclide's ground state from indexed excited nuclear states.
/// Indices and raw symbols preserve evaluated-dataset identity; they are not
/// assumed to encode excitation-energy ordering or a universal state class.
#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
pub enum NuclearStateId {
    Ground,
    Isomer { index: u16 },
    Evaluated { index: u16, symbol: Option<char> },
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
    Antineutron,
    Antiproton,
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

/// Exact additive quantum-number totals for the currently modeled products.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct DecayQuantumNumbers {
    pub baryon_number: i64,
    pub electric_charge: i64,
    pub electron_flavor_lepton_number: i64,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum DecayConservationError {
    BaryonNumberNotConserved { parent: i64, products: i64 },
    ElectricChargeNotConserved { parent: i64, products: i64 },
    ElectronFlavorLeptonNumberNotConserved { parent: i64, products: i64 },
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

/// Derives additive baryon number, electric charge (in units of e), and
/// electron-flavor lepton number at the local decay vertex for the supported vocabulary.
/// Nuclear-state contributions use integer Z and A; no atomic-electron
/// bookkeeping is implied.
pub fn decay_product_quantum_numbers(products: &[DecayProduct]) -> DecayQuantumNumbers {
    products.iter().fold(
        DecayQuantumNumbers {
            baryon_number: 0,
            electric_charge: 0,
            electron_flavor_lepton_number: 0,
        },
        |mut totals, product| {
            match product {
                DecayProduct::NuclearState(state) => {
                    let nuclide = state.nuclide();
                    totals.baryon_number += i64::from(nuclide.mass_number());
                    totals.electric_charge += i64::from(nuclide.proton_number());
                }
                DecayProduct::Particle(particle) => match particle {
                    DecayParticle::Neutron => totals.baryon_number += 1,
                    DecayParticle::Proton => {
                        totals.baryon_number += 1;
                        totals.electric_charge += 1;
                    }
                    DecayParticle::Antineutron => totals.baryon_number -= 1,
                    DecayParticle::Antiproton => {
                        totals.baryon_number -= 1;
                        totals.electric_charge -= 1;
                    }
                    DecayParticle::Electron => {
                        totals.electric_charge -= 1;
                        totals.electron_flavor_lepton_number += 1;
                    }
                    DecayParticle::Positron => {
                        totals.electric_charge += 1;
                        totals.electron_flavor_lepton_number -= 1;
                    }
                    DecayParticle::ElectronNeutrino => {
                        totals.electron_flavor_lepton_number += 1;
                    }
                    DecayParticle::ElectronAntineutrino => {
                        totals.electron_flavor_lepton_number -= 1;
                    }
                    DecayParticle::Gamma => {}
                },
            }
            totals
        },
    )
}

impl DecayBranch {
    /// Checks baryon number, electric charge, and electron-flavor lepton
    /// number at the local decay vertex between parent and branch products.
    /// Neutrino flavor oscillation during propagation is outside this check.
    /// This is nuclear charge bookkeeping, not neutral-atom bookkeeping;
    /// electron-capture records need their captured initial electron modeled
    /// explicitly and are not validated by this final-products-only method.
    pub fn validate_conservation(
        &self,
        parent: NuclearState,
    ) -> Result<(), DecayConservationError> {
        let parent_nuclide = parent.nuclide();
        let parent_totals = DecayQuantumNumbers {
            baryon_number: i64::from(parent_nuclide.mass_number()),
            electric_charge: i64::from(parent_nuclide.proton_number()),
            electron_flavor_lepton_number: 0,
        };
        let products = decay_product_quantum_numbers(&self.products);

        if parent_totals.baryon_number != products.baryon_number {
            return Err(DecayConservationError::BaryonNumberNotConserved {
                parent: parent_totals.baryon_number,
                products: products.baryon_number,
            });
        }
        if parent_totals.electric_charge != products.electric_charge {
            return Err(DecayConservationError::ElectricChargeNotConserved {
                parent: parent_totals.electric_charge,
                products: products.electric_charge,
            });
        }
        if parent_totals.electron_flavor_lepton_number != products.electron_flavor_lepton_number {
            return Err(
                DecayConservationError::ElectronFlavorLeptonNumberNotConserved {
                    parent: parent_totals.electron_flavor_lepton_number,
                    products: products.electron_flavor_lepton_number,
                },
            );
        }
        Ok(())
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
    #[test]
    fn beta_minus_decay_conserves_baryon_charge_and_lepton_number() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let value = branch(
            1.0,
            vec![
                DecayProduct::NuclearState(state(28, 32, NuclearStateId::Ground)),
                DecayProduct::Particle(DecayParticle::Electron),
                DecayProduct::Particle(DecayParticle::ElectronAntineutrino),
            ],
        );
        assert_eq!(value.validate_conservation(parent), Ok(()));
    }

    #[test]
    fn beta_plus_decay_conserves_baryon_charge_and_lepton_number() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let value = branch(
            1.0,
            vec![
                DecayProduct::NuclearState(state(26, 34, NuclearStateId::Ground)),
                DecayProduct::Particle(DecayParticle::Positron),
                DecayProduct::Particle(DecayParticle::ElectronNeutrino),
            ],
        );
        assert_eq!(value.validate_conservation(parent), Ok(()));
    }

    #[test]
    fn gamma_transition_between_isomer_and_ground_state_conserves_totals() {
        let parent = state(27, 33, NuclearStateId::Isomer { index: 1 });
        let value = branch(
            1.0,
            vec![
                DecayProduct::NuclearState(state(27, 33, NuclearStateId::Ground)),
                DecayProduct::Particle(DecayParticle::Gamma),
            ],
        );
        assert_eq!(value.validate_conservation(parent), Ok(()));
    }

    #[test]
    fn neutron_emission_conserves_baryon_number_and_charge() {
        let parent = state(27, 34, NuclearStateId::Ground);
        let value = branch(
            1.0,
            vec![
                DecayProduct::NuclearState(state(27, 33, NuclearStateId::Ground)),
                DecayProduct::Particle(DecayParticle::Neutron),
            ],
        );
        assert_eq!(value.validate_conservation(parent), Ok(()));
    }

    #[test]
    fn rejects_baryon_number_violation_in_decay_products() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let value = branch(
            1.0,
            vec![DecayProduct::NuclearState(state(
                28,
                33,
                NuclearStateId::Ground,
            ))],
        );
        assert_eq!(
            value.validate_conservation(parent),
            Err(DecayConservationError::BaryonNumberNotConserved {
                parent: 60,
                products: 61,
            })
        );
    }

    #[test]
    fn rejects_electric_charge_violation_in_decay_products() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let value = branch(
            1.0,
            vec![DecayProduct::NuclearState(state(
                28,
                32,
                NuclearStateId::Ground,
            ))],
        );
        assert_eq!(
            value.validate_conservation(parent),
            Err(DecayConservationError::ElectricChargeNotConserved {
                parent: 27,
                products: 28,
            })
        );
    }

    #[test]
    fn rejects_lepton_number_violation_in_decay_products() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let value = branch(
            1.0,
            vec![
                DecayProduct::NuclearState(state(28, 32, NuclearStateId::Ground)),
                DecayProduct::Particle(DecayParticle::Electron),
            ],
        );
        assert_eq!(
            value.validate_conservation(parent),
            Err(
                DecayConservationError::ElectronFlavorLeptonNumberNotConserved {
                    parent: 0,
                    products: 1,
                }
            )
        );
    }
}
