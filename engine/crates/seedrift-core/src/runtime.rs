//! Minimal tick coordinator. Systems are added in later milestones.

use std::time::Duration;

use crate::time::FixedStepClock;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct EngineConfig {
    fixed_step: Duration,
    max_catch_up_steps: usize,
}

impl EngineConfig {
    pub fn new(fixed_step: Duration, max_catch_up_steps: usize) -> Result<Self, &'static str> {
        if fixed_step.is_zero() {
            return Err("fixed simulation step must be greater than zero");
        }
        if max_catch_up_steps == 0 {
            return Err("maximum catch-up steps must be greater than zero");
        }
        Ok(Self {
            fixed_step,
            max_catch_up_steps,
        })
    }

    pub const fn fixed_step(self) -> Duration {
        self.fixed_step
    }

    pub const fn max_catch_up_steps(self) -> usize {
        self.max_catch_up_steps
    }
}

impl Default for EngineConfig {
    fn default() -> Self {
        Self {
            fixed_step: Duration::from_nanos(16_666_667),
            max_catch_up_steps: 4,
        }
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct TickBatch {
    pub first_tick: Option<u64>,
    pub last_tick: u64,
    pub steps: usize,
    pub fixed_step: Duration,
    pub remaining_debt: Duration,
}

pub struct EngineRuntime {
    config: EngineConfig,
    clock: FixedStepClock,
    tick_index: u64,
}

impl EngineRuntime {
    pub fn new(config: EngineConfig) -> Self {
        let clock = FixedStepClock::new(config.fixed_step, config.max_catch_up_steps)
            .expect("EngineConfig can only be constructed with valid values");
        Self {
            config,
            clock,
            tick_index: 0,
        }
    }

    pub fn advance(&mut self, elapsed: Duration) -> TickBatch {
        let advance = self.clock.advance(elapsed);
        let first_tick = if advance.steps == 0 {
            None
        } else {
            Some(self.tick_index.saturating_add(1))
        };
        self.tick_index = self.tick_index.saturating_add(advance.steps as u64);
        TickBatch {
            first_tick,
            last_tick: self.tick_index,
            steps: advance.steps,
            fixed_step: self.config.fixed_step,
            remaining_debt: advance.remaining_debt,
        }
    }

    pub fn tick_index(&self) -> u64 {
        self.tick_index
    }

    pub fn config(&self) -> EngineConfig {
        self.config
    }
}
