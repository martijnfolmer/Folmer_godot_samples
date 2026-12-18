# res://scripts/Utilities/class_geometry.gd
class_name geometry extends Object


## Utility class for geometry, mathematical intersection, and spatial overlap checks




#region Minimum bounding circle using recursive Welzl

# Recursive Welzl can be used to find the minimum bounding circle around a series of points (so 
# just points or a polygon and pass its corner points)
#
# Use minimal_bounding_circle, which will return a dictionary with {center, radius}, center is
# a Vector2 and radius is a float, representing the circle that fits around all points
#
# This algorithm is O(n) time, be carefull with truly large datasets, so maybe prune close to
# center
#
# Can be used to calculate where and how big an Areo of Effect has to be to hit all points

const EPSILON := 0.000001

## Use recusive welz to find the minimum circle around a list of 2D poitns, that encapsulates all those points
##[br][br]
## [param points] : ([code]PackedVector2Array[/code]) List of points[br][br]
## [i]Returns[/i] : ([code]Dictionary[/code] Dictionary defining the circle {"center" :vector2, "radius" : float}
static func minimal_bounding_circle(points: PackedVector2Array) -> Dictionary:
	return _recursive_welzl(points, [], points.size())

## Recursive welzl, for finding the minimum bounding circle around a series of points
## Welzl states that a minimum bounding circle can be found with 3 or less points on the border
## of the circle, which is why we recursively try to find those 3 points (or 2 or 1 in special
## cases)[br][br]
## [param points] : ([code]PackedVector2Array[/code]) List of points[br][br]
## [param boundary] : ([code]PackedVector2Array[/code]) List of points[br][br]
## [param n] : ([code]int[/code]) how many points we have [br][br]
## [i]Returns[/i] : ([code]Dictionary[/code] Dictionary defining the circle {"center" :vector2, "radius" : float}
static func _recursive_welzl(points: PackedVector2Array, boundary: PackedVector2Array, n: int) -> Dictionary:
	
	# if we are in the last recursive loop or have boundary size of 3
	if n == 0 or boundary.size() == 3:
		return _find_circle_with_bounding_points(boundary)
		
	var last_point: Vector2 = points[n - 1]
	var circle := _recursive_welzl(points, boundary, n - 1)
	
	if last_point.distance_to(circle["center"]) <= circle["radius"] + EPSILON:
		return circle
	
	# Try with new boundaries
	var new_boundary := boundary.duplicate()
	new_boundary.append(last_point)
		
	return _recursive_welzl(points, new_boundary, n - 1)

## checks if circle can be made with 1, 2 or 3 points on the border
## [param bounding_points] : ([code]PackedVector2Array[/code]) List of points[br][br]
## [i]Returns[/i] : ([code]Dictionary[/code] Dictionary defining the circle {"center" :vector2, "radius" : float}
static func _find_circle_with_bounding_points(bounding_points: PackedVector2Array) -> Dictionary:
	
	# just in case we are passing an empy list, give back a dictionary with center (0,0) and radius 0
	if bounding_points.is_empty():
		return {"center": Vector2.ZERO,"radius": 0.0}
		
	# one bounding point means a single point with radius 0
	if bounding_points.size() == 1:
		return {"center": bounding_points[0],"radius": 0.0}
		
	# 2 points are just points on opposite sides of a circle
	if bounding_points.size() == 2:
		return create_circle_from_2_boundary_points(bounding_points[0], bounding_points[1])
		
	# If the points are the same, we return just that one point with radius 0
	if bounding_points[0] == bounding_points[1] and bounding_points[0] == bounding_points[2]:
		return {"center": bounding_points[0], "radius": 0.0}
		
	# Try all 2-point circles (for each unique permutation of 3 points, so AB, AC, BC)
	for i in range(3):
		for j in range(i + 1, 3):
			var circle := create_circle_from_2_boundary_points(bounding_points[i], bounding_points[j])
			if _circle_contains_all_points(bounding_points, circle):
				return circle
				
	# Otherwise, the circle is defined by all 3 points on its boundary
	return create_circle_from_3_boundary_points(bounding_points[0], bounding_points[1], bounding_points[2])

