//! Constant-rate radioactive-decay network propagation by uniformization.
//!
//! The generator uses column populations and dN/dt = A N. Uniformization
//! evaluates exp(A dt) with a non-negative transition operator P = I + A/q,
//! where q is the largest total decay constant. The method supports incomplete
//! branch sinks and tracked daughter multiplicity; it does not assume that the
//! sum of tracked nuclear populations is conserved.
//!
//! This is a constant-rate linear propagator. It is not a general stiff solver
//! for time-varying rates, changing environments, or coupled reaction networks.

use crate::decay_network::DecayNetwork;

/// Accuracy and resource limits for one decay-network propagation.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct DecayIntegrationOptions {
    absolute_tolerance: f64,
    relative_tolerance: f64,
    max_substeps: usize,
    max_terms_per_substep: usize,
}

impl DecayIntegrationOptions {
    pub fn new(
        absolute_tolerance: f64,
        relative_tolerance: f64,
        max_substeps: usize,
        max_terms_per_substep: usize,
    ) -> Result<Self, DecayIntegrationError> {
        if !absolute_tolerance.is_finite()
            || absolute_tolerance <= 0.0
            || !relative_tolerance.is_finite()
            || relative_tolerance < 0.0
            || (absolute_tolerance == 0.0 && relative_tolerance == 0.0)
            || max_substeps == 0
            || max_terms_per_substep == 0
        {
            return Err(DecayIntegrationError::InvalidOptions);
        }
        Ok(Self {
            absolute_tolerance,
            relative_tolerance,
            max_substeps,
            max_terms_per_substep,
        })
    }

    pub const fn absolute_tolerance(self) -> f64 {
        self.absolute_tolerance
    }

    pub const fn relative_tolerance(self) -> f64 {
        self.relative_tolerance
    }

    pub const fn max_substeps(self) -> usize {
        self.max_substeps
    }

    pub const fn max_terms_per_substep(self) -> usize {
        self.max_terms_per_substep
    }
}

impl Default for DecayIntegrationOptions {
    fn default() -> Self {
        Self {
            absolute_tolerance: 1.0e-12,
            relative_tolerance: 1.0e-10,
            max_substeps: 100_000,
            max_terms_per_substep: 4_096,
        }
    }
}

/// Expected populations after propagation and a conservative absolute error bound.
#[derive(Clone, Debug, PartialEq)]
pub struct DecayIntegrationResult {
    populations: Vec<f64>,
    elapsed_seconds: f64,
    absolute_error_bound: f64,
    substeps: usize,
    maximum_terms_used: usize,
}

impl DecayIntegrationResult {
    pub fn populations(&self) -> &[f64] {
        &self.populations
    }

    pub const fn elapsed_seconds(&self) -> f64 {
        self.elapsed_seconds
    }

    /// Bound on the population-vector 1-norm error from Poisson-series truncation.
    pub const fn absolute_error_bound(&self) -> f64 {
        self.absolute_error_bound
    }

    pub const fn substeps(&self) -> usize {
        self.substeps
    }

