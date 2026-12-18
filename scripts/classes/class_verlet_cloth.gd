class_name verlet_cloth

# This is the code to simulate a cloth using verlet integration
#
#		Example of initialization of the cloth
#			var cloth_width: int = 15                 # number of segments in width
#			var cloth_height: int = 15				  # number of segments in height
#			var cloth_spacing: float = 20.0			  # size of the segments
#			var cloth_start_pos := Vector2(100, 200)  # top left position
#			
#			# Add fixed points (which don't move)
#			var fixed_cloth_points: Array[Vector2i] = []
#			for x in range(cloth_width):
#				fixed_cloth_points.append(Vector2i(x, 0)) # Y = 0 represents the top row
#				
#			# Instantiate the cloth
#			cloth = verlet_cloth.new(cloth_width, cloth_height, cloth_start_pos, cloth_spacing, fixed_cloth_points)
#		
#		Example of running the cloth
#			cloth._update(delta) # run each frame that you want to update the cloth
#			
#			# move one corner of the cloth with a velocity
#			var p_end = cloth.all_points.get(len(cloth.all_points)-1)
#			p_end["cur_pos"] += velocity
#
#	all_points consists of (grid_width * grid_height) points, which are connected by their North,
#	East, South and West neighbours.
#	
#	Each point is defined by a dictionary
#	point : dictionary = {
#		"cur_pos" : Vector2, # current position of the point
#		"prev_pos" : Vector2, # previous position of the point
#		"fixed" : bool        # if it is influenced by constraints or gravity
#	}
#	
#	Things to add:
#- Collisions for each point with the environment and eachother optionally
#- Connect objects to the end of the rope
#	
#	Player-only collision (e.g. cape):
#		cloth.resolve_collision_rect_local(player_node, local_rect, point_radius)



## gravity constant, pulls in the positive y direction
@export var gravity: float = 98 	
## how much velocity slows down due to friction between frames	
@export var dampening: float = 0.9 	
## how often to run the constraints each frame. Rule of thumb = more = more accurate but more computationally expensive
@export var num_constraints: int = 5 

## Push non-neighbor free points apart when they overlap.
## Set to 0 to disable.
@export var self_collision_radius: float = 0.0
## How many times to resolve self-collisions per _update call
@export var self_collision_iterations: int = 1
## Skip self-collision when every free point is slower than this (pixels/frame), 0 = never skip.
@export var self_collision_idle_speed: float = 0.05

var all_points: Array[Dictionary] = [] # Contains dictionary with cur_pos, prev_pos and if the point is fixed
var grid_width: int = 0
var grid_height: int = 0
var segment_length: float = 0.0 # desired length of each line segment (spacing)


## Initializes a new verlet cloth grid with the specified dimensions, spacing, and pinned points[br][br]
## [param _width_points] : ([code]int[/code]) Number of points along the horizontal axis [br]
## [param _height_points] : ([code]int[/code]) Number of points along the vertical axis [br]
## [param _top_left_loc] : ([code]Vector2[/code]) Starting position of the top-left corner of the cloth [br]
## [param _segment_spacing] : ([code]float[/code]) Rest distance between adjacent grid points [br]
## [param _fixed_points_coords] : ([code]Array[Vector2i][/code]) Grid coordinates of points that should remain pinned in place [br][br]
## [u]returns [/u] ([code]void[/code])
func _init(_width_points: int, _height_points: int, _top_left_loc: Vector2, _segment_spacing: float, _fixed_points_coords: Array[Vector2i]) -> void:
	grid_width = _width_points
	grid_height = _height_points
	segment_length = _segment_spacing
	all_points = _get_starting_points(_width_points, _height_points, _top_left_loc, _segment_spacing, _fixed_points_coords)


## Generates a flat array of point dictionaries arranged in a 2D grid starting from the top-left position[br][br]
## [param _width] : ([code]int[/code]) Number of points along the horizontal axis [br]
## [param _height] : ([code]int[/code]) Number of points along the vertical axis [br]
## [param _top_left] : ([code]Vector2[/code]) Starting position of the top-left corner [br]
## [param _spacing] : ([code]float[/code]) Distance between adjacent points [br]
## [param _fixed_coords] : ([code]Array[Vector2i][/code]) Grid coordinates of points that should be marked as fixed [br][br]
## [u]returns [/u] ([code]Array[Dictionary][/code]) : Array of point dictionaries containing cur_pos, prev_pos, and fixed keys
func _get_starting_points(_width: int, _height: int, _top_left: Vector2, _spacing: float, _fixed_coords: Array[Vector2i]) -> Array[Dictionary]:
	var generated_points: Array[Dictionary] = []
	for y in range(_height):
		for x in range(_width):
			var currentPosition := _top_left + Vector2(x * _spacing, y * _spacing)
			var is_fixed: bool = Vector2i(x, y) in _fixed_coords
			
			generated_points.append({
				"cur_pos": currentPosition,
				"prev_pos": currentPosition,
				"fixed": is_fixed
			})
			
	return generated_points