## Check if all points in a list are all inside of a dictionary version of the circle
static func _circle_contains_all_points(points: PackedVector2Array, circle: Dictionary) -> bool:
	for p in points:
		if not p.distance_to(circle["center"]) <= circle["radius"] + EPSILON:
			return false
	return true


#region Create circles
## A circle with 2 points on the boundary is just 2 points with a center in between them, sepperated by a diameter[br][br]
## [param a] : ([code]Vector2[/code]) : one of the points[br]
## [param b]  : ([code]Vector2[/code]) : the opposite point[br][br]
## [i]returns[/i] : ([code]Dcitionary[/code]) : {center: Vector2, radius: float}
static func create_circle_from_2_boundary_points(a: Vector2, b: Vector2) -> Dictionary:
	var center := (a + b) * 0.5 # halfway point between both points
	var radius := a.distance_to(b) * 0.5 # just distance between both points/2
	return {"center": center, "radius": radius}

## Given 3 points, find the circle around [br][br]
## [param a] : ([code]Vector2[/code]) : one of the points[br]
## [param b]  : ([code]Vector2[/code]) : second point[br]
## [param c]  : ([code]Vector2[/code]) : third point[br][br]
## [i]returns[/i] : ([code]Dcitionary[/code]) : {center: Vector2, radius: float}
static func create_circle_from_3_boundary_points(a: Vector2, b: Vector2, c: Vector2) -> Dictionary:
	
	#twice the area of the triangle that is formed by all 3 points
	var d := 2.0 * (
		a.x * (b.y - c.y)
		+ b.x * (c.y - a.y)
		+ c.x * (a.y - b.y)
	)
	
	# if area is very small, it means we have a colinear situations, points on a line
	if abs(d) < EPSILON:
		# create all combinations of 2 of the 3 points, and check if there are any that contain all 
		#3 points, choose smallest
		var all_2_point_circles := [
			create_circle_from_2_boundary_points(a, b),
			create_circle_from_2_boundary_points(a, c),
			create_circle_from_2_boundary_points(b, c)
		]
		var best_circle = all_2_point_circles[0]
		for circle in all_2_point_circles:
			if _circle_contains_all_points(PackedVector2Array([a, b, c]), circle):
				if circle["radius"] < best_circle["radius"]: # prefer smallest circles
					best_circle = circle
		return best_circle
		
	# find the circumcenter of the triangle made by points A,B,C
	var a_length_squared := a.length_squared()
	var b_length_squared := b.length_squared()
	var c_length_squared := c.length_squared()
	
	# x coordiante
	var center_x := (
		a_length_squared * (b.y - c.y)
		+ b_length_squared * (c.y - a.y)
		+ c_length_squared * (a.y - b.y)
	) / d
	
	# y coordinate
	var center_y := (
		a_length_squared * (c.x - b.x)
		+ b_length_squared * (a.x - c.x)
		+ c_length_squared * (b.x - a.x)
	) / d
	
	var center := Vector2(center_x, center_y)
	var radius := center.distance_to(a) #we choose a, but any point will do, should be the same
	
	return {"center": center, "radius": radius}
#endregion

#endregion


#region Lines - segments

## Closest point on an infinite line through a->b to point p [br][br]
## [param p]  : ([code]Vector2[/code]) : The point we are looking from, towards the line[br]
## [param a]  : ([code]Vector2[/code]) : one end of the line[br]
## [param b]  : ([code]Vector2[/code]) : other end of the line[br][br]
## [i]returns[/i] : ([code]Vector2[/code]) : the closest point that also lies on the line
static func closest_point_on_line(p: Vector2, a: Vector2, b: Vector2) -> Vector2:
	var ab := b - a
	var denom := ab.length_squared()
	if denom == 0.0:
		return a
	var t := (p - a).dot(ab) / denom
	return a + ab * t

