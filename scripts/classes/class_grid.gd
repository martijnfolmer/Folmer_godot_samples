# res://scripts/utilities/class_grid.gd

## A 2D data grid using a flat 1D array. Used for cells and such
## [br][br]
## Manages cell storage, bounds checking, and spatial queries (lines, square/Chebyshev ranges, and diamond/Manhattan disks).
## Supports bidirectional conversion between grid cell coordinates ([code]Vector2i[/code]) and world pixel space ([code]Vector2[/code]),
## and caches shared neighbor lookup tables across grid instances of identical dimensions.
## [br][br]
## [b]Method Index:[/b][br]
## • [b]Initialization & Resizing:[/b] [code]_init[/code] (creates grid), [code]resize_grid[/code] (resizes and populates grid), [code]_build_lookup_tables[/code] (builds/caches neighbor lookup tables)[br]
## • [b]Grid Duplication:[/b] [code]copy_to[/code] (copies dimensions, pixel mapping, and values to another grid)[br]
## • [b]Coordinate Conversion:[/b] [code]set_pixel_coordinates[/code] (sets world bounds and cell size), [code]get_rect_pix[/code] (cell pixel [code]Rect2[/code]), [code]get_center_pix[/code] (cell center pixel [code]Vector2[/code]), [code]pix_world_to_grid[/code] (pixel to cell coordinate), [code]is_world_pos_in_bounds[/code] (checks if pixel is inside valid cell)[br]
## • [b]Writing Cells:[/b] [code]reset_grid[/code] (fills entire grid), [code]set_cell[/code] (sets single cell value), [code]set_region[/code] (fills rectangular cell region)[br]
## • [b]Reading Cells, Rows & Columns:[/b] [code]get_cell[/code] (reads single cell), [code]get_row_values[/code] (all values in row), [code]get_column_values[/code] (all values in column), [code]get_row_coor[/code] (all coordinates in row), [code]get_column_coor[/code] (all coordinates in column)[br]
## • [b]Line Queries:[/b] [code]get_line_cells_locs[/code] (Bresenham coordinates without bounds check), [code]get_line_cells_vals[/code] (values along line), [code]get_line_coordinates[/code] (in-bounds Bresenham coordinates), [code]get_line_values_grid_coor[/code] (in-bounds values from grid coords), [code]get_line_values_pix_coor[/code] (in-bounds values from world pixels)[br]
## • [b]Neighbor Queries:[/b] [code]get_border_values[/code] (neighbor cell values), [code]get_border_coordinates[/code] (valid neighbors from custom offsets), [code]get_border_coordinates_cell_coor[/code] (valid neighbors from raw x/y and custom offsets), [code]get_border_coordinates_fast[/code] (cached neighbor coordinates), [code]get_border_coordinates_cell_coor_fast[/code] (cached neighbor coordinates from raw x/y)[br]
## • [b]Range & Shape Queries:[/b] [code]get_cell_locs_in_square_range[/code] (Chebyshev ring coordinates), [code]get_cell_vals_in_square_range[/code] (Chebyshev ring values), [code]get_tiles_diamond_between_distances[/code] (Manhattan ring coordinates), [code]get_diamond_tiles[/code] (filled Manhattan diamond coordinates), [code]get_disk_border_coordinates[/code] (outer Manhattan perimeter), [code]is_within_range[/code] (checks Chebyshev or Manhattan distance between two cells)[br]
## • [b]Helpers & Debugging:[/b] [code]is_in_bounds[/code] (bounds check), [code]get_index[/code] (2D [code]Vector2i[/code] to 1D index), [code]get_index_coor[/code] (raw x/y to 1D index), [code]print_grid[/code] (prints grid to console)
class_name Grid


#region Grid Dimensions & Storage
## number of cells in the width
var grid_width_cells: int = 0
## number of cells in height
var grid_height_cells: int = 0
## grid_width_cells * grid_height_cells
var grid_size: int
## Each grid as a 1d array
var grid: Array = []
## Bounding rectangle in cell coordinates
var grid_rect: Rect2i
#endregion


#region World Pixel Mapping & Visuals
## global coordinates of the top left of the grid
var topLeft: Vector2
## global coordinates of the bottomright of the grid
var bottomRight: Vector2
## pixel size of each individual cell
var cellSize: Vector2

@export var grid_color: Color = Color(0.225, 0.608, 0.0, 1.0)
@export var grid_line_width: float = 3.0
#endregion


