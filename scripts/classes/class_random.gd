class_name Random

## Return a (uniform distribution) selected random location within a circle
## [br][br]
## [param center] ([code] Vector2 [/code]) The center coordinates of the circle [br]
## [param radius] ([code] float [/float]) the radius of the circle
## [br][br]
## [u] returns [/u] ([code] Vector2] [/code]) a random location inside of the circle
static func random_loc_in_circle(center : Vector2, radius: float) -> Vector2:
	
	var random_radius : float = randf_range(0, radius)
	var random_ang : float = randf() * TAU
	var xloc : float = center.x + cos(random_ang) * random_radius
	var yloc : float = center.y + sin(random_ang) * random_radius
	
	return Vector2(xloc, yloc)

## Return a (uniform distribution) selected random location in a donut, between radius_inner and radius outer
## [br][br]
## [param center] ([code] Vector2 [/code]) The center coordinates of the circle [br]
## [param radius_inner] ([code] float [/float]) the inner radius of the circle (donut)
## [param radius_outer] ([code] float [/float]) the outer radius of the circle (donut)
## [br][br]
## [u] returns [/u] ([code] Vector2] [/code]) a random location inside of the donut
static func random_loc_in_donut(center : Vector2, radius_inner: float, radius_outer:float) -> Vector2:
	
	var random_radius : float = randf_range(radius_inner, radius_outer)
	var random_ang : float = randf() * TAU
	var xloc : float = center.x + cos(random_ang) * random_radius
	var yloc : float = center.y + sin(random_ang) * random_radius
	
	return Vector2(xloc, yloc)

## return a (normal distribution) selected random location in a circle
## [br][br]
## [param center] ([code] Vector2 [/code]) The center coordinates of the circle [br]
## [param radius] ([code] float [/float]) the radius of the circle [br]
## [param mean] ([code] float [/code]) mean of the normal distribution [br]
## [param std] ([code] float [/float]) standard deviation of the normal distribution
## [br][br]
## [u] returns [/u] ([code] Vector2] [/code]) a random location inside of the circle
static func random_loc_in_circle_normal(center : Vector2, radius:float, mean:float, std_dev:float) -> Vector2:
	var random_radius = randfn(mean, std_dev)
	random_radius = clamp(random_radius, 0.0, radius)
	var random_ang : float = randf() * TAU
	var xloc : float = center.x + cos(random_ang) * random_radius
	var yloc : float = center.y + sin(random_ang) * random_radius
	
	return Vector2(xloc, yloc)

## return a randomly selected location in a circle, lower bias means more distributed to the edge
## [br][br]
## [param center] ([code] Vector2 [/code]) The center coordinates of the circle [br]
## [param radius] ([code] float [/float]) the radius of the circle[br]
## [param bias] ([code] float [/float]) the bias, how much it is near the edge of the circle
## [br][br]
## [u] returns [/u] ([code] Vector2] [/code]) a random location inside of the circle
static func random_loc_in_circle_outer_weighted(center: Vector2, radius: float, bias: float = 0.35) -> Vector2:
	var random_radius: float = radius * pow(randf(), bias)
	var random_ang: float = randf() * TAU
	var xloc : float = center.x + cos(random_ang) * random_radius
	var yloc : float = center.y + sin(random_ang) * random_radius
	
	return Vector2(xloc, yloc)