## Closest point on a segment [a,b] to point p[br][br]
## [param p]  : ([code]Vector2[/code]) : The point we are looking from, towards the line[br]
## [param a]  : ([code]Vector2[/code]) : one end of the line segment[br]
## [param b]  : ([code]Vector2[/code]) : other end of the line segment[br][br]
## [i]returns[/i] : ([code]Vector2[/code]) : the closest point that also lies on the line
static func closest_point_on_segment(p: Vector2, a: Vector2, b: Vector2) -> Vector2:
	var ab := b - a
	var denom := ab.length_squared()
	if denom == 0.0:
		return a
	var t := (p - a).dot(ab) / denom
	t = clamp(t, 0.0, 1.0)
	return a + ab * t

## Intersection line and rectangle border
## Returns the point where a ray from the rectangle center at angle theta intersects the rectangle border.
## Rect is axis-aligned and given by corners (x1,y1) and (x2,y2).[br][br]
## [param x1] : ([code] float [/code]) top left x coordinate of the rectangle[br]
## [param y1] : ([code] float [/code]) top left y coordinate of the rectangle[br]
## [param x2] : ([code] float [/code]) bottom right x coordinate of the rectangle[br]
## [param y2] : ([code] float [/code]) bottom right y coordinate of the rectangle[br]
## [param theta] : ([code] float [/code]) angle from which the beam shoots out towards the border[br][br]
## [i]returns[/i] : ([code] Vector2[/code] Coordinates lying on the border where the beam intersects
static func ray_rect_intersection(
		x1: float, y1: float,
		x2: float, y2: float,
		xc: float, yc: float,
		theta: float
	) -> Vector2:
	
	var left: float = minf(x1, x2)
	var right: float = maxf(x1, x2)
	var top: float = minf(y1, y2)
	var bottom: float = maxf(y1, y2)
	
	var origin: Vector2 = Vector2(xc, yc)
	var dir: Vector2 = Vector2(cos(theta), sin(theta))
	
	# Direction is too small -> no meaningful ray
	if is_zero_approx(dir.length_squared()):
		return origin
	
	var tmin: float = -INF
	var tmax: float = INF
	
	# X slab
	if is_zero_approx(dir.x):
		# Ray parallel to Y axis: origin must be within x bounds
		if origin.x < left or origin.x > right:
			return origin
	else:
		var tx1: float = (left - origin.x) / dir.x
		var tx2: float = (right - origin.x) / dir.x
		var txmin: float = minf(tx1, tx2)
		var txmax: float = maxf(tx1, tx2)
		tmin = maxf(tmin, txmin)
		tmax = minf(tmax, txmax)
	
	# Y slab
	if is_zero_approx(dir.y):
		# Ray parallel to X axis: origin must be within y bounds
		if origin.y < top or origin.y > bottom:
			return origin
	else:
		var ty1: float = (top - origin.y) / dir.y
		var ty2: float = (bottom - origin.y) / dir.y
		var tymin: float = minf(ty1, ty2)
		var tymax: float = maxf(ty1, ty2)
		tmin = maxf(tmin, tymin)
		tmax = minf(tmax, tymax)
	
	# No overlap => no intersection
	if tmax < tmin:
		return origin
	
	# First hit in forward direction. If origin is inside rect, tmin < 0 and tmax is the exit.
	var t_hit: float = tmax
	if tmin >= 0.0:
		t_hit = tmin
	
	if t_hit < 0.0 or is_inf(t_hit):
		return origin
	
	return origin + dir * t_hit

#endregion


#region Points in polygon - closest to polygon

## Ray-casting point-in-polygon, ## can also use the Geometry2D.is_point_in_polygon(p, poly), which is faster
## [param p] :  ([code] bool [/code]) if true treats points on edges as inside
## [param poly] : ([code] PackedVector2Array [/code]) The corner points of the polygon
## [param include_boundary] ([code] bool [/code]) if true treats points on edges as inside
## [i]returns[/i] : ([code] bool [/code]) if true, the point is inside of the polygon
static func point_in_polygon(p: Vector2, poly: PackedVector2Array, include_boundary: bool = true) -> bool:
	
	var n := poly.size()
	if n < 3:
		return false
	
	# check if the point is on any of the line segment.
	if include_boundary:	
		for i in n:
			if point_on_segment(p, poly[i], poly[(i + 1) % n]):
				return true
	
	var inside := false
	var j := n - 1
	for i in n:
		var pi := poly[i]
		var pj := poly[j]
		if ((pi.y > p.y) != (pj.y > p.y)):
			var x_at_y := (pj.x - pi.x) * (p.y - pi.y) / (pj.y - pi.y) + pi.x
			if p.x < x_at_y:
				inside = !inside
		j = i
	
	return inside