#region Neighbor Constants & Lookup Caches
const BORDER_COOR_NO_DIAGONAL: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(0, -1),
	Vector2i(-1, 0),
	Vector2i(0, 1),
]

const BORDER_COOR_ONLY_DIAGONAL: Array[Vector2i] = [
	Vector2i(1, -1),
	Vector2i(-1, -1),
	Vector2i(-1, 1),
	Vector2i(1, 1),
]

const BORDER_COOR_ALL: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(0, -1),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(1, -1),
	Vector2i(-1, -1),
	Vector2i(-1, 1),
	Vector2i(1, 1),
]

var _neighbor_lookup_no_diag_1D: Array[Array] = []
var _neighbor_lookup_all_1D: Array[Array] = []
var _neighbor_lookup_no_diag_2D: Array[Array] = []
var _neighbor_lookup_all_2D: Array[Array] = []

static var _shared_neighbor_lookups: Dictionary = {}
#endregion


#region Initialization & Resizing
## Initialize a new Grid instance with the specified dimensions and default cell value
## [br][br]
## [param width] ([code]int[/code]): initial grid width in cells[br]
## [param height] ([code]int[/code]): initial grid height in cells[br]
## [param default_value] ([code]Variant[/code]): the default value to populate cells with
## [br][br]
## [u]returns[/u]: ([code]void[/code])
func _init(width: int = 1, height: int = 1, default_value: Variant = null) -> void:
	resize_grid(width, height, default_value)

## Change the size of the grid
## [br][br]
## [param width] ([code]int[/code]): new grid width in cells[br]
## [param height] ([code]int[/code]): new grid height in cells[br]
## [param default_value] ([code]Variant[/code]): the default value to populate new cells with
## [br][br]
## [u]returns[/u]: ([code]void[/code])
func resize_grid(width: int, height: int, default_value: Variant = null) -> void:
	grid_width_cells = width
	grid_height_cells = height
	grid_size = grid_width_cells * grid_height_cells
	
	grid.resize(grid_size)
	
	for i in range(grid_size):
		grid[i] = default_value
	
	_build_lookup_tables()
	
	grid_rect = Rect2i(0, 0, width, height)

## Create lookup tables for our border values
## [br][br]
## [u]returns[/u]: ([code]void[/code])
func _build_lookup_tables() -> void:
	var key := "%d_%d" % [grid_width_cells, grid_height_cells]
	if _shared_neighbor_lookups.has(key):
		var shared: Dictionary = _shared_neighbor_lookups[key]
		_neighbor_lookup_no_diag_1D = shared["no_diag_1D"]
		_neighbor_lookup_no_diag_2D = shared["no_diag_2D"]
		_neighbor_lookup_all_1D = shared["all_1D"]
		_neighbor_lookup_all_2D = shared["all_2D"]
		return
	
	_neighbor_lookup_no_diag_1D.resize(grid_size)
	_neighbor_lookup_no_diag_2D.resize(grid_size)
	_neighbor_lookup_all_1D.resize(grid_size)
	_neighbor_lookup_all_2D.resize(grid_size)
	
	for y in range(grid_height_cells):
		for x in range(grid_width_cells):
			var index: int = x + y * grid_width_cells
			
			var valid_no_diag: Array[int] = []
			var valid_all: Array[int] = []
			var valid_no_diag_2D: Array[Vector2i] = []
			var valid_all_2D: Array[Vector2i] = []
			
			for offset in BORDER_COOR_NO_DIAGONAL:
				var nx: int = x + offset.x
				var ny: int = y + offset.y
				if nx >= 0 and ny >= 0 and nx < grid_width_cells and ny < grid_height_cells:
					valid_no_diag.append(nx + ny * grid_width_cells)
					valid_no_diag_2D.append(Vector2i(nx, ny))
			
			for offset in BORDER_COOR_ALL:
				var nx: int = x + offset.x
				var ny: int = y + offset.y
				if nx >= 0 and ny >= 0 and nx < grid_width_cells and ny < grid_height_cells:
					valid_all.append(nx + ny * grid_width_cells)
					valid_all_2D.append(Vector2i(nx, ny))
			
			_neighbor_lookup_no_diag_1D[index] = valid_no_diag
			_neighbor_lookup_no_diag_2D[index] = valid_no_diag_2D
			_neighbor_lookup_all_1D[index] = valid_all
			_neighbor_lookup_all_2D[index] = valid_all_2D
		
	_shared_neighbor_lookups[key] = {
		"no_diag_1D": _neighbor_lookup_no_diag_1D,
		"no_diag_2D": _neighbor_lookup_no_diag_2D,
		"all_1D": _neighbor_lookup_all_1D,
		"all_2D": _neighbor_lookup_all_2D
	}