## Converts 2D grid coordinates into a 1D index for accessing all_points[br][br]
## [param x] : ([code]int[/code]) The horizontal grid coordinate [br]
## [param y] : ([code]int[/code]) The vertical grid coordinate [br][br]
## [u]returns [/u] ([code]int[/code]) : The corresponding flat array index
func _get_index(x: int, y: int) -> int:
	return x + y * grid_width


## Steps the cloth simulation by applying verlet integration, solving structural constraints, and optionally resolving self-collisions[br][br]
## [param delta] : ([code]float[/code]) The elapsed time in seconds since the previous frame [br][br]
## [u]returns [/u] ([code]void[/code])
func _update(delta: float) -> void:
	for idx in range(all_points.size()):
		var point: Dictionary = all_points[idx]
		if point["fixed"]:
			continue
		
		var prev_pos: Vector2 = point["prev_pos"]
		var cur_pos: Vector2 = point["cur_pos"]
		
		var velocity: Vector2 = (cur_pos - prev_pos) * dampening
		var acceleration: Vector2 = Vector2.DOWN * gravity * delta
		
		point["cur_pos"] = cur_pos + velocity + acceleration
		point["prev_pos"] = cur_pos 
	
	for idx in range(num_constraints):
		# Horizontal constraints (left to right)
		for y in range(grid_height):
			for x in range(grid_width - 1):
				var p1: Dictionary = all_points[_get_index(x, y)]
				var p2: Dictionary = all_points[_get_index(x + 1, y)]
				_resolve_link(p1, p2)
				
		# Vertical constraints (top to bottom)
		for y in range(grid_height - 1):
			for x in range(grid_width):
				var p1: Dictionary = all_points[_get_index(x, y)]
				var p2: Dictionary = all_points[_get_index(x, y + 1)]
				_resolve_link(p1, p2)

	if self_collision_radius > 0.0 and self_collision_iterations > 0:
		resolve_self_collisions(self_collision_radius, self_collision_iterations)


## Adjusts the positions of two connected points to maintain their rest segment_length[br][br]
## [param p1] : ([code]Dictionary[/code]) The first point dictionary in the constraint pair [br]
## [param p2] : ([code]Dictionary[/code]) The second point dictionary in the constraint pair [br][br]
## [u]returns [/u] ([code]void[/code])
func _resolve_link(p1: Dictionary, p2: Dictionary) -> void:
	if p1["fixed"] and p2["fixed"]: # both ends are fixed, skip
		return
	
	var dist_points: float = p1["cur_pos"].distance_to(p2["cur_pos"]) 
	if dist_points == 0.0: # Prevent divide by zero
		return 
		
	var line_diff: float = segment_length - dist_points
	var percent: float = line_diff / dist_points
	var point_diff: Vector2 = p2["cur_pos"] - p1["cur_pos"]
	var offset: Vector2 = point_diff * percent
	
	# Split the offset based on which points are allowed to move
	if not p1["fixed"] and not p2["fixed"]:
		p1["cur_pos"] -= offset * 0.5
		p2["cur_pos"] += offset * 0.5
	elif not p1["fixed"]:
		p1["cur_pos"] -= offset # Takes the full offset, because other side is fixed
	elif not p2["fixed"]:
		p2["cur_pos"] += offset # Takes the full offset, because other side is fixed