## Closest point on or in polygon to [param p]:
## - if [param p] is inside (or on boundary), returns [param p]
## - otherwise returns closest point on polygon edges[br][br]
## [param p] : ([code] Vector2 [/code]) The query point[br]
## [param poly] : ([code] PackedVector2Array [/code]) The corner points of the polygon[br]
## [param include_boundary] : ([code] bool [/code]) If true, treats points on edges as inside[br][br]
## [i]returns[/i] : ([code] Vector2 [/code]) The closest point inside or on the boundary of the polygon
static func closest_point_to_polygon(p: Vector2, poly: PackedVector2Array, include_boundary: bool = true) -> Vector2:
	if point_in_polygon(p, poly, include_boundary):
		return p
	
	var n := poly.size()
	if n == 0:
		return p # polygon is empty, just return the point again
	if n == 1:
		return poly[0]  # polygon is only 1 point, so return that
	
	var best := Vector2.ZERO
	var best_d2 := INF
	
	# for each poly line, check what the closests point is, and if this is closer than the 
	# closest point we have found so far
	for i in n:
		var q := closest_point_on_segment(p, poly[i], poly[(i + 1) % n])
		var d2 := p.distance_squared_to(q)
		if d2 < best_d2:
			best_d2 = d2
			best = q
	
	return best
#endregion


#region Intersection

## Checks if two bounded lines intersect or not.
## Can also use method Geometry2D.segment_intersects_segment.[br][br]
## [param x1] : ([code] float [/code]) Start X coordinate of the first line segment[br]
## [param y1] : ([code] float [/code]) Start Y coordinate of the first line segment[br]
## [param x2] : ([code] float [/code]) End X coordinate of the first line segment[br]
## [param y2] : ([code] float [/code]) End Y coordinate of the first line segment[br]
## [param x3] : ([code] float [/code]) Start X coordinate of the second line segment[br]
## [param y3] : ([code] float [/code]) Start Y coordinate of the second line segment[br]
## [param x4] : ([code] float [/code]) End X coordinate of the second line segment[br]
## [param y4] : ([code] float [/code]) End Y coordinate of the second line segment[br][br]
## [i]returns[/i] : ([code] bool [/code]) If true, the two line segments intersect
static func line_intersects_line(x1: float, y1: float, x2: float, y2: float,
								x3: float, y3: float, x4: float, y4: float) -> bool:
	var p := Vector2(x1, y1)
	var r := Vector2(x2 - x1, y2 - y1)
	
	var q := Vector2(x3, y3)
	var s := Vector2(x4 - x3, y4 - y3)
	
	var rxs := r.cross(s)
	var q_p := q - p
	var qpxr := q_p.cross(r)
	
	# Collinear
	if is_zero_approx(rxs) and is_zero_approx(qpxr):
		var r_dot_r := r.dot(r)
		if is_zero_approx(r_dot_r):
			return p == q
		
		var t0 := q_p.dot(r) / r_dot_r
		var t1 := t0 + s.dot(r) / r_dot_r
		
		if t0 > t1:
			var temp := t0
			t0 = t1
			t1 = temp
		
		return t0 <= 1.0 and t1 >= 0.0
	
	# Parallel but not collinear
	if is_zero_approx(rxs):
		return false
	
	var t := q_p.cross(s) / rxs
	var u := q_p.cross(r) / rxs
	
	return t >= 0.0 and t <= 1.0 and u >= 0.0 and u <= 1.0

