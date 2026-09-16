class_name SeedriftPlanetSampler
extends RefCounted
## Deterministic planet data source shared by gameplay, terrain, and the globe map.

const BIOME_COUNT := 12
const DEFAULT_SEED := 731947

var seed: int
var continental_noise: FastNoiseLite
var detail_noise: FastNoiseLite

func _init(world_seed: int = DEFAULT_SEED) -> void:
    seed = world_seed
    continental_noise = _make_noise(0.85, 3)
    detail_noise = _make_noise(2.8, 4)

func _make_noise(frequency: float, octaves: int) -> FastNoiseLite:
    var noise := FastNoiseLite.new()
    noise.seed = seed
    noise.frequency = frequency
    noise.fractal_octaves = octaves
    noise.fractal_gain = 0.55
    noise.fractal_lacunarity = 2.0
    return noise

func sample(longitude: float, latitude: float) -> Dictionary:
    var direction := Vector3(cos(latitude) * cos(longitude), sin(latitude), cos(latitude) * sin(longitude))
    var continental: float = continental_noise.get_noise_3d(direction.x, direction.y, direction.z)
    var detail: float = detail_noise.get_noise_3d(direction.x, direction.y, direction.z)
    var latitude_factor: float = abs(sin(latitude))
    var biome_position: float = fposmod((longitude + PI) / TAU * float(BIOME_COUNT), float(BIOME_COUNT))
    var biome_index := int(floor(biome_position))
    var biome_blend: float = smoothstep(0.0, 1.0, biome_position - floor(biome_position))
    var elevation: float = continental * 2.8 + detail * 0.55 + (latitude_factor * 0.35)
    var ocean_depth: float = max(0.0, -elevation - 0.25)
    var cave_signal: float = clamp((detail + 1.0) * 0.5 * (1.0 - ocean_depth), 0.0, 1.0)
    return {"biome_index": biome_index, "biome_blend": biome_blend, "elevation": elevation, "ocean_depth": ocean_depth, "cave_signal": cave_signal}