#endregion


#region Grid Duplication
## Copy all settings and values to another grid
## [br][br]
## [param other_grid] ([code]Grid[/code]): the target grid to copy to[br]
## [param resize_grid_before_copy] ([code]bool[/code]): true to resize the target grid before copying false otherwise
## [br][br]
## [u]returns[/u]: ([code]void[/code])
func copy_to(other_grid: Grid, resize_grid_before_copy: bool = false):
	if resize_grid_before_copy:
		other_grid.resize_grid(grid_width_cells, grid_height_cells)
	other_grid.set_pixel_coordinates(topLeft, bottomRight, cellSize)
	other_grid.grid_width_cells = grid_width_cells
	other_grid.grid_height_cells = grid_height_cells
	other_grid.grid_size = grid_size
	other_grid.grid = grid.duplicate()
#endregion


#region World Pixel & Cell Coordinate Conversion
## Set the intrinsic pixel coordinates of the grid
## [br][br]
## [param top_left] ([code]Vector2[/code]): the top left coordinate of the grid in pixels[br]
## [param bottom_right] ([code]Vector2[/code]): the bottom right coordinate of the grid in pixels[br]
## [param cell_size] ([code]Vector2[/code]): the size of each cell in pixels
## [br][br]
## [u]returns[/u]: ([code]void[/code])
func set_pixel_coordinates(top_left: Vector2, bottom_right: Vector2, cell_size: Vector2):
	cellSize = cell_size
	bottomRight = bottom_right
	topLeft = top_left

## Gets the pixel coordinates of a certain index returning a rect
## [br][br]
## [param pos] ([code]Vector2i[/code]): the grid position
## [br][br]
## [u]returns[/u]: ([code]Rect2[/code]): the bounding rectangle of the cell in pixels
func get_rect_pix(pos: Vector2i) -> Rect2:
	if topLeft == null:
		push_error("Grid.topLeft is not set")
	if cellSize == null:
		push_error("Grid.topLeft is not set")
	if not is_in_bounds(pos):
		push_error("Grid.get_cell: position out of bounds: %s" % pos)

	var x1 = topLeft.x + cellSize.x * pos.x
	var y1 = topLeft.y + cellSize.y * pos.y
	var x2 = x1 + cellSize.x
	var y2 = y1 + cellSize.y
	return Rect2(x1, y1, x2 - x1, y2 - y1)

## Get the center pixel coordinates of a specific cell
## [br][br]
## [param pos] ([code]Vector2i[/code]): the grid position
## [br][br]
## [u]returns[/u]: ([code]Vector2[/code]): the center of the cell in pixels
func get_center_pix(pos: Vector2i) -> Vector2:
	if topLeft == null:
		push_error("Grid.topLeft is not set")
	if cellSize == null:
		push_error("Grid.topLeft is not set")
	if not is_in_bounds(pos):
		push_error("Grid.get_cell: position out of bounds: %s" % pos)

	var x1 = topLeft.x + cellSize.x * pos.x
	var y1 = topLeft.y + cellSize.y * pos.y
	var x2 = x1 + cellSize.x
	var y2 = y1 + cellSize.y
	return Vector2((x1 + x2) / 2, (y1 + y2) / 2)

## Take a world coordinate and find its grid coordinate
## [br][br]
## [param pos] ([code]Vector2[/code]): the world position in pixels
## [br][br]
## [u]returns[/u]: ([code]Vector2i[/code]): the corresponding grid coordinate
func pix_world_to_grid(pos: Vector2) -> Vector2i:
	if topLeft == null:
		push_error("Grid.topLeft is not set")
	if cellSize == null:
		push_error("Grid.topLeft is not set")

	var x := int(floor((pos.x - topLeft.x) / cellSize.x))
	var y := int(floor((pos.y - topLeft.y) / cellSize.y))
	return Vector2i(x, y)

## True if the world position maps to a valid cell (not merely inside the AABB strip past the last cell)
## [br][br]
## [param pos] ([code]Vector2[/code]): the coordinates of the position
## [br][br]
## [u]returns[/u]: ([code]bool[/code]): True if inside of the bounds false if not
func is_world_pos_in_bounds(pos: Vector2) -> bool:
	return is_in_bounds(pix_world_to_grid(pos))
#endregion


