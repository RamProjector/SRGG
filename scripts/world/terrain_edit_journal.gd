class_name SeedriftTerrainEditJournal
extends RefCounted
## Canonical, deterministic edit records. Geometry interpretation remains a separate field concern.

const SCHEMA_VERSION := 1
const MAX_OPERATIONS := 10000
const SPATIAL_CELL_SIZE := 8.0
const MAX_CELLS_PER_EDIT := 64
const MAX_QUERY_CELLS := 4096
const MIN_SUPPORT_RADIUS := 0.001
const MAX_SUPPORT_RADIUS := 4096.0
const MAX_ABS_STRENGTH := 4096.0
const MIN_FALLOFF_EXPONENT := 0.25
const MAX_FALLOFF_EXPONENT := 8.0

enum OperationKind {
	DISPLACE,
	CARVE,
	FILL,
	FLATTEN,
	FRACTURE,
	MATERIAL_OVERRIDE,
}

var _records: Array[Dictionary] = []
var _id_to_index: Dictionary = {}
var _revision := 0
var _next_sequence := 0
var _spatial_cells: Dictionary = {}
var _overflow_indices: Array[int] = []

func get_revision() -> int:
	return _revision

func get_edit_count() -> int:
	return _records.size()

func add_edit(
	edit_id: StringName,
	kind: int,
	center: Vector3,
	support_radius: float,
	strength: float,
	falloff_exponent: float = 2.0
) -> bool:
	if _records.size() >= MAX_OPERATIONS or edit_id == &"" or _id_to_index.has(edit_id):
		return false
	if kind < OperationKind.DISPLACE or kind > OperationKind.MATERIAL_OVERRIDE:
		return false
	if not _is_finite_vector(center) or not is_finite(support_radius) or not is_finite(strength) or not is_finite(falloff_exponent):
		return false
	if support_radius < MIN_SUPPORT_RADIUS or support_radius > MAX_SUPPORT_RADIUS:
		return false
	if absf(strength) > MAX_ABS_STRENGTH or falloff_exponent < MIN_FALLOFF_EXPONENT or falloff_exponent > MAX_FALLOFF_EXPONENT:
		return false
	var record := {
		"id": edit_id,
		"kind": kind,
		"center": center,
		"support_radius": support_radius,
		"strength": strength,
		"falloff_exponent": falloff_exponent,
		"sequence": _next_sequence,
		"active": true,
	}
	_id_to_index[edit_id] = _records.size()
	_records.append(record)
	_index_record(_records.size() - 1)
	_next_sequence += 1
	_revision += 1
	return true

## Retains the canonical record so undo never reuses an identity or sequence number.
func set_edit_active(edit_id: StringName, active: bool) -> bool:
	if not _id_to_index.has(edit_id):
		return false
	var index := int(_id_to_index[edit_id])
	var record: Dictionary = _records[index]
	if bool(record.get("active", false)) == active:
		return false
	record["active"] = active
	_records[index] = record
	_revision += 1
	return true

func has_edit(edit_id: StringName) -> bool:
	return _id_to_index.has(edit_id)

func query_candidates(position: Vector3, query_radius: float = 0.0) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not _is_finite_vector(position) or not is_finite(query_radius) or query_radius < 0.0:
		return result
	if query_radius > SPATIAL_CELL_SIZE * 8.0 or maxf(absf(position.x), maxf(absf(position.y), absf(position.z))) > 100000000.0:
		return _query_candidates_linear(position, query_radius)
	var minimum_cell := _cell_for_position(position - Vector3.ONE * query_radius)
	var maximum_cell := _cell_for_position(position + Vector3.ONE * query_radius)
	var query_cell_count := _cell_count(minimum_cell, maximum_cell)
	if query_cell_count > MAX_QUERY_CELLS:
		return _query_candidates_linear(position, query_radius)
	var candidate_indices: Dictionary = {}
	for index in _overflow_indices:
		candidate_indices[index] = true
	for x in range(minimum_cell.x, maximum_cell.x + 1):
		for y in range(minimum_cell.y, maximum_cell.y + 1):
			for z in range(minimum_cell.z, maximum_cell.z + 1):
				var cell_key := Vector3i(x, y, z)
				var cell_indices: Array = _spatial_cells.get(cell_key, [])
				for index in cell_indices:
					candidate_indices[int(index)] = true
	var ordered_indices: Array[int] = []
	for index in candidate_indices:
		ordered_indices.append(int(index))
	ordered_indices.sort()
	for index in ordered_indices:
		var record: Dictionary = _records[index]
		if not bool(record.get("active", false)):
			continue
		var center: Vector3 = record["center"]
		var combined_radius := float(record["support_radius"]) + query_radius
		if center.distance_squared_to(position) <= combined_radius * combined_radius:
			result.append(record.duplicate(true))
	return result

