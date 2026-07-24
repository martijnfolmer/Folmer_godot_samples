extends Node2D

"""
Demo of robot_kinematics inverse kinematics: 1, 2, 3, 4, 8 linked arms reach for the global mouse.
Just play this scene to start it.

The functions that do the calculating live under the robot_kinematics class

If you want to make an arm that has different number of links, just add another _make_arm, with
its starting base position and the length of each of the links in a list next to it
"""

var kin: robot_kinematics

var arms: Array[Dictionary] = []

var joint_v : float = 5.0 # speed of each joint movement

func _ready() -> void:
	kin = robot_kinematics.new()
	
	arms = [
		_make_arm(Vector2(100, 500), [50.0], "1-link"),
		_make_arm(Vector2(400, 500), [40.0, 40.0], "2-link"),
		_make_arm(Vector2(700, 500), [30.0, 30.0, 30.0], "3-link"),
		_make_arm(Vector2(1000, 500), [40.0, 30.0, 20.0, 10.0], "4-link"),
		_make_arm(Vector2(1500, 500), [50.0, 40.0, 30.0, 20.0, 20.0, 30.0, 40.0, 50.0], "8-link")
	]

## Make each arm, which consists of multiple links, each with their own rotational angle
func _make_arm(base: Vector2, lengths: Array, label: String) -> Dictionary:
	var link_lengths: Array[float] = []
	var angles: Array[float] = []
	for length in lengths:
		link_lengths.append(float(length))
		angles.append(0.35)	# Slight starting angle helps with initial guess
	
	var reach := 0.0
	for length in link_lengths:
		reach += length
	
	return {
		"base": base,
		"lengths": link_lengths,
		"angles": angles,
		"label": label,
		"reach": reach,
	}


func _process(_delta: float) -> void:
	var target := get_global_mouse_position()
	for arm in arms:
		var goal_angles = kin.calculate_inverse_kinematics_2D(
			arm["base"],
			arm["lengths"],
			arm["angles"],
			target
		)
		
		for i in range(len(goal_angles)):
			arm["angles"][i] = move_toward(arm["angles"][i], goal_angles[i], _delta * joint_v)
	
	queue_redraw()


#region Drawing the robot arm joints and its maximum reach
func _draw() -> void:
	var target := get_global_mouse_position()

	# Mouse target
	draw_circle(target, 8.0, Color(1.0, 0.3, 0.3, 0.85))
	draw_line(target + Vector2(-14, 0), target + Vector2(14, 0), Color.WHITE, 1.5)
	draw_line(target + Vector2(0, -14), target + Vector2(0, 14), Color.WHITE, 1.5)

	for arm in arms:
		_draw_arm(arm)


func _draw_arm(arm: Dictionary) -> void:
	var base: Vector2 = arm["base"]
	var lengths: Array[float] = arm["lengths"]
	var angles: Array[float] = arm["angles"]
	var reach: float = arm["reach"]

	# Draw the circle where they can reach at a maximum
	draw_arc(base, reach, 0.0, TAU, 64, Color(1.0, 1.0, 1.0, 0.15), 1.5)

	# Position of the robot arm parts
	var positions: Array[Vector2] = kin._get_joint_positions_2D(base, lengths, angles)
	var points := PackedVector2Array(positions)
	if points.size() >= 2:
		draw_polyline(points, Color.WHITE, 4.0)

	for i in range(positions.size()):
		var color := Color.YELLOW if i == 0 else (Color.ORANGE_RED if i == positions.size() - 1 else Color.DODGER_BLUE)
		var radius := 7.0 if i == 0 or i == positions.size() - 1 else 5.0
		draw_circle(positions[i], radius, color)

	# How many links? This many links
	draw_string(ThemeDB.fallback_font,base + Vector2(-40, reach + 48),arm["label"],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)
#endregion
