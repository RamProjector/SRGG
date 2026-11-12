class_name SeedriftPlanetSampler
extends RefCounted
## Deterministic planet data source shared by gameplay, terrain, and the globe map.

const BIOME_COUNT := 12
const DEFAULT_SEED := 731947

var seed: int
var continental_noise: FastNoiseLite
var detail_noise: FastNoiseLite
var climate_noise: FastNoiseLite
var moisture_noise: FastNoiseLite

func _init(world_seed: int = DEFAULT_SEED) -> void:
    seed = world_seed
    continental_noise = _make_noise(0.85, 3)
    detail_noise = _make_noise(2.8, 4)
    climate_noise = _make_noise(0.42, 3)
    moisture_noise = _make_noise(0.58, 3)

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
    var climate: float = climate_noise.get_noise_3d(direction.x, direction.y, direction.z)
    var moisture_field: float = moisture_noise.get_noise_3d(direction.x, direction.y, direction.z)
    var elevation: float = continental * 2.8 + detail * 0.55 + (latitude_factor * 0.35)
    var ocean_depth: float = max(0.0, -elevation - 0.25)
    var cave_signal: float = clamp((detail + 1.0) * 0.5 * (1.0 - ocean_depth), 0.0, 1.0)
    var elevation_band: float = clamp((elevation + 1.4) / 3.2, 0.0, 1.0)
    var temperature: float = clamp(0.58 - latitude_factor * 0.42 + climate * 0.16 - elevation_band * 0.18, 0.0, 1.0)
    var moisture: float = clamp(0.52 + moisture_field * 0.28 + ocean_depth * 0.65 - elevation_band * 0.12, 0.0, 1.0)
    var erosion: float = clamp((1.0 - abs(climate)) * 0.5 + abs(detail) * 0.25, 0.0, 1.0)
    var biome_scores := _biome_scores(temperature, moisture, elevation_band, ocean_depth, cave_signal)
    var top_two := _select_top_biomes(biome_scores)
    var biome_index: int = top_two.x
    var second_biome_index: int = top_two.y
    var best_score: float = float(biome_scores[biome_index])
    var second_score: float = float(biome_scores[second_biome_index])
    var biome_blend: float = clamp(1.0 - (best_score - second_score) * 4.0, 0.0, 1.0)
    return {"biome_index": biome_index, "second_biome_index": second_biome_index, "biome_blend": biome_blend, "biome_scores": biome_scores, "elevation": elevation, "elevation_band": elevation_band, "temperature": temperature, "moisture": moisture, "erosion": erosion, "ocean_depth": ocean_depth, "cave_signal": cave_signal}


## Return the highest and second-highest score indices.
## Iteration order and strict comparisons make lower indices win exact ties.
func _select_top_biomes(scores: Dictionary) -> Vector2i:
    var best_index := -1
    var second_index := -1
    var best_score := -INF
    var second_score := -INF
    for candidate_index in range(BIOME_COUNT):
        var candidate_score := float(scores.get(candidate_index, -INF))
        if candidate_score > best_score:
            second_index = best_index
            second_score = best_score
            best_index = candidate_index
            best_score = candidate_score
        elif candidate_score > second_score:
            second_index = candidate_index
            second_score = candidate_score
    return Vector2i(best_index, second_index)

func _biome_scores(temperature: float, moisture: float, elevation: float, ocean_depth: float, cave: float) -> Dictionary:
    var scores := {}
    scores[0] = _fit(temperature, 0.62, 0.28) * _fit(moisture, 0.58, 0.32) * _lowland(elevation)
    scores[1] = _fit(temperature, 0.72, 0.24) * _fit(moisture, 0.86, 0.24) * _lowland(elevation)
    scores[2] = _fit(temperature, 0.48, 0.28) * _fit(moisture, 0.42, 0.30) * _fit(elevation, 0.58, 0.38)
    scores[3] = _fit(temperature, 0.34, 0.22) * _fit(moisture, 0.40, 0.34) * _fit(elevation, 0.68, 0.34)
    scores[4] = _fit(temperature, 0.48, 0.24) * _fit(moisture, 0.66, 0.30) * _fit(elevation, 0.62, 0.32)
    scores[5] = _fit(temperature, 0.78, 0.24) * _fit(moisture, 0.20, 0.24) * _lowland(elevation)
    scores[6] = _fit(temperature, 0.76, 0.26) * _fit(moisture, 0.16, 0.22) * _fit(elevation, 0.34, 0.42)
    scores[7] = _fit(temperature, 0.16, 0.22) * _fit(moisture, 0.56, 0.36) * _fit(elevation, 0.78, 0.30)
    scores[8] = _fit(temperature, 0.58, 0.30) * _fit(moisture, 0.82, 0.26) * clamp(ocean_depth * 3.0, 0.0, 1.0)
    scores[9] = _fit(temperature, 0.34, 0.30) * _fit(moisture, 0.72, 0.30) * clamp(ocean_depth * 5.0, 0.0, 1.0)
    scores[10] = _fit(temperature, 0.46, 0.32) * _fit(moisture, 0.58, 0.40) * cave
    scores[11] = _fit(temperature, 0.38, 0.28) * _fit(moisture, 0.42, 0.34) * cave * _fit(elevation, 0.60, 0.45)
    return scores

func _fit(value: float, center: float, width: float) -> float:
    return clamp(1.0 - abs(value - center) / max(width, 0.001), 0.0, 1.0)

func _lowland(elevation: float) -> float:
    return clamp(1.0 - elevation * 0.85, 0.0, 1.0)
