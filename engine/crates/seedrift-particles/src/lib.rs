//! Classical particle dynamics for Seedrift's microscopic layer.
//!
//! This crate implements Lennard-Jones molecular dynamics in reduced units
//! (epsilon = sigma = mass = 1) with the velocity Verlet integrator, the
//! virial pressure, and the standard long-range tail corrections. It is the
//! candidate solver of the statistical-mechanics bridge. Its NIST Lennard-Jones
//! reference comparison is an explicit regression gate, but current pressure
//! results do not meet the project's screening tolerance; the solver is therefore
//! not yet validated against that reference.
//!
//! Reduced units: length sigma, energy epsilon, mass m, time
//! `t* = sigma * sqrt(m / epsilon)`, temperature `epsilon / k_B`.

pub mod lj;
pub mod system;

pub use system::{LjSystem, ParticlesError};