## Returns structural counters for the derived index. Byte estimates are
## intentionally omitted: Godot Dictionary/Array allocator overhead is runtime-
## and platform-dependent, so counting logical references is more honest.
func get_spatial_index_stats() -> Dictionary:
	var reference_count := 0
	for cell_indices in _spatial_cells.values():
		reference_count += cell_indices.size()
	return {
		"record_count": _records.size(),
		"cell_count": _spatial_cells.size(),
		"cell_record_references": reference_count,
		"overflow_record_count": _overflow_indices.size(),
		"active_record_count": _count_active_records(),
		"cell_size": SPATIAL_CELL_SIZE,
		"max_cells_per_edit": MAX_CELLS_PER_EDIT,
	}

func _count_active_records() -> int:
	var count := 0
	for record in _records:
		if bool(record.get("active", false)):
			count += 1
	return count

func _query_candidates_linear(position: Vector3, query_radius: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for record in _records:
		if not bool(record.get("active", false)):
			continue
		var center: Vector3 = record["center"]
		var combined_radius := float(record["support_radius"]) + query_radius
		if center.distance_squared_to(position) <= combined_radius * combined_radius:
			result.append(record.duplicate(true))
	return result

func _cell_for_position(position: Vector3) -> Vector3i:
	return Vector3i(
		floori(position.x / SPATIAL_CELL_SIZE),
		floori(position.y / SPATIAL_CELL_SIZE),
		floori(position.z / SPATIAL_CELL_SIZE)
	)

func _cell_count(minimum_cell: Vector3i, maximum_cell: Vector3i) -> int:
	return (maximum_cell.x - minimum_cell.x + 1) * (maximum_cell.y - minimum_cell.y + 1) * (maximum_cell.z - minimum_cell.z + 1)

func _index_record(index: int) -> void:
	var record: Dictionary = _records[index]
	var center: Vector3 = record["center"]
	var radius := float(record["support_radius"])
	if maxf(absf(center.x), maxf(absf(center.y), absf(center.z))) > 100000000.0:
		_overflow_indices.append(index)
		return
	var minimum_cell := _cell_for_position(center - Vector3.ONE * radius)
	var maximum_cell := _cell_for_position(center + Vector3.ONE * radius)
	if _cell_count(minimum_cell, maximum_cell) > MAX_CELLS_PER_EDIT:
		_overflow_indices.append(index)
		return
	for x in range(minimum_cell.x, maximum_cell.x + 1):
		for y in range(minimum_cell.y, maximum_cell.y + 1):
			for z in range(minimum_cell.z, maximum_cell.z + 1):
				var cell_key := Vector3i(x, y, z)
				if not _spatial_cells.has(cell_key):
					_spatial_cells[cell_key] = []
				var cell_indices: Array = _spatial_cells[cell_key]
				cell_indices.append(index)


## Evaluates only DISPLACE records. CARVE/FILL/FLATTEN/ FRACTURE semantics
## are intentionally deferred until the field's topology contract is validated.
func evaluate_displacement(position: Vector3) -> float:
	if not _is_finite_vector(position):
		return 0.0
	var displacement := 0.0
	for record in query_candidates(position):
		if int(record.get("kind", -1)) != OperationKind.DISPLACE:
			continue
		var center: Vector3 = record["center"]
		var radius := float(record["support_radius"])
		var normalized_distance := center.distance_to(position) / radius
		if normalized_distance >= 1.0:
			continue
		var influence := pow(1.0 - normalized_distance, float(record["falloff_exponent"]))
		displacement += float(record["strength"]) * influence
	return displacement

func snapshot() -> Dictionary:
	var serialized_records: Array[Dictionary] = []
	for record in _records:
		var center: Vector3 = record["center"]
		serialized_records.append({
			"id": String(record["id"]),
			"kind": int(record["kind"]),
			"center": [center.x, center.y, center.z],
			"support_radius": float(record["support_radius"]),
			"strength": float(record["strength"]),
			"falloff_exponent": float(record["falloff_exponent"]),
			"sequence": int(record["sequence"]),
			"active": bool(record["active"]),
		})
	return {
		"schema_version": SCHEMA_VERSION,
		"revision": _revision,
		"next_sequence": _next_sequence,
		"records": serialized_records,
	}

## Restore is transactional: invalid input leaves the current journal untouched.
func restore(data: Dictionary) -> bool:
	if not _is_integral_number(data.get("schema_version", null)) or int(data.get("schema_version", -1)) != SCHEMA_VERSION:
		return false
	var incoming: Variant = data.get("records", null)
	if typeof(incoming) != TYPE_ARRAY or incoming.size() > MAX_OPERATIONS:
		return false
	var revision_value: Variant = data.get("revision", null)
	var next_sequence_value: Variant = data.get("next_sequence", null)
	if not _is_integral_number(revision_value) or not _is_integral_number(next_sequence_value):
		return false
	var revision := int(revision_value)
	var next_sequence := int(next_sequence_value)
	if revision < incoming.size() or next_sequence != incoming.size():
		return false
	var candidate := SeedriftTerrainEditJournal.new()
	for record_index in range(incoming.size()):
		var item: Variant = incoming[record_index]
		if typeof(item) != TYPE_DICTIONARY:
			return false
		var record: Dictionary = item
		var required_keys := ["id", "kind", "center", "support_radius", "strength", "falloff_exponent", "sequence", "active"]
		for key in required_keys:
			if not record.has(key):
				return false
		if typeof(record["id"]) != TYPE_STRING or not _is_integral_number(record["kind"]):
			return false
		if not _is_integral_number(record["sequence"]) or int(record["sequence"]) != record_index:
			return false
		if typeof(record["active"]) != TYPE_BOOL:
			return false
		var center_data: Variant = record["center"]
		if typeof(center_data) != TYPE_ARRAY or center_data.size() != 3:
			return false
		if not _is_numeric(center_data[0]) or not _is_numeric(center_data[1]) or not _is_numeric(center_data[2]):
			return false
		if not _is_numeric(record["support_radius"]) or not _is_numeric(record["strength"]) or not _is_numeric(record["falloff_exponent"]):
			return false
		var center := Vector3(float(center_data[0]), float(center_data[1]), float(center_data[2]))
		var edit_id := StringName(record["id"])
		if not candidate.add_edit(
			edit_id,
			int(record["kind"]),
			center,
			float(record["support_radius"]),
			float(record["strength"]),
			float(record["falloff_exponent"])
		):
			return false
		var candidate_index := candidate._records.size() - 1
		var candidate_record: Dictionary = candidate._records[candidate_index]
		candidate_record["active"] = bool(record["active"])
		candidate._records[candidate_index] = candidate_record
	candidate._next_sequence = next_sequence
	candidate._revision = revision
	_records = candidate._records
	_id_to_index = candidate._id_to_index
	_spatial_cells = candidate._spatial_cells
	_overflow_indices = candidate._overflow_indices
	_revision = candidate._revision
	_next_sequence = candidate._next_sequence
	return true

## JSON.parse_string may decode integral JSON tokens as floats. Accept only
## finite, exactly integral values within the IEEE-754 exact integer range.
func _is_integral_number(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT or not is_finite(value):
		return false
	return absf(value) <= 9007199254740991.0 and is_equal_approx(value, roundf(value))

func _is_numeric(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT

func _is_finite_vector(value: Vector3) -> bool:
	return is_finite(value.x) and is_finite(value.y) and is_finite(value.z)