## Checks if a bounded line intersects with a rectangle.[br][br]
## [param x1] : ([code] float [/code]) Start X coordinate of the line segment[br]
## [param y1] : ([code] float [/code]) Start Y coordinate of the line segment[br]
## [param x2] : ([code] float [/code]) End X coordinate of the line segment[br]
## [param y2] : ([code] float [/code]) End Y coordinate of the line segment[br]
## [param rect] : ([code] Rect2 [/code]) The rectangle AABB to test against[br]
## [param added_border] : ([code] float [/code]) Extra padding added around all sides of the rectangle[br][br]
## [i]returns[/i] : ([code] bool [/code]) If true, the line segment intersects or lies inside the rectangle
static func line_intersects_rect(x1: float, y1: float,x2: float, y2: float,rect: Rect2, added_border: float = 0.0) -> bool:
	var p1 := Vector2(x1, y1)
	var p2 := Vector2(x2, y2)
	
	# If either endpoint is inside the rectangle
	if rect.has_point(p1) or rect.has_point(p2):
		return true
	
	var left := rect.position.x - added_border
	var right := rect.position.x + rect.size.x + added_border
	var top := rect.position.y - added_border
	var bottom := rect.position.y + rect.size.y + added_border
	
	# Check against all 4 rectangle edges
	return (
		line_intersects_line(x1, y1, x2, y2, left, top, right, top) or
		line_intersects_line(x1, y1, x2, y2, right, top, right, bottom) or
		line_intersects_line(x1, y1, x2, y2, right, bottom, left, bottom) or
		line_intersects_line(x1, y1, x2, y2, left, bottom, left, top)
	)

## Nearest distance from 'from' to where the segment hits an AABB outline.
## Returns 0 if 'from' is inside the rect, or -1 if the segment misses.
## [br][br]
## [param from] : one end of the line[br]
## [param to] : other end of the line[br]
## [param rect] : the rectangle AABB[br]
## [param added_border] : how much to add to the border around it
## [br][br]
## [u] returns [/u] : the nearest point on a line between 'from' and 'to' to a rectangle
static func segment_rect_nearest_distance(
		from: Vector2, to: Vector2, rect: Rect2, added_border: float = 0.0
	) -> float:
	var r := rect
	if not is_zero_approx(added_border):
		r = rect.grow(added_border)
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return -1.0
	if r.has_point(from):
		return 0.0
	
	var poly := PackedVector2Array([
		r.position,
		Vector2(r.end.x, r.position.y),
		r.end,
		Vector2(r.position.x, r.end.y),
	])
	var hits: Array[Vector2] = line_polygon_intersections(from, to, poly)
	if hits.is_empty():
		return -1.0
	return from.distance_to(hits[0])

## Checks if a bounded line intersects with a circle.[br][br]
## [param x1] : ([code] float [/code]) Start X coordinate of the line segment[br]
## [param y1] : ([code] float [/code]) Start Y coordinate of the line segment[br]
## [param x2] : ([code] float [/code]) End X coordinate of the line segment[br]
## [param y2] : ([code] float [/code]) End Y coordinate of the line segment[br]
## [param circle_center] : ([code] Vector2 [/code]) Center position of the circle[br]
## [param radius] : ([code] float [/code]) Radius of the circle[br][br]
## [i]returns[/i] : ([code] bool [/code]) If true, the line segment intersects or lies inside the circle
static func line_intersects_circle(x1: float, y1: float,x2: float, y2: float,circle_center: Vector2,radius: float) -> bool:
	var a := Vector2(x1, y1)
	var b := Vector2(x2, y2)
	
	var ab := b - a
	var ac := circle_center - a
	
	var ab_len_sq := ab.length_squared()
	
	# Degenerate line: the segment is just a point
	if is_zero_approx(ab_len_sq):
		return a.distance_squared_to(circle_center) <= radius * radius
	
	# Project circle center onto the bounded segment
	var t := ac.dot(ab) / ab_len_sq
	t = clamp(t, 0.0, 1.0)
	
	var closest_point := a + ab * t
	
	return closest_point.distance_squared_to(circle_center) <= radius * radius