#region Writing Cells & Regions
## Set all values inside of a grid to a certain value
## [br][br]
## [param val] ([code]Variant[/code]): the value to set the whole grid to
## [br][br]
## [u]returns[/u]: ([code]void[/code])
func reset_grid(val: Variant = null) -> void:
	set_region(
		Vector2i(0, 0),
		Vector2i(grid_width_cells - 1, grid_height_cells - 1),
		val
	)

## Set value at position in the grid
## [br][br]
## [param pos] ([code]Vector2i[/code]): the grid position[br]
## [param val] ([code]Variant[/code]): the new value for the cell
## [br][br]
## [u]returns[/u]: ([code]bool[/code]): True if successful false if out of bounds
func set_cell(pos: Vector2i, val: Variant) -> bool:
	if not is_in_bounds(pos):
		push_error("Grid.set_cell: position out of bounds: %s" % pos)
		return false

	grid[get_index(pos)] = val
	return true

## Set a specific region of the grid to a certain value inclusive
## [br][br]
## [param top_left] ([code]Vector2i[/code]): top left cell coordinate[br]
## [param bottom_right] ([code]Vector2i[/code]): bottom right cell coordinate[br]
## [param val] ([code]Variant[/code]): the value to assign to this region
## [br][br]
## [u]returns[/u]: ([code]void[/code])
func set_region(top_left: Vector2i, bottom_right: Vector2i, val: Variant) -> void:
	var start_x: int = max(0, top_left.x)
	var start_y: int = max(0, top_left.y)
	var end_x: int = min(grid_width_cells - 1, bottom_right.x)
	var end_y: int = min(grid_height_cells - 1, bottom_right.y)
	
	for y in range(start_y, end_y + 1):
		for x in range(start_x, end_x + 1):
			grid[x + y * grid_width_cells] = val
#endregion


#region Reading Cells, Rows & Columns
## Get value at position in the grid
## [br][br]
## [param pos] ([code]Vector2i[/code]): the grid coordinate to fetch
## [br][br]
## [u]returns[/u]: ([code]Variant[/code]): the value at the cell or -1.0 if out of bounds
func get_cell(pos: Vector2i) -> Variant:
	if not is_in_bounds(pos):
		push_error("Grid.get_cell: position out of bounds: %s" % pos)
		return -1.0
	
	return grid[get_index(pos)]

## Get all cell values in a specific row
## [br][br]
## [param ycoor] ([code]int[/code]): the y coordinate (row index) of the grid
## [br][br]
## [u]returns[/u]: ([code]Array[/code]): an array of the values in that row
func get_row_values(ycoor: int) -> Array:
	if ycoor < 0 or ycoor >= grid_height_cells:
		push_error("Grid.get_row_values: y coordinate out of bounds: %s" % ycoor)
		return []
	
	var row_values: Array = []
	for x in range(grid_width_cells):
		row_values.append(grid[get_index_coor(x, ycoor)])
	
	return row_values

## Get all cell values in a specific column
## [br][br]
## [param xcoor] ([code]int[/code]): the x coordinate (column index) of the grid
## [br][br]
## [u]returns[/u]: ([code]Array[/code]): an array of the values in that column
func get_column_values(xcoor: int) -> Array:
	if xcoor < 0 or xcoor >= grid_width_cells:
		push_error("Grid.get_column_values: x coordinate out of bounds: %s" % xcoor)
		return []
	
	var col_values: Array = []
	for y in range(grid_height_cells):
		col_values.append(grid[get_index_coor(xcoor, y)])
	
	return col_values

## Get all coordinates in a specific row
## [br][br]
## [param ycoor] ([code]int[/code]): the y coordinate (row index) of the grid
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): an array of coordinates in that row
func get_row_coor(ycoor: int) -> Array[Vector2i]:
	if ycoor < 0 or ycoor >= grid_height_cells:
		push_error("Grid.get_row_coor: y coordinate out of bounds: %s" % ycoor)
		return []
	
	var row_coordinates: Array[Vector2i] = []
	for x in range(grid_width_cells):
		row_coordinates.append(Vector2i(x, ycoor))
	
	return row_coordinates

## Get all coordinates in a specific column
## [br][br]
## [param xcoor] ([code]int[/code]): the x coordinate (column index) of the grid
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): an array of coordinates in that column
func get_column_coor(xcoor: int) -> Array[Vector2i]:
	if xcoor < 0 or xcoor >= grid_width_cells:
		push_error("Grid.get_column_coor: x coordinate out of bounds: %s" % xcoor)
		return []
	
	var col_coordinates: Array[Vector2i] = []
	for y in range(grid_height_cells):
		col_coordinates.append(Vector2i(xcoor, y))
	
	return col_coordinates
