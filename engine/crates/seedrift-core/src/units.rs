//! Explicit SI quantity wrappers. Values are stored as f64 in SI base units.

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum UnitError {
    NonFinite,
    Negative,
}

fn validate_non_negative(value: f64) -> Result<f64, UnitError> {
    if !value.is_finite() {
        return Err(UnitError::NonFinite);
    }
    if value < 0.0 {
        return Err(UnitError::Negative);
    }
    Ok(value)
}

fn validate_finite(value: f64) -> Result<f64, UnitError> {
    if value.is_finite() {
        Ok(value)
    } else {
        Err(UnitError::NonFinite)
    }
}

#[derive(Clone, Copy, Debug, PartialEq, PartialOrd)]
pub struct Length(f64);
impl Length {
    pub fn from_meters(value: f64) -> Result<Self, UnitError> {
        validate_non_negative(value).map(Self)
    }
    pub const fn meters(self) -> f64 {
        self.0
    }
}

#[derive(Clone, Copy, Debug, PartialEq, PartialOrd)]
pub struct Mass(f64);
impl Mass {
    pub fn from_kilograms(value: f64) -> Result<Self, UnitError> {
        validate_non_negative(value).map(Self)
    }
    pub const fn kilograms(self) -> f64 {
        self.0
    }
}

#[derive(Clone, Copy, Debug, PartialEq, PartialOrd)]
pub struct Pressure(f64);
impl Pressure {
    pub fn from_pascals(value: f64) -> Result<Self, UnitError> {
        validate_non_negative(value).map(Self)
    }
    pub const fn pascals(self) -> f64 {
        self.0
    }
}

#[derive(Clone, Copy, Debug, PartialEq, PartialOrd)]
pub struct Temperature(f64);
impl Temperature {
    /// Constructs an absolute temperature in kelvin; zero is absolute zero.
    pub fn from_kelvin(value: f64) -> Result<Self, UnitError> {
        validate_non_negative(value).map(Self)
    }
    pub const fn kelvin(self) -> f64 {
        self.0
    }
}

#[derive(Clone, Copy, Debug, PartialEq, PartialOrd)]
pub struct Velocity(f64);
impl Velocity {
    pub fn from_meters_per_second(value: f64) -> Result<Self, UnitError> {
        validate_finite(value).map(Self)
    }
    pub const fn meters_per_second(self) -> f64 {
        self.0
    }
}
