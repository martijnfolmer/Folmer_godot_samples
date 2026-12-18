class_name RTT

## Performs Rapidly-exploring Random Tree (RRT) pathfinding for irregular collision shapes.
## Useful when obstacles do not fit an aligned grid. Can be extended with kinodynamic constraints
## (such as turning-circle checks) when selecting the closest tree node.
## [br][br]
## Each dictionary in [param point_list] must follow the structure:
## [codeblock]
## {
##     "point": Vector2,
##     "prev_point_idx": int
## }
## [/codeblock]
## Initialize [param point_list] with the start node: [code][{ "point": startLoc, "prev_point_idx": -1 }][/code]


## Expands an RRT tree by sampling random collision-free points and stepping toward [param endLoc][br][br]
## [param source_node] : ([code] Node2D [/code]) Node providing the 2D physics world context for collision queries[br]
## [param point_list] : ([code] Array[Dictionary] [/code]) Existing tree nodes containing [code]"point"[/code] ([code]Vector2[/code]) and [code]"prev_point_idx"[/code] ([code]int[/code])[br]
## [param endLoc] : ([code] Vector2 [/code]) Target destination coordinates[br]
## [param field] : ([code] Rect2 [/code]) Bounding rectangle within which random points are sampled[br]
## [param step_distance] : ([code] int [/code]) Maximum distance extended per tree branch step[br]
## [param numberOfPoints] : ([code] int [/code]) Number of random sample iterations to attempt[br][br]
## [i]returns[/i] : ([code] Array[Dictionary] [/code]) The updated tree node list, or an empty array if [param point_list] was empty
static func PF_RTT(source_node : Node2D, point_list : Array[Dictionary], endLoc : Vector2, field : Rect2, step_distance : int = 100, numberOfPoints = 10) -> Array[Dictionary]:
	
	# check if point_list is bigger than 0
	if len(point_list) == 0:
		push_error("ERROR : the tree is empty, we require a start location")
		return []
		
	# get all individual points of our point_list
	var allGlobalPoints : Array[Vector2] = []
	for point in point_list:
		allGlobalPoints.append(point["point"])
	
	# Add points
	for i in range(numberOfPoints):
		
		# find a random point inside of the field
		var p1 : Vector2 = _find_next_point(source_node, field)
		
		# find the closest point to this point in the existing point list
		var idxc : int = Arrays.idx_of_closest_point(p1, allGlobalPoints)
		var closest_point : Vector2 = allGlobalPoints[idxc]
		
		# get the new point that is step_distance away from the closest point, in direction of p1
		var point2 = _point_step(closest_point, p1, step_distance)
		
		var line_collides: bool = collisions.does_line_collide(source_node, closest_point, point2)
		
		if not line_collides:
			point_list.append({
				"point" : point2,
				"prev_point_idx" : idxc,
			})
	
	# Try to find the last point
	var idx : int = Arrays.idx_of_closest_point(endLoc, allGlobalPoints)
	var distToEnd = endLoc.distance_to(allGlobalPoints[idx])
	var p2 = _point_step(allGlobalPoints[idx], endLoc, step_distance)
	if distToEnd <= step_distance:
		p2 = endLoc
	var does_line_collide = collisions.does_line_collide(source_node, allGlobalPoints[idx], p2)
	if not does_line_collide :
		point_list.append({
			"point" : p2,
			"prev_point_idx" : idx
		})
	
	return point_list
	
	
## Returns a point at distance [param Dist] from [param p1] in the direction toward [param p2].[br][br]
## [param p1] : ([code] Vector2 [/code]) Starting origin point[br]
## [param p2] : ([code] Vector2 [/code]) Target point defining the step direction[br]
## [param Dist] : ([code] float [/code]) Step distance to advance along the direction vector[br][br]
## [i]returns[/i] : ([code] Vector2 [/code]) The stepped point coordinates
static func _point_step(p1 : Vector2, p2: Vector2, Dist : float) -> Vector2:
	var ang = p1.direction_to(p2)
	return p1 + ang * Dist
	

## Samples a random collision-free point inside [param field_coordinates] (up to 1000 attempts)[br][br]
## [param source_node] : ([code] Node2D [/code]) Node providing the 2D physics world context for point collision checks[br]
## [param field_coordinates] : ([code] Rect2 [/code]) Bounding rectangle defining the valid sampling area[br][br]
## [i]returns[/i] : ([code] Vector2 [/code]) A collision-free point inside the field, or [code]Vector2.ZERO[/code] if none was found
static func _find_next_point(source_node : Node2D, field_coordinates : Rect2) -> Vector2:
	
	var kn : int = 0
	while kn<1000:
		var pos : Vector2 = field_coordinates.position
		var size : Vector2 = field_coordinates.size
		
		var xloc : float = randf_range(pos.x, pos.x + size.x)
		var yloc : float = randf_range(pos.y, pos.y + size.y)
		
		var does_it_collide =collisions.does_point_collide(source_node, Vector2(xloc, yloc))
		if not does_it_collide:
			return Vector2(xloc, yloc)
		
		kn +=1
	
	# if we reach here, it means that we were not able to find a point that doesn't collide
	# with a collision object, so we couldn't get a random point
	return Vector2.ZERO