#endregion


#region Neighbor Queries
## Get border cell values
## [br][br]
## [param pos] ([code]Vector2i[/code]): the center grid coordinate[br]
## [param allow_diagonal] ([code]bool[/code]): whether to include diagonal neighbors
## [br][br]
## [u]returns[/u]: ([code]Array[/code]): an array of the neighbor cell values
func get_border_values(pos: Vector2i, allow_diagonal: bool) -> Array:
	if not is_in_bounds(pos):
		push_error("Grid.get_border_values: position out of bounds: %s" % pos)
		return []
	
	var index: int = get_index(pos)
	var all_values: Array = []
	var neighbor_indices: Array = _neighbor_lookup_all_1D[index] if allow_diagonal else _neighbor_lookup_no_diag_1D[index]
	
	for n_index in neighbor_indices:
		all_values.append(grid[n_index])
		
	return all_values

## Get the coordinates of the border cells if they are in bounds of the grid
## [br][br]
## [param pos] ([code]Vector2i[/code]): the center grid coordinate[br]
## [param border_coor] ([code]Array[/code]): custom relative border coordinates to check
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): the valid in bounds coordinates
func get_border_coordinates(pos: Vector2i, border_coor: Array) -> Array[Vector2i]:
	var all_coordinates: Array[Vector2i] = []
	for coor in border_coor:
		if is_in_bounds(Vector2i(pos.x + coor.x, pos.y + coor.y)):
			all_coordinates.append(Vector2i(pos.x + coor.x, pos.y + coor.y))
	return all_coordinates

## Get the coordinates of the border cells if they are in bounds of the grid using raw integers
## [br][br]
## [param xcoor] ([code]int[/code]): the center grid x coordinate[br]
## [param ycoor] ([code]int[/code]): the center grid y coordinate[br]
## [param border_coor] ([code]Array[/code]): custom relative border coordinates to check
## [br][br]
## [u]returns[/u]: ([code]Array[/code]): the valid in bounds coordinates
func get_border_coordinates_cell_coor(xcoor: int, ycoor: int, border_coor: Array) -> Array:
	var all_coordinates: Array[Vector2i] = []
	for coor in border_coor:
		if is_in_bounds(Vector2i(xcoor + coor.x, ycoor + coor.y)):
			all_coordinates.append(Vector2i(xcoor + coor.x, ycoor + coor.y))
	return all_coordinates

## Get border coordinates quickly via lookup tables
## [br][br]
## [param pos] ([code]Vector2i[/code]): the center grid coordinate[br]
## [param allow_diagonal] ([code]bool[/code]): true to include diagonal coordinates
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): an array of the valid neighbor coordinates
func get_border_coordinates_fast(pos: Vector2i, allow_diagonal: bool) -> Array[Vector2i]:
	if not is_in_bounds(pos):
		push_error("Grid.get_border_coordinates_fast: position out of bounds: %s" % pos)
		return []
	
	var index: int = get_index(pos)
	return _neighbor_lookup_all_2D[index] if allow_diagonal else _neighbor_lookup_no_diag_2D[index]

## Get border coordinates quickly via lookup tables using raw integers
## [br][br]
## [param xcoor] ([code]int[/code]): the center grid x coordinate[br]
## [param ycoor] ([code]int[/code]): the center grid y coordinate[br]
## [param allow_diagonal] ([code]bool[/code]): true to include diagonal coordinates
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): an array of the valid neighbor coordinates
func get_border_coordinates_cell_coor_fast(xcoor: int, ycoor: int, allow_diagonal: bool) -> Array[Vector2i]:
	if not is_in_bounds(Vector2i(xcoor, ycoor)):
		push_error("Grid.get_border_coordinates_cell_coor_fast: position out of bounds: %s" % Vector2i(xcoor, ycoor))
		return []
	
	var index: int = xcoor + ycoor * grid_width_cells
	return _neighbor_lookup_all_2D[index] if allow_diagonal else _neighbor_lookup_no_diag_2D[index]
#endregion


