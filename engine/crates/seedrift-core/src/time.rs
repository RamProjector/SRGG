//! Fixed-step simulation clock with bounded catch-up and retained simulation debt.

use std::time::Duration;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct FixedStepAdvance {
    pub steps: usize,
    pub step: Duration,
    pub remaining_debt: Duration,
}

impl FixedStepAdvance {
    pub fn has_backlog(self) -> bool {
        self.remaining_debt >= self.step
    }

    /// Interpolation is meaningful only when no whole simulation step is behind.
    pub fn interpolation_alpha(self) -> f64 {
        if self.step.is_zero() || self.has_backlog() {
            0.0
        } else {
            (self.remaining_debt.as_secs_f64() / self.step.as_secs_f64()).clamp(0.0, 1.0)
        }
    }
}

#[derive(Clone, Debug)]
pub struct FixedStepClock {
    step: Duration,
    max_steps_per_advance: usize,
    accumulator: Duration,
}

impl FixedStepClock {
    pub fn new(step: Duration, max_steps_per_advance: usize) -> Result<Self, &'static str> {
        if step.is_zero() {
            return Err("fixed simulation step must be greater than zero");
        }
        if max_steps_per_advance == 0 {
            return Err("maximum catch-up steps must be greater than zero");
        }
        Ok(Self {
            step,
            max_steps_per_advance,
            accumulator: Duration::ZERO,
        })
    }

    /// Adds elapsed wall time and consumes at most the configured number of steps.
    /// Unprocessed time is retained; the clock never silently discards simulation debt.
    pub fn advance(&mut self, elapsed: Duration) -> FixedStepAdvance {
        self.accumulator = self.accumulator.saturating_add(elapsed);
        let available = self.accumulator.as_nanos() / self.step.as_nanos();
        let steps = available.min(self.max_steps_per_advance as u128) as usize;
        let consumed_nanos = self.step.as_nanos().saturating_mul(steps as u128);
        let consumed = Duration::new(
            (consumed_nanos / 1_000_000_000) as u64,
            (consumed_nanos % 1_000_000_000) as u32,
        );
        self.accumulator = self.accumulator.saturating_sub(consumed);

        FixedStepAdvance {
            steps,
            step: self.step,
            remaining_debt: self.accumulator,
        }
    }

    pub fn step(&self) -> Duration {
        self.step
    }

    pub fn remaining_debt(&self) -> Duration {
        self.accumulator
    }
}
