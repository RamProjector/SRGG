//! Constant-rate, expected-population decay-network assembly.
//!
//! The generator uses the column-vector convention:
//! dN/dt = A N, where A[row daughter][column parent].
//! This module assembles and evaluates the linear operator; it does not yet
//! integrate the ODE or provide a stiff time-stepper.

use std::collections::HashMap;

use crate::decay_scheme::{
    BranchSchemeCompleteness, DecayBranchScheme, DecayConservationError, DecayProduct,
    NuclearState,
};

/// One tracked nuclear state and its constant total decay rate in s^-1.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct DecayNetworkNode {
    state: NuclearState,
    decay_constant_s_inv: f64,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum DecayNetworkNodeError {
    InvalidDecayConstant,
}

/// Errors while assembling or evaluating a decay-network generator.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum DecayNetworkError {
    EmptyNodes,
    InvalidDecayConstant { node_index: usize },
    DuplicateState { node_index: usize },
    UnknownParentState,
    DuplicateParentScheme { parent_index: usize },
    MissingScheme { parent_index: usize },
    SchemeForStableNode { parent_index: usize },
    BranchConservation {
        parent_index: usize,
        branch_index: usize,
        source: DecayConservationError,
    },
    BranchHasNoTrackedDaughter {
        parent_index: usize,
        branch_index: usize,
    },
    UnknownDaughterState {
        parent_index: usize,
        branch_index: usize,
    },
    PopulationCountMismatch { expected: usize, actual: usize },
    InvalidPopulation { index: usize },
    DerivativeOverflow { row: usize },
}

impl DecayNetworkNode {
    pub fn new(
        state: NuclearState,
        decay_constant_s_inv: f64,
    ) -> Result<Self, DecayNetworkNodeError> {
        if !decay_constant_s_inv.is_finite() || decay_constant_s_inv < 0.0 {
            return Err(DecayNetworkNodeError::InvalidDecayConstant);
        }
        Ok(Self {
            state,
            decay_constant_s_inv,
        })
    }

    pub const fn state(self) -> NuclearState {
        self.state
    }

    pub const fn decay_constant_s_inv(self) -> f64 {
        self.decay_constant_s_inv
    }

    pub const fn is_stable(self) -> bool {
        self.decay_constant_s_inv == 0.0
    }
}

/// A constant-rate linear decay network for ensemble-expected populations.
///
/// Each scheme is paired with its parent nuclear-state identity. A complete
/// scheme accounts for all parent decays. An incomplete scheme preserves its
/// unaccounted probability: known daughter production is reduced accordingly,
/// while the diagonal loss remains the parent's full decay constant. The
/// missing branch is therefore an explicitly untracked sink, not a fabricated
/// daughter or a renormalized known branch.
#[derive(Clone, Debug, PartialEq)]
pub struct DecayNetwork {
    nodes: Vec<DecayNetworkNode>,
    generator_s_inv: Vec<Vec<f64>>,
}