#region Line Queries
## Get all cell coordinates in a line between start_loc and end_loc
## [br][br]
## [param start_loc] ([code]Vector2i[/code]): the start location[br]
## [param end_loc] ([code]Vector2i[/code]): the end location
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): an array of all the cell coordinates in a line between and including start_loc and end_loc
func get_line_cells_locs(start_loc: Vector2i, end_loc: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var current_loc = start_loc
	var dx = abs(end_loc.x - start_loc.x)
	var dy = -abs(end_loc.y - start_loc.y)
	var sx = 1 if start_loc.x < end_loc.x else -1
	var sy = 1 if start_loc.y < end_loc.y else -1
	var err = dx + dy
	
	while true:
		cells.append(current_loc)
		if current_loc == end_loc:
			break
		var e2 = 2 * err
		if e2 >= dy:
			err += dy
			current_loc.x += sx
		if e2 <= dx:
			err += dx
			current_loc.y += sy
			
	return cells

## Get all cell values in a line between start_loc and end_loc
## [br][br]
## [param start_loc] ([code]Vector2i[/code]): the start location[br]
## [param end_loc] ([code]Vector2i[/code]): the end location
## [br][br]
## [u]returns[/u]: ([code]Array[Variant][/code]): an array of all the cell values between and including start_loc and end_loc in a line
func get_line_cells_vals(start_loc: Vector2i, end_loc: Vector2i) -> Array[Vector2i]:
	var all_cell_locs: Array[Vector2i] = get_line_cells_locs(start_loc, end_loc)
	var all_cell_vals: Array[Variant] = []
	for loc in all_cell_locs:
		all_cell_vals.append(get_cell(loc))
	
	return all_cell_vals

## Cell values along the discrete line from pos1 to pos2 inclusive order based on world coordinates
## [br][br]
## [param pos1] ([code]Vector2[/code]): starting world coordinate in pixels[br]
## [param pos2] ([code]Vector2[/code]): ending world coordinate in pixels
## [br][br]
## [u]returns[/u]: ([code]Array[/code]): all valid grid values along the line
func get_line_values_pix_coor(pos1: Vector2, pos2: Vector2) -> Array:
	var cellCoor1: Vector2i = pix_world_to_grid(pos1)
	var cellCoor2: Vector2i = pix_world_to_grid(pos2)
	return get_line_values_grid_coor(cellCoor1, cellCoor2)

## Cell values along the discrete line from pos1 to pos2 inclusive order based on grid coordinates
## [br][br]
## [param pos1] ([code]Vector2i[/code]): starting grid coordinate[br]
## [param pos2] ([code]Vector2i[/code]): ending grid coordinate
## [br][br]
## [u]returns[/u]: ([code]Array[/code]): all valid grid values along the line
func get_line_values_grid_coor(pos1: Vector2i, pos2: Vector2i) -> Array:
	var all_values: Array = []
	
	for coor in get_line_coordinates(pos1, pos2):
		all_values.append(get_cell(coor))
	
	return all_values

## Integer Bresenham line from pos1 to pos2 inclusive in traversal order returning only in bounds cells
## [br][br]
## [param pos1] ([code]Vector2i[/code]): starting grid coordinate[br]
## [param pos2] ([code]Vector2i[/code]): ending grid coordinate
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): all valid grid coordinates along the line
func get_line_coordinates(pos1: Vector2i, pos2: Vector2i) -> Array[Vector2i]:
	var all_coordinates: Array[Vector2i] = []
	var x0: int = pos1.x
	var y0: int = pos1.y
	var x1: int = pos2.x
	var y1: int = pos2.y
	var dx: int = absi(x1 - x0)
	var dy: int = -absi(y1 - y0)
	var sx: int = signi(x1 - x0)
	var sy: int = signi(y1 - y0)
	var err: int = dx + dy
	
	while true:
		var p := Vector2i(x0, y0)
		if is_in_bounds(p):
			all_coordinates.append(p)
		if x0 == x1 and y0 == y1:
			break
		var e2: int = err + err
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy
	
	return all_coordinates
#endregion


