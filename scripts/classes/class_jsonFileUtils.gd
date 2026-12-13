# res://scripts/Utilities/class_JsonFileUtils.gd
class_name JsonFileUtils

static func read_json_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("JSON file does not exist: %s" % path)
		return null
	
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Failed to open file for reading: %s" % path)
		return null
	
	var text := file.get_as_text()
	file.close()
	
	var json := JSON.new()
	var err := json.parse(text)
	if err != OK:
		push_error(
			"Failed to parse JSON in %s at line %d: %s" %
			[path, json.get_error_line(), json.get_error_message()]
		)
		return null
	
	return json.data

## Convert an Array of [x, y] arrays from JSON into Array[Vector2]
static func array_to_vector2_list(_array: Array) -> Array[Vector2]:
	var all_vec: Array[Vector2] = []
	for vec in _array:
		all_vec.append(Vector2(vec[0], vec[1]))
	return all_vec

## Convert an Array of [x, y] arrays from JSON into Array[Vector2i]
static func array_list_to_list_vector2(_array: Array) -> Array[Vector2i]:
	var all_vec: Array[Vector2i] = []
	for vec in _array:
		all_vec.append(Vector2i(vec[0], vec[1]))
	return all_vec

## Convert Array[Vector2] into JSON-serializable [[x, y], ...] arrays
static func vector2_list_to_array(vectors: Array[Vector2]) -> Array:
	var result: Array = []
	for v in vectors:
		result.append([v.x, v.y])
	return result

## Convert Array[Vector3] into JSON-serializable [[x, y, z], ...] arrays
static func vector3_list_to_array(vectors: Array) -> Array:
	var result: Array = []
	for v: Vector3 in vectors:
		result.append([v.x, v.y, v.z])
	return result

## Convert an Array of [x, y, z] arrays from JSON into Array[Vector3]
static func array_to_vector3_list(_array: Array) -> Array[Vector3]:
	var all_vec: Array[Vector3] = []
	for vec in _array:
		all_vec.append(Vector3(vec[0], vec[1], vec[2]))
	return all_vec

## Serialize Dictionary[Vector2i, Array[Vector3]] -> Dictionary[String, Array] for JSON
static func cells_dict_to_json(cells: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for cell_loc: Vector2i in cells:
		var key := "%d,%d" % [cell_loc.x, cell_loc.y]
		out[key] = vector3_list_to_array(cells[cell_loc])
	return out

## Deserialize Dictionary[String, Array] from JSON -> Dictionary[Vector2i, Array[Vector3]]
static func json_to_cells_dict(raw_cells: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for key: String in raw_cells:
		# Handles both "0,0" and "(0, 0)" formats safely
		var parts := key.trim_prefix("(").trim_suffix(")").split(",")
		var cell_loc := Vector2i(int(parts[0].strip_edges()), int(parts[1].strip_edges()))
		out[cell_loc] = array_to_vector3_list(raw_cells[key])
	return out

## Write data to the json file.
## Pass indent = "" for a single-line compact file, or "\t" for formatted output.
## Set inline_small_arrays = true to keep [x, y] and [x, y, z] arrays on one line when indented.
static func write_json_file(path: String, data: Variant, indent: String = "", inline_small_arrays: bool = true) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Failed to open file for writing: %s" % path)
		return false

	var json_text := JSON.stringify(data, indent)
	
	# Optional: If indented, collapse 2- and 3-element numeric arrays onto a single line
	if indent != "" and inline_small_arrays:
		var r3 := RegEx.new()
		r3.compile("\\[\\s*(-?\\d+(?:\\.\\d+)?),\\s*(-?\\d+(?:\\.\\d+)?),\\s*(-?\\d+(?:\\.\\d+)?)\\s*\\]")
		json_text = r3.sub(json_text, "[$1, $2, $3]", true)
		
		var r2 := RegEx.new()
		r2.compile("\\[\\s*(-?\\d+(?:\\.\\d+)?),\\s*(-?\\d+(?:\\.\\d+)?)\\s*\\]")
		json_text = r2.sub(json_text, "[$1, $2]", true)

	file.store_string(json_text)
	file.close()
	return true