impl DecayNetwork {
    /// Builds A[row daughter][column parent] for dN/dt = A N.
    ///
    /// Every unstable node must have exactly one evaluated scheme. Stable
    /// nodes must not have a decay scheme. Each branch is checked using the
    /// current local baryon, electric-charge, and electron-flavor bookkeeping.
    /// Electron capture and other processes outside that vocabulary remain
    /// unsupported until their initial-state particles/atomic environment are
    /// represented explicitly.
    pub fn new(
        nodes: Vec<DecayNetworkNode>,
        schemes: Vec<(NuclearState, DecayBranchScheme)>,
    ) -> Result<Self, DecayNetworkError> {
        if nodes.is_empty() {
            return Err(DecayNetworkError::EmptyNodes);
        }

        let mut state_indices = HashMap::with_capacity(nodes.len());
        for (index, node) in nodes.iter().enumerate() {
            if !node.decay_constant_s_inv.is_finite() || node.decay_constant_s_inv < 0.0 {
                return Err(DecayNetworkError::InvalidDecayConstant { node_index: index });
            }
            if state_indices.insert(node.state, index).is_some() {
                return Err(DecayNetworkError::DuplicateState { node_index: index });
            }
        }

        let mut generator_s_inv = vec![vec![0.0; nodes.len()]; nodes.len()];
        let mut has_scheme = vec![false; nodes.len()];

        for (parent_state, scheme) in schemes {
            let Some(&parent_index) = state_indices.get(&parent_state) else {
                return Err(DecayNetworkError::UnknownParentState);
            };
            if has_scheme[parent_index] {
                return Err(DecayNetworkError::DuplicateParentScheme { parent_index });
            }
            has_scheme[parent_index] = true;

            let decay_constant = nodes[parent_index].decay_constant_s_inv;
            if decay_constant == 0.0 {
                return Err(DecayNetworkError::SchemeForStableNode { parent_index });
            }

            for (branch_index, branch) in scheme.branches().iter().enumerate() {
                branch.validate_conservation(parent_state).map_err(|source| {
                    DecayNetworkError::BranchConservation {
                        parent_index,
                        branch_index,
                        source,
                    }
                })?;

                let mut daughter_count = 0_usize;
                for product in branch.products() {
                    if let DecayProduct::NuclearState(daughter_state) = product {
                        let Some(&daughter_index) = state_indices.get(daughter_state) else {
                            return Err(DecayNetworkError::UnknownDaughterState {
                                parent_index,
                                branch_index,
                            });
                        };
                        generator_s_inv[daughter_index][parent_index] +=
                            decay_constant * branch.probability();
                        daughter_count += 1;
                    }
                }

                if daughter_count == 0 {
                    return Err(DecayNetworkError::BranchHasNoTrackedDaughter {
                        parent_index,
                        branch_index,
                    });
                }
            }

            // Every parent nucleus leaves its current state at the total
            // decay rate, regardless of how much of the evaluated scheme is
            // currently accounted for.
            generator_s_inv[parent_index][parent_index] -= decay_constant;

            // Read completeness explicitly to make the untracked-sink
            // semantics part of the implementation contract.
            if let BranchSchemeCompleteness::Incomplete { .. } = scheme.completeness() {
                // The unaccounted fraction is intentionally not distributed.
            }
        }

        for (parent_index, node) in nodes.iter().enumerate() {
            if node.decay_constant_s_inv > 0.0 && !has_scheme[parent_index] {
                return Err(DecayNetworkError::MissingScheme { parent_index });
            }
        }

        Ok(Self {
            nodes,
            generator_s_inv,
        })
    }

    pub fn nodes(&self) -> &[DecayNetworkNode] {
        &self.nodes
    }

    /// Returns the row-major generator matrix in s^-1.
    /// Rows are daughter states; columns are parent states.
    pub fn generator_s_inv(&self) -> &[Vec<f64>] {
        &self.generator_s_inv
    }

    /// Evaluates the instantaneous expected-population derivative in s^-1
    /// times the supplied population vector.
    pub fn derivative(
        &self,
        populations: &[f64],
    ) -> Result<Vec<f64>, DecayNetworkError> {
        if populations.len() != self.nodes.len() {
            return Err(DecayNetworkError::PopulationCountMismatch {
                expected: self.nodes.len(),
                actual: populations.len(),
            });
        }
        for (index, population) in populations.iter().enumerate() {
            if !population.is_finite() || *population < 0.0 {
                return Err(DecayNetworkError::InvalidPopulation { index });
            }
        }

        self.generator_s_inv
            .iter()
            .enumerate()
            .map(|(row, coefficients)| {
                let derivative = coefficients
                    .iter()
                    .zip(populations)
                    .map(|(coefficient, population)| coefficient * population)
                    .sum::<f64>();
                if derivative.is_finite() {
                    Ok(derivative)
                } else {
                    Err(DecayNetworkError::DerivativeOverflow { row })
                }
            })
            .collect()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::decay_scheme::{
        BranchSchemeCompleteness, DecayBranch, DecayBranchScheme, DecayParticle, NuclearStateId,
    };
    use crate::nuclear::Nuclide;

    fn state(z: u16, n: u16, state_id: NuclearStateId) -> NuclearState {
        NuclearState::new(Nuclide::new(z, n).expect("valid nuclide"), state_id)
    }

    fn beta_minus_branch(probability: f64, daughter: NuclearState) -> DecayBranch {
        DecayBranch::new(
            probability,
            vec![
                DecayProduct::NuclearState(daughter),
                DecayProduct::Particle(DecayParticle::Electron),
                DecayProduct::Particle(DecayParticle::ElectronAntineutrino),
            ],
        )
        .expect("valid beta-minus branch")
    }

    fn scheme(branches: Vec<DecayBranch>, completeness: BranchSchemeCompleteness) -> DecayBranchScheme {
        DecayBranchScheme::new(branches, completeness).expect("valid scheme")
    }

    fn node(state: NuclearState, rate: f64) -> DecayNetworkNode {
        DecayNetworkNode::new(state, rate).expect("valid decay rate")
    }

    #[test]
    fn one_step_decay_produces_expected_parent_and_daughter_derivatives() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let daughter = state(28, 32, NuclearStateId::Ground);
        let rate = 0.25;
        let network = DecayNetwork::new(
            vec![node(parent, rate), node(daughter, 0.0)],
            vec![(
                parent,
                scheme(
                    vec![beta_minus_branch(1.0, daughter)],
                    BranchSchemeCompleteness::Complete,
                ),
            )],
        )
        .expect("valid two-state network");

        let derivative = network.derivative(&[100.0, 0.0]).expect("valid population");
        assert!((derivative[0] + 25.0).abs() < 1.0e-12);
        assert!((derivative[1] - 25.0).abs() < 1.0e-12);
        assert_eq!(network.generator_s_inv()[1][0], rate);
        assert_eq!(network.generator_s_inv()[0][0], -rate);
    }