#region Range & Shape Queries
## Get all of the cell locations around a position, between min_radius and max_radius using a square (Chebyshev) shape within bounds
## [br][br]
## [param pos] ([code]Vector2i[/code]): the center grid coordinate[br]
## [param min_radius] ([code]int[/code]): the minimum Chebyshev radius (inclusive)[br]
## [param max_radius] ([code]int[/code]): the maximum Chebyshev radius (inclusive)
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): an array of valid grid coordinates within the square ring
func get_cell_locs_in_square_range(pos: Vector2i, min_radius: int, max_radius: int) -> Array[Vector2i]:
	if not is_in_bounds(pos):
		push_error("Grid.get_cell_locs_in_square_range: position out of bounds: %s" % pos)
		return []
	
	if min_radius < 0 or max_radius < min_radius:
		push_error("Grid.get_cell_locs_in_square_range: invalid radii min: %s, max: %s" % [min_radius, max_radius])
		return []
		
	var tiles: Array[Vector2i] = []
	
	var x1: int = max(0, pos[0] - max_radius)
	var y1: int = max(0, pos[1] - max_radius)
	var x2: int = min(grid_width_cells - 1, pos[0] + max_radius)
	var y2: int = min(grid_height_cells - 1, pos[1] + max_radius)
	for x in range(x1, x2 + 1):
		for y in range(y1, y2 + 1):
			var diffx = absi(pos[0] - x)
			var diffy = absi(pos[1] - y)
			var dist = maxi(diffx, diffy)
			if dist >= min_radius:
				tiles.append(Vector2i(x, y))
		
	return tiles

## Get all of the cell values around a position, between min_radius and max_radius using a square (Chebyshev) shape within bounds
## [br][br]
## [param pos] ([code]Vector2i[/code]): the center grid coordinate[br]
## [param min_radius] ([code]int[/code]): the minimum Chebyshev radius (inclusive)[br]
## [param max_radius] ([code]int[/code]): the maximum Chebyshev radius (inclusive)
## [br][br]
## [u]returns[/u]: ([code]Array[Variant][/code]): an array of cell values within the square ring
func get_cell_vals_in_square_range(pos: Vector2i, min_radius: int, max_radius: int) -> Array[Variant]:
	if not is_in_bounds(pos):
		push_error("Grid.get_cell_vals_in_square_range: position out of bounds: %s" % pos)
		return []
	
	if min_radius < 0 or max_radius < min_radius:
		push_error("Grid.get_cell_vals_in_square_range: invalid radii min: %s, max: %s" % [min_radius, max_radius])
		return []
	
	var all_locs: Array[Vector2i] = get_cell_locs_in_square_range(pos, min_radius, max_radius)
	var all_vals: Array[Variant] = []
	for loc in all_locs:
		all_vals.append(get_cell(loc))
	
	return all_vals

## Get tiles between min and max radius in a diamond (Manhattan) shape
## [br][br]
## [param pos] ([code]Vector2i[/code]): the center grid coordinate[br]
## [param min_radius] ([code]int[/code]): the minimum Manhattan distance (inclusive)[br]
## [param max_radius] ([code]int[/code]): the maximum Manhattan distance (inclusive)
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): an array of valid grid coordinates within the diamond ring
func get_tiles_diamond_between_distances(pos: Vector2i, min_radius: int, max_radius: int) -> Array[Vector2i]:
	if not is_in_bounds(pos):
		push_error("Grid.get_tiles_diamond_between_distances: position out of bounds: %s" % pos)
		return []
	
	if min_radius < 0 or max_radius < min_radius:
		push_error("Grid.get_tiles_diamond_between_distances: invalid radii min: %s, max: %s" % [min_radius, max_radius])
		return []
		
	var tiles: Array[Vector2i] = []
	
	for x in range(-max_radius, max_radius + 1):
		for y in range(-max_radius, max_radius + 1):
			var distance = abs(x) + abs(y)
			if distance >= min_radius and distance <= max_radius:
				var tile = Vector2i(pos.x + x, pos.y + y)
				if is_in_bounds(tile):
					tiles.append(tile)
					
	return tiles

## Get all tiles inside a filled diamond (Manhattan) shape where distance is less than or equal to radius
## [br][br]
## [param pos] ([code]Vector2i[/code]): the center grid coordinate[br]
## [param radius] ([code]int[/code]): the maximum Manhattan distance from the center (inclusive)
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): an array of valid grid coordinates inside the filled diamond
func get_diamond_tiles(pos: Vector2i, radius: int) -> Array[Vector2i]:
	if not is_in_bounds(pos):
		push_error("Grid.get_diamond_tiles: position out of bounds: %s" % pos)
		return []
	
	if radius < 0:
		push_error("Grid.get_diamond_tiles: radius must be 0 or higher: %s" % radius)
		return []
		
	var tiles: Array[Vector2i] = []
	
	for x in range(-radius, radius + 1):
		for y in range(-radius, radius + 1):
			if abs(x) + abs(y) <= radius:
				var tile = Vector2i(pos.x + x, pos.y + y)
				if is_in_bounds(tile):
					tiles.append(tile)
					
	return tiles

