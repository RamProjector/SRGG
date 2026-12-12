class_name SeedriftSpatialIndex
extends RefCounted
## Compact XZ spatial hash for bounded entity-neighborhood queries.
## Stores stable IDs and positions only; it does not own or retain scene nodes.

const MAX_QUERY_CELLS := 4096

@export var cell_size := 8.0
## Set to a positive value to enable a square, cyclic XZ world.
@export var wrap_half_extent := -1.0

var _cells: Dictionary = {}
var _positions: Dictionary = {}
var _entity_cells: Dictionary = {}

func insert(entity_id: StringName, position: Vector3) -> bool:
    if entity_id == &"" or _positions.has(entity_id) or not _is_finite_position(position):
        return false
    _store(entity_id, position)
    return true

func update(entity_id: StringName, position: Vector3) -> bool:
    if entity_id == &"" or not _is_finite_position(position):
        return false
    if not _positions.has(entity_id):
        return insert(entity_id, position)
    var next_position := _normalize_position(position)
    var old_cell: Vector2i = _entity_cells[entity_id]
    var next_cell := _cell_for(next_position)
    if old_cell != next_cell:
        _remove_from_cell(entity_id, old_cell)
        _add_to_cell(entity_id, next_cell)
        _entity_cells[entity_id] = next_cell
    _positions[entity_id] = next_position
    return true

func remove(entity_id: StringName) -> bool:
    if not _positions.has(entity_id):
        return false
    var cell: Vector2i = _entity_cells[entity_id]
    _remove_from_cell(entity_id, cell)
    _positions.erase(entity_id)
    _entity_cells.erase(entity_id)
    return true

func query_radius(center: Vector3, radius: float) -> Array[StringName]:
    var result: Array[StringName] = []
    if not _is_finite_position(center) or not is_finite(radius) or radius < 0.0 or _positions.is_empty():
        return result
    var candidates: Dictionary = {}
    var normalized_center := _normalize_position(center)
    var centers: Array[Vector2] = [Vector2(normalized_center.x, normalized_center.z)]
    if _has_valid_wrap_extent():
        var span := wrap_half_extent * 2.0
        var base := centers[0]
        for x_offset in [-span, 0.0, span]:
            for z_offset in [-span, 0.0, span]:
                if x_offset == 0.0 and z_offset == 0.0:
                    continue
                centers.append(base + Vector2(x_offset, z_offset))
    var scan_all_positions := false
    for query_center in centers:
        var min_cell := _cell_for(Vector3(query_center.x - radius, 0.0, query_center.y - radius))
        var max_cell := _cell_for(Vector3(query_center.x + radius, 0.0, query_center.y + radius))
        var cell_count := (float(max_cell.x) - float(min_cell.x) + 1.0) * (float(max_cell.y) - float(min_cell.y) + 1.0)
        if cell_count <= 0 or cell_count > MAX_QUERY_CELLS:
            scan_all_positions = true
            break
        for cell_x in range(min_cell.x, max_cell.x + 1):
            for cell_z in range(min_cell.y, max_cell.y + 1):
                var cell := Vector2i(cell_x, cell_z)
                var bucket: Dictionary = _cells.get(cell, {})
                for entity_id in bucket.keys():
                    candidates[entity_id] = true
    if scan_all_positions:
        for entity_id in _positions.keys():
            candidates[entity_id] = true
    var radius_squared := radius * radius
    for entity_id in candidates.keys():
        var position: Vector3 = _positions[entity_id]
        var delta := position - normalized_center
        if _has_valid_wrap_extent():
            var span := wrap_half_extent * 2.0
            if absf(delta.x) > wrap_half_extent:
                delta.x -= signf(delta.x) * span
            if absf(delta.z) > wrap_half_extent:
                delta.z -= signf(delta.z) * span
        if delta.x * delta.x + delta.z * delta.z <= radius_squared:
            result.append(entity_id)
    result.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
    return result

func get_position(entity_id: StringName) -> Vector3:
    return _positions.get(entity_id, Vector3.ZERO)

func contains(entity_id: StringName) -> bool:
    return _positions.has(entity_id)

func size() -> int:
    return _positions.size()

func clear() -> void:
    _cells.clear()
    _positions.clear()
    _entity_cells.clear()

func _store(entity_id: StringName, position: Vector3) -> void:
    var normalized := _normalize_position(position)
    var cell := _cell_for(normalized)
    _positions[entity_id] = normalized
    _entity_cells[entity_id] = cell
    _add_to_cell(entity_id, cell)

func _normalize_position(position: Vector3) -> Vector3:
    var normalized := position
    if _has_valid_wrap_extent():
        var span := wrap_half_extent * 2.0
        normalized.x = fposmod(position.x + wrap_half_extent, span) - wrap_half_extent
        normalized.z = fposmod(position.z + wrap_half_extent, span) - wrap_half_extent
    return normalized

func _cell_for(position: Vector3) -> Vector2i:
    var safe_cell_size := _effective_cell_size()
    var cell_x := clampf(floor(position.x / safe_cell_size), -2147483000.0, 2147483000.0)
    var cell_z := clampf(floor(position.z / safe_cell_size), -2147483000.0, 2147483000.0)
    return Vector2i(int(cell_x), int(cell_z))

func _effective_cell_size() -> float:
    if not is_finite(cell_size) or cell_size <= 0.0:
        return 8.0
    return clampf(cell_size, 0.25, 128.0)

func _is_finite_position(position: Vector3) -> bool:
    return is_finite(position.x) and is_finite(position.y) and is_finite(position.z)

func _has_valid_wrap_extent() -> bool:
    return is_finite(wrap_half_extent) and wrap_half_extent > 0.0

func _add_to_cell(entity_id: StringName, cell: Vector2i) -> void:
    var bucket: Dictionary = _cells.get(cell, {})
    bucket[entity_id] = true
    _cells[cell] = bucket

func _remove_from_cell(entity_id: StringName, cell: Vector2i) -> void:
    if not _cells.has(cell):
        return
    var bucket: Dictionary = _cells[cell]
    bucket.erase(entity_id)
    if bucket.is_empty():
        _cells.erase(cell)
    else:
        _cells[cell] = bucket