    #[test]
    fn competing_branches_route_rates_to_distinct_isomeric_states() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let ground = state(28, 32, NuclearStateId::Ground);
        let isomer = state(28, 32, NuclearStateId::Isomer { index: 1 });
        let rate = 0.4;
        let network = DecayNetwork::new(
            vec![node(parent, rate), node(ground, 0.0), node(isomer, 0.0)],
            vec![(
                parent,
                scheme(
                    vec![
                        beta_minus_branch(0.75, ground),
                        beta_minus_branch(0.25, isomer),
                    ],
                    BranchSchemeCompleteness::Complete,
                ),
            )],
        )
        .expect("valid competing-branch network");

        let derivative = network.derivative(&[10.0, 0.0, 0.0]).expect("valid population");
        assert!((derivative[0] + 4.0).abs() < 1.0e-12);
        assert!((derivative[1] - 3.0).abs() < 1.0e-12);
        assert!((derivative[2] - 1.0).abs() < 1.0e-12);
    }

    #[test]
    fn incomplete_scheme_keeps_missing_probability_as_untracked_sink() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let daughter = state(28, 32, NuclearStateId::Ground);
        let network = DecayNetwork::new(
            vec![node(parent, 0.5), node(daughter, 0.0)],
            vec![(
                parent,
                scheme(
                    vec![beta_minus_branch(0.8, daughter)],
                    BranchSchemeCompleteness::Incomplete {
                        unaccounted_probability: 0.2,
                    },
                ),
            )],
        )
        .expect("valid explicitly incomplete network");

        let derivative = network.derivative(&[10.0, 0.0]).expect("valid population");
        assert!((derivative[0] + 5.0).abs() < 1.0e-12);
        assert!((derivative[1] - 4.0).abs() < 1.0e-12);
        assert!((derivative.iter().sum::<f64>() + 1.0).abs() < 1.0e-12);
    }

    #[test]
    fn rejects_unstable_parent_with_a_decay_scheme() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let daughter = state(28, 32, NuclearStateId::Ground);
        let result = DecayNetwork::new(
            vec![node(parent, 0.0), node(daughter, 0.0)],
            vec![(
                parent,
                scheme(
                    vec![beta_minus_branch(1.0, daughter)],
                    BranchSchemeCompleteness::Complete,
                ),
            )],
        );
        assert_eq!(
            result,
            Err(DecayNetworkError::SchemeForStableNode { parent_index: 0 })
        );
    }

    #[test]
    fn rejects_unstable_parent_without_a_scheme() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let result = DecayNetwork::new(vec![node(parent, 0.1)], vec![]);
        assert_eq!(
            result,
            Err(DecayNetworkError::MissingScheme { parent_index: 0 })
        );
    }

    #[test]
    fn rejects_population_shape_and_invalid_values() {
        let stable = state(27, 33, NuclearStateId::Ground);
        let network = DecayNetwork::new(vec![node(stable, 0.0)], vec![])
            .expect("stable one-node network");
        assert_eq!(
            network.derivative(&[]),
            Err(DecayNetworkError::PopulationCountMismatch {
                expected: 1,
                actual: 0,
            })
        );
        assert_eq!(
            network.derivative(&[-1.0]),
            Err(DecayNetworkError::InvalidPopulation { index: 0 })
        );
        assert_eq!(
            network.derivative(&[f64::NAN]),
            Err(DecayNetworkError::InvalidPopulation { index: 0 })
        );
    }

    #[test]
    fn rejects_missing_daughter_state() {
        let parent = state(27, 33, NuclearStateId::Ground);
        let daughter = state(28, 32, NuclearStateId::Ground);
        let result = DecayNetwork::new(
            vec![node(parent, 0.1)],
            vec![(
                parent,
                scheme(
                    vec![beta_minus_branch(1.0, daughter)],
                    BranchSchemeCompleteness::Complete,
                ),
            )],
        );
        assert_eq!(
            result,
            Err(DecayNetworkError::UnknownDaughterState {
                parent_index: 0,
                branch_index: 0,
            })
        );
    }
}