## Get tiles at an exact Manhattan radius distance away (the outer diamond perimeter)
## [br][br]
## [param pos] ([code]Vector2i[/code]): the center grid coordinate[br]
## [param radius] ([code]int[/code]): the exact Manhattan distance from the center
## [br][br]
## [u]returns[/u]: ([code]Array[Vector2i][/code]): an array of valid grid coordinates along the outer perimeter
func get_disk_border_coordinates(pos: Vector2i, radius: int) -> Array[Vector2i]:
	if not is_in_bounds(pos):
		push_error("Grid.get_disk_border_coordinates: position out of bounds: %s" % pos)
		return []
	
	if radius < 0:
		push_error("Grid.get_disk_border_coordinates: radius must be 0 or higher: %s" % radius)
		return []
	
	var border: Array[Vector2i] = []
	
	if radius == 0:
		border.append(pos)
		return border
	
	for i in range(radius):
		var edges = [
			Vector2i(pos.x + i, pos.y - radius + i), # Top-right edge
			Vector2i(pos.x + radius - i, pos.y + i), # Bottom-right edge
			Vector2i(pos.x - i, pos.y + radius - i), # Bottom-left edge
			Vector2i(pos.x - radius + i, pos.y - i)  # Top-left edge
		]
		
		for tile in edges:
			if is_in_bounds(tile):
				border.append(tile)
	
	return border

## Checks if a target coordinate is within a specific range (r1 to r2, inclusive) of a center coordinate
## [br][br]
## [param target_pos] ([code]Vector2i[/code]): The coordinate to check[br]
## [param center_pos] ([code]Vector2i[/code]): The origin coordinate[br]
## [param r1] ([code]int[/code]): The minimum range[br]
## [param r2] ([code]int[/code]): The maximum range[br]
## [param use_disk_range] ([code]bool[/code]): If true, uses disk distance (diamond shape, 4 cells at range 1). If false, uses shortest path (square shape, 8 cells at range 1)
## [br][br]
## [u]returns[/u]: ([code]bool[/code]): True if within bounds and within the specified range
func is_within_range(target_pos: Vector2i, center_pos: Vector2i, r1: int, r2: int, use_disk_range: bool = false) -> bool:
	if not is_in_bounds(target_pos) or not is_in_bounds(center_pos):
		return false
		
	var dx: int = absi(target_pos.x - center_pos.x)
	var dy: int = absi(target_pos.y - center_pos.y)
	var distance: int = 0
	
	# Calculate distance based on the requested range type
	if use_disk_range:
		# Manhattan distance (dx + dy)
		# At range 1, this checks the 4 cardinal directions (Up, Down, Left, Right)
		distance = dx + dy
	else:
		# Chebyshev distance (max(dx, dy))
		# At range 1, this checks all 8 surrounding cells including diagonals
		distance = maxi(dx, dy)
	
	# Check if the distance falls between r1 and r2 (inclusive)
	return distance >= r1 and distance <= r2
#endregion


#region Helpers
## Check whether a cell coordinate is inside the grid bounds
## [br][br]
## [param pos] ([code]Vector2i[/code]): the grid position to check
## [br][br]
## [u]returns[/u]: ([code]bool[/code]): True if it is within bounds false if not
func is_in_bounds(pos: Vector2i) -> bool:
	return grid_rect.has_point(pos)

## Turns the 2d vector into a single dimension array index
## [br][br]
## [param pos] ([code]Vector2i[/code]): the grid position
## [br][br]
## [u]returns[/u]: ([code]int[/code]): the 1D array index for the position
func get_index(pos: Vector2i) -> int:
	return pos.x + pos.y * grid_width_cells
	
## Turns x and y coordinates into a single dimension array index
## [br][br]
## [param xcoor] ([code]int[/code]): the grid x coordinate[br]
## [param ycoor] ([code]int[/code]): the grid y coordinate
## [br][br]
## [u]returns[/u]: ([code]int[/code]): the 1D array index for the position
func get_index_coor(xcoor: int, ycoor: int) -> int:
	return xcoor + ycoor * grid_width_cells
#endregion


#region Visualizer
## Prints a visual representation of the grid to the console
## [br][br]
## [u]returns[/u]: ([code]void[/code])
func print_grid() -> void:
	print("--- Grid Values ---")
	for y in range(grid_height_cells):
		var row_string: String = ""
		for x in range(grid_width_cells):
			var cell = get_cell(Vector2(x, y))
			if cell == null:
				row_string += "[null]"
			else:
				row_string += "[ " + str(cell) + " ] "
		print(row_string)
	print("------------------")
#endregion
