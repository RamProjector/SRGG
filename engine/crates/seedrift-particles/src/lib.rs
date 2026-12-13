//! Classical particle dynamics for Seedrift's microscopic layer.
//!
//! This crate implements Lennard-Jones molecular dynamics in reduced units
//! (epsilon = sigma = mass = 1) with the velocity Verlet integrator, the
//! virial pressure, and the standard long-range tail corrections. It is the
//! first *validated* solver of the statistical-mechanics bridge: its measured
//! temperature, energy and pressure are checked against the NIST Lennard-Jones
//! reference data in `tests/nist_lj_reference.rs`.
//!
//! Reduced units: length sigma, energy epsilon, mass m, time
//! `t* = sigma * sqrt(m / epsilon)`, temperature `epsilon / k_B`.

pub mod lj;
pub mod system;

pub use system::{LjSystem, ParticlesError};