## Intersection points between line and polygon edges.
## [br]
## [param from] : ([code]Vector2[/code]) coordinates of one end of the line
## [param to] : ([code]Vector2[/code]) coordinates of the other end of the line
## [param poly] :([code]PackedVector2Array[/code]) Ordered polygon vertices, edges connect consecutive points and wrap to the first.
## [br][br]
## [u]return[/u] : ([code]Array[Vector2][/code]) A list of intersection points sorted from from toward to, or an empty
## array if the segment does not hit the polygon outline. Duplicate hits at shared vertices
## are merged within epsilon. If the segment is a single point on a polygon edge, returns
## that one-element array. 
## [br][br]
##  TODO : not sure what happens when the line is the same as a segment of the polygon
static func line_polygon_intersections(
		from: Vector2, to: Vector2,
		poly: PackedVector2Array
	) -> Array[Vector2]:
	var n := poly.size()
	if n < 2:
		return []
	
	var a := from
	var b := to
	var ab := b - a
	var ab_len_sq := ab.length_squared()
	
	# Degenerate segment: only count a hit if the point lies on a polygon edge, else empty list
	if is_zero_approx(ab_len_sq):
		for i in n:
			if point_on_segment(a, poly[i], poly[(i + 1) % n]):
				return [a]
		return []
	
	var hits: Array[Vector2] = []
	var ts: Array[float] = []
	
	# for each segment, check if they collide with the line a-b
	for i in n:
		var c := poly[i]
		var d := poly[(i + 1) % n]
		var hit: Variant = Geometry2D.segment_intersects_segment(a, b, c, d)
		if hit == null:
			continue
		var p: Vector2 = hit
		var t := (p - a).dot(ab) / ab_len_sq
		hits.append(p)
		ts.append(t)
	
	# no hits = no collisions
	if hits.is_empty():
		return []
	
	# Sort by parameter t along the segment (closest distance from a to b)
	var indices: Array[int] = []
	for i in hits.size():
		indices.append(i)
	indices.sort_custom(func(ia: int, ib: int) -> bool: return ts[ia] < ts[ib])
	
	# remove duplicates (if a point is on the endpoint of on the segments, or grazing corner)
	var deduped: Array[Vector2] = []
	for idx in indices:
		var p := hits[idx]
		var is_dup := false
		for existing in deduped:
			if existing.distance_squared_to(p) <= EPSILON * EPSILON:
				is_dup = true
				break
		if not is_dup:
			deduped.append(p)
	
	return deduped
#endregion


#region overlap