## Pushes non-neighbor free points apart when closer than min_distance using a uniform-grid spatial hash[br][br]
## [param min_distance] : ([code]float[/code]) Minimum allowed separation distance between non-neighbor points [br]
## [param iterations] : ([code]int[/code]) Number of relaxation passes to run [br][br]
## [u]returns [/u] ([code]void[/code])
func resolve_self_collisions(min_distance: float, iterations: int = 1) -> void:
	if min_distance <= 0.0:
		return
	if all_points.is_empty() or grid_width <= 0:
		return
	
	iterations = maxi(iterations, 1)
	var min_dist_sq: float = min_distance * min_distance
	var idle_speed_sq: float = self_collision_idle_speed * self_collision_idle_speed
	
	# Pack free points once so the hot path avoids Dictionary / fixed checks.
	var free_ids: PackedInt32Array = PackedInt32Array()
	var free_gx: PackedInt32Array = PackedInt32Array()
	var free_gy: PackedInt32Array = PackedInt32Array()
	var positions: PackedVector2Array = PackedVector2Array()
	
	var max_vel_sq: float = 0.0
	var point_count: int = all_points.size()
	for i in range(point_count):
		var point: Dictionary = all_points[i]
		if point["fixed"]:
			continue
	
		var cur: Vector2 = point["cur_pos"]
		var vel_sq: float = cur.distance_squared_to(point["prev_pos"])
		if vel_sq > max_vel_sq:
			max_vel_sq = vel_sq
	
		free_ids.append(i)
		free_gx.append(int(i % grid_width))
		free_gy.append(int(i / grid_width))
		positions.append(cur)
	
	var free_count: int = free_ids.size()
	if free_count < 2:
		return
	
	# Resting cloth: skip the whole pass.
	if self_collision_idle_speed > 0.0 and max_vel_sq < idle_speed_sq:
		return
	
	var inv_cell: float = 1.0 / min_distance
	
	for _iter in range(iterations):
		# Vector2i cell -> Array[int] of indices into the free packed buffers.
		var cells: Dictionary = {}
		for fi in range(free_count):
			var pos: Vector2 = positions[fi]
			var cell := Vector2i(floori(pos.x * inv_cell), floori(pos.y * inv_cell))
			if not cells.has(cell):
				cells[cell] = []
			cells[cell].append(fi)
		
		for fi in range(free_count):
			var pos1: Vector2 = positions[fi]
			var x1: int = free_gx[fi]
			var y1: int = free_gy[fi]
			var cell := Vector2i(floori(pos1.x * inv_cell), floori(pos1.y * inv_cell))
			var id1: int = free_ids[fi]
			
			for oy in range(-1, 2):
				for ox in range(-1, 2):
					var bucket: Variant = cells.get(Vector2i(cell.x + ox, cell.y + oy))
					if bucket == null:
						continue
			
					for fj in bucket:
						# Each unordered pair once.
						if fj <= fi:
							continue
						
						var x2: int = free_gx[fj]
						var y2: int = free_gy[fj]
						var gdx: int = abs(x1 - x2)
						var gdy: int = abs(y1 - y2)
						# Skip structural neighbors along the cloth grid (N/E/S/W).
						if (gdx == 1 and gdy == 0) or (gdx == 0 and gdy == 1):
							continue
						
						var pos2: Vector2 = positions[fj]
						var delta: Vector2 = pos2 - pos1
						# Axis AABB reject before length_squared.
						if absf(delta.x) >= min_distance or absf(delta.y) >= min_distance:
							continue
						
						var dist_sq: float = delta.length_squared()
						if dist_sq >= min_dist_sq:
							continue
						
						var dist: float = sqrt(dist_sq)
						var dir: Vector2
						if dist > 0.0001:
							dir = delta / dist
						else:
							# When coincident, pick a deterministic-ish direction from the indices.
							var hash_int: int = (id1 * 73856093) ^ (free_ids[fj] * 19349663)
							var angle: float = float(hash_int & 0xFFFF) / 65535.0 * TAU
							dir = Vector2.from_angle(angle)
							dist = 0.0
						
						var offset: Vector2 = dir * ((min_distance - dist) * 0.5)
						pos1 -= offset
						pos2 += offset
						positions[fi] = pos1
						positions[fj] = pos2
						all_points[id1]["cur_pos"] = pos1
						all_points[free_ids[fj]]["cur_pos"] = pos2


## Pushes free points out of a Node2D's local-space rectangle and cancels inward velocity[br][br]
## [param body] : ([code]Node2D[/code]) The node providing local-to-global coordinate transforms [br]
## [param local_rect] : ([code]Rect2[/code]) The collision rectangle in the body's local coordinate space [br]
## [param radius] : ([code]float[/code]) Margin used to expand the rectangle outward [br][br]
## [u]returns [/u] ([code]void[/code])
func resolve_collision_rect_local(body: Node2D, local_rect: Rect2, radius: float = 0.0) -> void:
	if body == null or local_rect.size == Vector2.ZERO:
		return
	
	var expanded: Rect2 = local_rect.grow(radius)
	for point in all_points:
		if point["fixed"]:
			continue
		
		var local_pos: Vector2 = body.to_local(point["cur_pos"])
		if not expanded.has_point(local_pos):
			continue
		
		var pushed: Vector2 = _push_out_of_rect(local_pos, expanded)
		var world_pos: Vector2 = body.to_global(pushed)
		# Kill inward velocity so the point does not immediately re-penetrate.
		point["prev_pos"] = world_pos
		point["cur_pos"] = world_pos


## Projects a local-space point inside a rectangle onto its nearest edge[br][br]
## [param local_pos] : ([code]Vector2[/code]) The point inside the rectangle in local coordinates [br]
## [param rect] : ([code]Rect2[/code]) The bounding rectangle to push the point out of [br][br]
## [u]returns [/u] ([code]Vector2[/code]) : The closest point on the perimeter of the rectangle
func _push_out_of_rect(local_pos: Vector2, rect: Rect2) -> Vector2:
	var dist_left: float = local_pos.x - rect.position.x
	var dist_right: float = rect.end.x - local_pos.x
	var dist_top: float = local_pos.y - rect.position.y
	var dist_bottom: float = rect.end.y - local_pos.y
	
	var min_dist: float = min(dist_left, dist_right, dist_top, dist_bottom)
	if min_dist == dist_left:
		return Vector2(rect.position.x, local_pos.y)
	if min_dist == dist_right:
		return Vector2(rect.end.x, local_pos.y)
	if min_dist == dist_top:
		return Vector2(local_pos.x, rect.position.y)
	return Vector2(local_pos.x, rect.end.y)