    pub const fn maximum_terms_used(&self) -> usize {
        self.maximum_terms_used
    }
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum DecayIntegrationError {
    InvalidOptions,
    InvalidElapsedTime,
    PopulationCountMismatch { expected: usize, actual: usize },
    InvalidPopulation { index: usize },
    PopulationNormOverflow,
    InvalidGenerator,
    TooManySubsteps { required: f64, maximum: usize },
    TooManyTerms { maximum: usize },
    NonFiniteIntermediate { index: usize },
    ErrorBoundOverflow,
}

impl DecayNetwork {
    /// Propagates expected populations for a constant-rate network.
    ///
    /// Uniformization subdivides the interval so q*dt <= 1. Each Poisson series
    /// is truncated only when a geometric upper bound on its remaining
    /// non-negative tail is below a share of the requested global tolerance.
    /// The reported global bound accounts for amplification between substeps
    /// using the induced matrix 1-norm of the generator.
    pub fn integrate(
        &self,
        populations: &[f64],
        elapsed_seconds: f64,
        options: DecayIntegrationOptions,
    ) -> Result<DecayIntegrationResult, DecayIntegrationError> {
        if !elapsed_seconds.is_finite() || elapsed_seconds < 0.0 {
            return Err(DecayIntegrationError::InvalidElapsedTime);
        }
        if populations.len() != self.nodes().len() {
            return Err(DecayIntegrationError::PopulationCountMismatch {
                expected: self.nodes().len(),
                actual: populations.len(),
            });
        }
        for (index, population) in populations.iter().enumerate() {
            if !population.is_finite() || *population < 0.0 {
                return Err(DecayIntegrationError::InvalidPopulation { index });
            }
        }
        let initial_norm = populations.iter().sum::<f64>();
        if !initial_norm.is_finite() {
            return Err(DecayIntegrationError::PopulationNormOverflow);
        }
        if elapsed_seconds == 0.0 {
            return Ok(DecayIntegrationResult {
                populations: populations.to_vec(),
                elapsed_seconds,
                absolute_error_bound: 0.0,
                substeps: 0,
                maximum_terms_used: 0,
            });
        }

        let q = self
            .nodes()
            .iter()
            .map(|node| node.decay_constant_s_inv())
            .fold(0.0_f64, f64::max);
        if q == 0.0 {
            return Ok(DecayIntegrationResult {
                populations: populations.to_vec(),
                elapsed_seconds,
                absolute_error_bound: 0.0,
                substeps: 0,
                maximum_terms_used: 0,
            });
        }

        let generator = self.generator_s_inv();
        let matrix_norm = induced_one_norm(generator)?;
        let transition = transition_matrix(generator, q)?;
        let transition_norm = induced_one_norm(&transition)?;
        let required_substeps = (q * elapsed_seconds).ceil().max(1.0);
        if !required_substeps.is_finite() || required_substeps > options.max_substeps as f64 {
            return Err(DecayIntegrationError::TooManySubsteps {
                required: required_substeps,
                maximum: options.max_substeps,
            });
        }
        let substeps = required_substeps as usize;
        let step_seconds = elapsed_seconds / substeps as f64;
        let x = q * step_seconds;
        if !x.is_finite() || x > 1.0 + 16.0 * f64::EPSILON {
            return Err(DecayIntegrationError::InvalidGenerator);
        }
        let x = x.min(1.0);
        let target_error = options.absolute_tolerance + options.relative_tolerance * initial_norm;
        if !target_error.is_finite() {
            return Err(DecayIntegrationError::ErrorBoundOverflow);
        }

        let mut current = populations.to_vec();
        let mut global_error_bound = 0.0_f64;
        let mut maximum_terms_used = 0_usize;

        for step_index in 0..substeps {
            let remaining_after =
                (elapsed_seconds - (step_index + 1) as f64 * step_seconds).max(0.0);
            let amplification_exponent = matrix_norm * remaining_after;
            if !amplification_exponent.is_finite() || amplification_exponent > f64::MAX.ln() {
                return Err(DecayIntegrationError::ErrorBoundOverflow);
            }
            let amplification = amplification_exponent.exp();
            let local_budget = target_error / (substeps as f64 * amplification);
            let (next, local_error, terms_used) = uniformization_step(
                &transition,
                transition_norm,
                &current,
                x,
                local_budget,
                options.max_terms_per_substep,
            )?;
            let within_step_exponent = matrix_norm * step_seconds;
            if !within_step_exponent.is_finite() || within_step_exponent > f64::MAX.ln() {
                return Err(DecayIntegrationError::ErrorBoundOverflow);
            }
            global_error_bound = global_error_bound * within_step_exponent.exp() + local_error;
            if !global_error_bound.is_finite() {
                return Err(DecayIntegrationError::ErrorBoundOverflow);
            }
            current = next;
            maximum_terms_used = maximum_terms_used.max(terms_used);
        }

        Ok(DecayIntegrationResult {
            populations: current,
            elapsed_seconds,
            absolute_error_bound: global_error_bound,
            substeps,
            maximum_terms_used,
        })
    }
}

fn transition_matrix(
    generator: &[Vec<f64>],
    rate: f64,
) -> Result<Vec<Vec<f64>>, DecayIntegrationError> {
    let size = generator.len();
    let mut transition = vec![vec![0.0; size]; size];
    for (row_index, generator_row) in generator.iter().enumerate() {
        if generator_row.len() != size {
            return Err(DecayIntegrationError::InvalidGenerator);
        }
        for (column, (coefficient, output)) in generator_row
            .iter()
            .zip(&mut transition[row_index])
            .enumerate()
        {
            let value = coefficient / rate + if row_index == column { 1.0 } else { 0.0 };
            if !value.is_finite() || value < 0.0 {
                return Err(DecayIntegrationError::InvalidGenerator);
            }
            *output = value;
        }
    }
    Ok(transition)
}

fn induced_one_norm(matrix: &[Vec<f64>]) -> Result<f64, DecayIntegrationError> {
    let size = matrix.len();
    if matrix.iter().any(|row| row.len() != size) {
        return Err(DecayIntegrationError::InvalidGenerator);
    }
    let mut column_sums = vec![0.0_f64; size];
    for row in matrix {
        for (sum, value) in column_sums.iter_mut().zip(row) {
            *sum += value.abs();
        }
    }
    let maximum = column_sums.into_iter().fold(0.0_f64, f64::max);
    if !maximum.is_finite() {
        return Err(DecayIntegrationError::ErrorBoundOverflow);
    }
    Ok(maximum)
}

fn uniformization_step(
    transition: &[Vec<f64>],
    transition_norm: f64,
    initial: &[f64],
    x: f64,
    tolerance: f64,
    max_terms: usize,
) -> Result<(Vec<f64>, f64, usize), DecayIntegrationError> {
    let mut term = initial.to_vec();
    let mut sum = initial.to_vec();
    let poisson_scale = (-x).exp();
    let mut order = 0_usize;

    loop {
        let mut transitioned = vec![0.0; initial.len()];
        for (row_index, (output, coefficients)) in
            transitioned.iter_mut().zip(transition).enumerate()
        {
            *output = coefficients
                .iter()
                .zip(&term)
                .map(|(coefficient, population)| coefficient * population)
                .sum::<f64>();
            if !output.is_finite() || *output < 0.0 {
                return Err(DecayIntegrationError::NonFiniteIntermediate { index: row_index });
            }
        }

        let next_order = order + 1;
        let factor = x / next_order as f64;
        let mut next_term = vec![0.0; initial.len()];
        for (index, (output, value)) in next_term.iter_mut().zip(&transitioned).enumerate() {
            *output = value * factor;
            if !output.is_finite() || *output < 0.0 {
                return Err(DecayIntegrationError::NonFiniteIntermediate { index });
            }
        }

        let next_norm = next_term.iter().sum::<f64>();
        if !next_norm.is_finite() {
            return Err(DecayIntegrationError::PopulationNormOverflow);
        }
        let future_ratio = x * transition_norm / (next_order as f64 + 1.0);
        if future_ratio < 1.0 {
            let tail_bound = poisson_scale * next_norm / (1.0 - future_ratio);
            if tail_bound.is_finite() && tail_bound <= tolerance {
                let output = sum
                    .iter()
                    .map(|population| population * poisson_scale)
                    .collect::<Vec<_>>();
                if output.iter().any(|population| !population.is_finite()) {
                    return Err(DecayIntegrationError::PopulationNormOverflow);
                }
                return Ok((output, tail_bound, order + 1));
            }
        }

        if next_order >= max_terms {
            return Err(DecayIntegrationError::TooManyTerms { maximum: max_terms });
        }
        for (index, (accumulated, addition)) in sum.iter_mut().zip(&next_term).enumerate() {
            *accumulated += addition;
            if !accumulated.is_finite() {
                return Err(DecayIntegrationError::NonFiniteIntermediate { index });
            }
        }
        term = next_term;
        order = next_order;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::decay_scheme::{
        BranchSchemeCompleteness, DecayBranch, DecayBranchScheme, DecayParticle, DecayProduct,
        NuclearState, NuclearStateId,
    };
    use crate::nuclear::Nuclide;
    use crate::DecayNetworkNode;

    #[test]
    fn uniformization_matches_single_parent_exponential_decay() {
        let parent = NuclearState::new(Nuclide::new(27, 33).unwrap(), NuclearStateId::Ground);
        let daughter = NuclearState::new(Nuclide::new(28, 32).unwrap(), NuclearStateId::Ground);
        let branch = DecayBranch::new(
            1.0,
            vec![
                DecayProduct::NuclearState(daughter),
                DecayProduct::Particle(DecayParticle::Electron),
                DecayProduct::Particle(DecayParticle::ElectronAntineutrino),
            ],
        )
        .unwrap();
        let scheme =
            DecayBranchScheme::new(vec![branch], BranchSchemeCompleteness::Complete).unwrap();
        let network = DecayNetwork::new(
            vec![
                DecayNetworkNode::new(parent, 0.25).unwrap(),
                DecayNetworkNode::new(daughter, 0.0).unwrap(),
            ],
            vec![(parent, scheme)],
        )
        .unwrap();

        let result = network
            .integrate(&[100.0, 0.0], 4.0, DecayIntegrationOptions::default())
            .unwrap();
        let expected_parent = 100.0 * (-1.0_f64).exp();
        assert!((result.populations()[0] - expected_parent).abs() < 1.0e-12);
        let expected_daughter = 100.0 - expected_parent;
        let daughter_error = (result.populations()[1] - expected_daughter).abs();
        assert!(
            daughter_error <= result.absolute_error_bound() + 1.0e-12,
            "daughter error {daughter_error} exceeds reported bound {}",
            result.absolute_error_bound()
        );
        assert!(result.absolute_error_bound() <= 1.01e-8);
    }
}