## Check if two polygons overlap[br][br]
## [param a]:([code]PackedVector2Array[/code]) First polygon to check[br]
## [param b]:([code]PackedVector2Array[/code]) Second polygon to check[br][br]
## [u]return[/u] :([code]bool[/code]) True if the polygons overlap, False if they do not
static func polygons_overlap(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	if a.size() < 3 or b.size() < 3:
		return false
	
	# Any intersection polygons == overlap
	if Geometry2D.intersect_polygons(a, b).size() > 0:
		return true
	
	# Or complete containment
	return point_in_polygon(a[0], b, true) or point_in_polygon(b[0], a, true)

## Circle-circle overlap.
## [br] [br]
## [param c0]:([code]Vector2[/code]) center coordinates of first circle[br]
## [param r0]:([code]float[/code]) radius of the first circle[br]
## [param c1]:([code]Vector2[/code]) center coordinate of the second circle[br]
## [param r1]:([code]float[/code]) radius of the second circle[br][br]
## [u]return[/u]:([code]bool[/code]) True if the circles overlap, False if they are not
static func circles_overlap(c0: Vector2, r0: float, c1: Vector2, r1: float) -> bool:
	var rr := r0 + r1
	return c0.distance_squared_to(c1) <= rr * rr

## Axis-aligned rectangle overlap
## [br][br]
## [param r0]:([code]Rect2[/code]) first rectangle to overlap[br]
## [param r1]:([code]Rect2[/code]) second rectangle to overlap[br][br]
## [u]return[/u] :([code]bool[/code]) True if rectangles overlap, False if not
static func rects_overlap(r0: Rect2, r1: Rect2) -> bool:
	return r0.intersects(r1, true)

## Circle vs axis-aligned rect overlap.
##[br][br]
## [param center]:([code]Vector2[/code]) Center point of the circle[br]
## [param radius]:([code]float[/code]) Radius of the circle[br]
## [param rect]:([code]Rect2[/code]) rectangle defined by position.x, position.y, size.x, size.y[br][br]
## [u]return[/u]:([code]bool[/code]) True if the circle overlaps with the rectangle, false if not
static func circle_overlaps_rect(center: Vector2, radius: float, rect: Rect2) -> bool:
	var closest := center.clamp(rect.position, rect.end)
	return center.distance_squared_to(closest) <= radius * radius

## Check if point is on segment
##[br][br]
## [param p]:([code]Vector2[/code]) The point to test[br]
## [param a]:([code]Vector2[/code]) (x1, x1) start of the line segment[br]
## [param b]:([code]Vector2[/code]) (x2, y2) end of the line segment[br]
## [param eps]:([code]float[/code]) Allowed offset from the line[br][br]
## [u]return[/u]:([code]bool[/code]) Return true if a point p is on a segment between point a and point b, within epsilon offset
static func point_on_segment(p: Vector2, a: Vector2, b: Vector2, eps: float = 0.00001) -> bool:
	# direction vector
	var ab := b - a
	var ap := p - a
	
	# Colinear : meaning if the points are on the same line
	if abs(ab.cross(ap)) > eps:
		return false
	
	# Within [a,b] bounds?
	var t := ap.dot(ab)
	if t < -eps:
		return false
	
	var ab_len2 := ab.length_squared()
	if t > ab_len2 + eps:
		return false
	
	return true

## Check if a point is inside of a circle
##[br][br]
## [param point] : ([code]Vector2[/code]) The point to test[br]
## [param circle_center] : ([code]Vector2[/code]) The center position of the circle.[br]
## [param circle_radius] : ([code]Vector2[/code]) The radius of the circle.[br][br]
## [u]return[/u] ([code]bool[/code]) true if the point is strictly inside the circle or on its border, false otherwise.
static func point_in_circle(point: Vector2, circle_center: Vector2, circle_radius: float) -> bool:
	return point.distance_to(circle_center) <= circle_radius

## Check if a point is inside of a rectangle
##[br][br]
## The rectangle is defined by two opposite corners (point_top_left and
## point_bottom_right). The function handles orders (so just pass whatever points and it will figure
## out what is topleft and what is bottomright)
##[br][br]
## [param point] : ([code]Vector2[/code]) The point to test.[br]
## [param point_top_left] : ([code]Vector2[/code]) One corner of the rectangle.[br]
## [param point_bottom_right] : ([code]Vector2[/code]) The opposite corner of the rectangle.[br][br]
## [u]return[/u] : ([code]bool[/code]) true if the point is inside or on the rectangle border, false otherwise.
static func point_in_rectangle(point: Vector2, point_top_left: Vector2, point_bottom_right: Vector2) -> bool:
	var rect := Rect2(point_top_left, point_bottom_right-point_top_left).abs()
	return rect.has_point(point)
	

## Computes the Intersection over Union (IoU) between two axis-aligned rectangles.
##[br][br]
## Each rectangle is defined by its top-left and bottom-right corners.
## IoU is calculated as the area of the intersection divided by the area
## of the union of both rectangles. A value of 0.0 indicates no overlap,
## while 1.0 indicates identical rectangles. IoU is symmetric and will be 
## the same regardless of parameter order
##[br][br]
## [param point_top_left_1] : ([code]Vector2[/code]) The top-left corner of the first rectangle.[br]
## [param point_bottom_right_1] : ([code]Vector2[/code]) The bottom-right corner of the first rectangle.[br]
## [param point_top_left_2] : ([code]Vector2[/code]) The top-left corner of the second rectangle.[br]
## [param point_bottom_right_2] : ([code]Vector2[/code]) The bottom-right corner of the second rectangle.[br][br]
## [u]return[/u] : ([code]float[/code]) A float in the range [0.0, 1.0] representing the IoU.
static func iou_vect(
		point_top_left_1: Vector2, point_bottom_right_1: Vector2,
		point_top_left_2: Vector2, point_bottom_right_2: Vector2
	) -> float:
	# Intersection rectangle
	var x_a := maxf(point_top_left_1.x, point_top_left_2.x)
	var y_a := maxf(point_top_left_1.y, point_top_left_2.y)
	var x_b := minf(point_bottom_right_1.x, point_bottom_right_2.x)
	var y_b := minf(point_bottom_right_1.y, point_bottom_right_2.y)
	
	# Intersection size (clamped to 0)
	var inter_w := maxf(0.0, x_b - x_a)
	var inter_h := maxf(0.0, y_b - y_a)
	var inter_area := inter_w * inter_h
	
	# Areas of each rectangle (clamped to 0 in case of bad inputs)
	var area_1 := maxf(0.0, point_bottom_right_1.x - point_top_left_1.x) * maxf(0.0, point_bottom_right_1.y - point_top_left_1.y)
	var area_2 := maxf(0.0, point_bottom_right_2.x - point_top_left_2.x) * maxf(0.0, point_bottom_right_2.y - point_top_left_2.y)
	
	# Union
	var union_area := area_1 + area_2 - inter_area
	if union_area <= 0.0:
		return 0.0
	
	return inter_area / union_area

## Computes the Intersection over Union (IoU) for two Rect2 objects.
## [br][br]
## IoU is calculated as the area of the intersection divided by the area
## of the union of both rectangles. A value of 0.0 indicates no overlap,
## while 1.0 indicates identical rectangles. IoU is symmetric and will be 
## the same regardless of parameter order
##[br][br]
## [param box1] : ([code]Rect2[/code]) The first rectangle[br]
## [param box2] : ([code]Rect2[/code]) The second rectangle[br][br]
## [u]return[/u] : ([code]float[/code]) A float in the range [0.0, 1.0] representing the IoU
static func iou_rect(box1: Rect2, box2: Rect2) -> float:
	var inter := box1.intersection(box2)
	var inter_area := inter.get_area()
	
	if inter_area <= 0.0:
		return 0.0
	
	var union_area := box1.get_area() + box2.get_area() - inter_area
	if union_area <= 0.0:
		return 0.0
	
	return inter_area / union_area

## Gets the fractional area of [param rect1] that is overlapped by [param rect2].
##[br][br]
## Note: This calculation is asymmetric. The overlap fraction of rect1 with rect2 
## is not the same as the overlap fraction of rect2 with rect1.
##[br][br]
## [param rect1] : ([code]Rect2[/code]) The base rectangle whose area acts as the denominator.[br]
## [param rect2] : ([code]Rect2[/code]) The overlapping rectangle.[br][br]
## [u]return[/u] : ([code]float[/code]) A float in the range [0.0, 1.0] representing the fraction of rect1 covered.
static func rect_overlap_fraction(rect1: Rect2, rect2: Rect2) -> float:
	var overlap := rect1.intersection(rect2)
	
	if overlap.size.x <= 0.0 or overlap.size.y <= 0.0:
		return 0.0
	
	var rect1_area := rect1.get_area()
	if rect1_area <= 0.0:
		return 0.0
	
	return overlap.get_area() / rect1_area

## Returns the polygon area as a positive float, using shoelace theorem
## pass on points as a Array[Vector2] or a PackedVector2Array
##[br][br]
##[param points] : ([code]PackedVector2Array[/code]) A list of vector2 which are the corner points of the polygon
##[br][br]
##[u]returns[/u] : ([code]float[/code]) The surface area of the polygon
static func polygon_area(points: PackedVector2Array) -> float:
	
	if points.size() < 3:
		return 0.0
	
	var sum := 0.0
	var count := points.size()
	
	for i in count:
		var j := (i + 1) % count
		sum += points[i].x * points[j].y
		sum -= points[j].x * points[i].y
	
	return abs(sum) * 0.5

#endregion
