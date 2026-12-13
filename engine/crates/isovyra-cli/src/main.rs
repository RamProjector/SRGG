use seedrift_core::RNG_ALGORITHM_VERSION;
use seedrift_particles::LjSystem;
use std::collections::BTreeMap;
use std::env;
use std::process::ExitCode;
use std::str::FromStr;

fn parse_options(args: &[String]) -> Result<BTreeMap<String, String>, String> {
    let mut values = BTreeMap::new();
    let mut index = 0;
    while index < args.len() {
        let key = &args[index];
        if !key.starts_with("--") {
            return Err(format!("unexpected argument: {key}"));
        }
        if values.contains_key(key) {
            return Err(format!("duplicate option: {key}"));
        }
        let value = args
            .get(index + 1)
            .ok_or_else(|| format!("missing value for {key}"))?;
        if value.starts_with("--") {
            return Err(format!("missing value for {key}"));
        }
        values.insert(key.clone(), value.clone());
        index += 2;
    }
    Ok(values)
}

fn option<T: FromStr + Copy>(
    values: &BTreeMap<String, String>,
    key: &str,
    default: T,
) -> Result<T, String> {
    match values.get(key) {
        Some(value) => value
            .parse::<T>()
            .map_err(|_| format!("invalid value for {key}: {value}")),
        None => Ok(default),
    }
}

fn print_labs() {
    println!(
        r#"{{
  "schema_version": 1,
  "laboratories": [
    {{"id":"molecular-dynamics","status":"rust-candidate","command":"isovyra md run"}},
    {{"id":"nuclear-data","status":"implemented-audit-tools","tools":["ame-covariance-audit","ame-reaction-audit","nubase-audit"],"invocation":"cargo run -p seedrift-core --bin <tool> -- <file>"}},
    {{"id":"hydrogen-quantum","status":"browser-prototype-only"}},
    {{"id":"orbital-mechanics","status":"browser-prototype-only"}}
  ]
}}"#
    );
}

fn run_md(args: &[String]) -> Result<(), String> {
    let values = parse_options(args)?;
    let allowed = [
        "--cells",
        "--density",
        "--temperature",
        "--cutoff",
        "--dt",
        "--steps",
        "--seed",
        "--format",
    ];
    for key in values.keys() {
        if !allowed.contains(&key.as_str()) {
            return Err(format!("unknown option: {key}"));
        }
    }

    let cells = option(&values, "--cells", 5_usize)?;
    let density = option(&values, "--density", 0.84_f64)?;
    let temperature = option(&values, "--temperature", 0.851_f64)?;
    let cutoff = option(&values, "--cutoff", 3.0_f64)?;
    let dt = option(&values, "--dt", 0.005_f64)?;
    let steps = option(&values, "--steps", 10_000_usize)?;
    let seed = option(&values, "--seed", 2026_u64)?;
    let format = values.get("--format").map(String::as_str).unwrap_or("json");

    if format != "json" {
        return Err("only --format json is currently supported".into());
    }
    if cells == 0 || cells > 10 {
        return Err("--cells must be between 1 and 10".into());
    }
    if steps == 0 || steps > 10_000_000 {
        return Err("--steps must be between 1 and 10000000".into());
    }
    if !dt.is_finite() || dt <= 0.0 {
        return Err("--dt must be finite and positive".into());
    }

    let mut system = LjSystem::fcc_lattice(cells, density, temperature, cutoff, seed)
        .map_err(|error| error.to_string())?;
    let initial_energy = system.kinetic_energy() + system.potential_energy_shifted();
    for _ in 0..steps {
        system.step(dt).map_err(|error| error.to_string())?;
    }

    let final_energy = system.kinetic_energy() + system.potential_energy_shifted();
    let energy_drift = (final_energy - initial_energy) / initial_energy.abs().max(1.0);
    let momentum = system.total_momentum();
    let final_temperature = system.temperature();
    let potential_per_particle = system.potential_per_particle();
    let pressure = system.pressure();
    if ![
        energy_drift,
        final_temperature,
        potential_per_particle,
        pressure,
        momentum[0],
        momentum[1],
        momentum[2],
    ]
    .iter()
    .all(|value| value.is_finite())
    {
        return Err("solver produced a non-finite diagnostic".into());
    }

    println!(
        r#"{{
  "schema_version": 1,
  "solver": {{"id":"lennard-jones-12-6","crate":"seedrift-particles","version":"0.1.0"}},
  "units": "reduced-lennard-jones",
  "ensemble": "NVE",
  "initialization": "FCC lattice with seeded Maxwellian velocities and zero net momentum",
  "random_stream": {{"algorithm":"SplitMix64","algorithm_version":{},"seed":{}}},
  "parameters": {{"cells":{},"particles":{},"density":{:.12e},"initial_temperature":{:.12e},"cutoff":{:.12e},"dt":{:.12e},"steps":{}}},
  "final": {{"temperature":{:.12e},"potential_energy_per_particle_with_tail":{:.12e},"pressure_with_tail":{:.12e},"total_energy_shifted":{:.12e},"relative_energy_drift":{:.12e},"momentum":[{:.12e},{:.12e},{:.12e}]}}
}}"#,
        RNG_ALGORITHM_VERSION,
        seed,
        cells,
        system.len(),
        density,
        temperature,
        cutoff,
        dt,
        steps,
        final_temperature,
        potential_per_particle,
        pressure,
        final_energy,
        energy_drift,
        momentum[0],
        momentum[1],
        momentum[2]
    );
    Ok(())
}

fn print_help() {
    println!(
        "ISOVYRA scientific CLI

USAGE:
  isovyra labs
  isovyra md run [--cells N] [--density RHO] [--temperature T]
                 [--cutoff RC] [--dt DT] [--steps N] [--seed N]
                 [--format json]

EXAMPLE:
  isovyra md run --cells 5 --density 0.84 --temperature 0.851 --cutoff 3 --dt 0.005 --steps 10000 --seed 2026

The molecular-dynamics command runs the Rust Lennard-Jones candidate solver.
Its JSON output records the model, reduced units, RNG version, seed, parameters,
energy drift, temperature, potential energy, pressure, and total momentum.
"
    );
}

fn main() -> ExitCode {
    let args: Vec<String> = env::args().skip(1).collect();
    let result = match args.as_slice() {
        [] => {
            print_help();
            Ok(())
        }
        [command] if command == "--help" || command == "-h" => {
            print_help();
            Ok(())
        }
        [command] if command == "labs" => {
            print_labs();
            Ok(())
        }
        [domain, action, rest @ ..] if domain == "md" && action == "run" => run_md(rest),
        _ => Err("unknown command; run isovyra --help".into()),
    };
    match result {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("isovyra: {error}");
            ExitCode::FAILURE
        }
    }
}
