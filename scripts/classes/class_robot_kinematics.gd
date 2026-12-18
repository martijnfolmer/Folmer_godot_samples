class_name robot_kinematics


# This class is about finding out where the ends of a robot arm is or should be. Currently only
# the 2D type is here, and we do not take rotation of the end effector into consideration.
#
# Two flavors of calculating with robot arms. 
#	- Forward kinematics: Given the link-lengths and rotations of the joints, where is the position
# of the end effector?
#	- Backward kinematics : Given a desired position of the end-effector, what are the optimal
# rotations of the joints to achieve that?
#
# Some terminology:
#	link : the individual pieces which make up a robot arm, normally an unmovable stiff length
#	joint : the rotational pieces that make the links attached to eachother. Think shoulder joint, elbow and wrist.
#	base : the place where the robot arm is attached, for your human arm, it would be your shoulder
#	end-effector : the end part of the robot, for your human arm, it would be your hand



## Calculates the 2D global position of a robot leg's end effector[br][br]
## [param base_pos]: ([code]Vector2[/code]) Starting coordinates of the robot base (Global position)[br]
## [param link_lengths] : ([code]Array[float][/code]) Array of the lengths of each link[br]
## [param joint_angles]: ([code]Array[float][/code]) Array of joint angles in radians[br][br] 
## returns : ([code]Vector2[/code]) The position of the end effector
func calculate_forward_kinematics_2D(base_pos: Vector2, link_lengths: Array[float], joint_angles: Array[float]) -> Vector2:
	if link_lengths.size() != joint_angles.size():
		push_error("Mismatch: You must provide an angle for every link.")
		return base_pos
		
	var current_pos: Vector2 = base_pos
	var current_angle: float = 0.0
	
	for i in range(link_lengths.size()):
		current_angle += joint_angles[i]
		current_pos += Vector2.from_angle(current_angle) * link_lengths[i]
		
	return current_pos


## Returns the global positions of every joint, ending with the end effector[br][br]
## [param base_pos]: ([code]Vector2[/code]) Starting coordinates of the robot base (Global position).[br]
## [param link_lengths] : ([code]Array[float][/code]) Array of the lengths of each link[br]
## [param joint_angles]: ([code]Array[float][/code]) Array of joint angles in radians [br][br] 
## returns : ([code]Array[Vector2][/code]) The positions of each joint
func _get_joint_positions_2D(base_pos: Vector2, link_lengths: Array[float], joint_angles: Array[float]) -> Array[Vector2]:
	var positions: Array[Vector2] = []
	var current_pos: Vector2 = base_pos
	var current_angle: float = 0.0
	
	positions.append(current_pos)
	
	for i in range(link_lengths.size()):
		current_angle += joint_angles[i]
		current_pos += Vector2.from_angle(current_angle) * link_lengths[i]
		positions.append(current_pos)
		
	return positions

## Calculates the joint angles required to reach a target position in a 2D position[br][br]
## [param base_pos]: ([code]Vector2[/code]) The location of the base of the robot arm[br]
## [param link_lengths]: ([code]Array[float][/code]) The lengths of each individual link of the robot arm [br]
## [param initial_angles]: ([code]Array[float][/code])The current state of the robot arm (needed for initial guess)[br]
## [param target_pos]: ([code]Vector2[/code])Where we want the end-effector to go[br]
## [param iterations]: ([code]int[/code])How many times to refine the angles. 10-15 is usually plenty for a 2-3 link robot arm[br]
## [param tolerance]: ([code]float[/code])Stop calculating if we are within this many pixels of the target[br][br]
## returns : ([code]Array[float][/code]) Array of needed angles
func calculate_inverse_kinematics_2D(base_pos: Vector2, link_lengths: Array[float], initial_angles: Array[float], target_pos: Vector2, iterations: int = 15, tolerance: float = 1.0) -> Array[float]:
	var angles = initial_angles.duplicate()
	var num_links = angles.size()
	
	for iter in range(iterations):
		var current_positions = _get_joint_positions_2D(base_pos, link_lengths, angles)
		var end_effector = current_positions[-1]
		
		# If we are close enough to the target, stop calculating early
		if end_effector.distance_to(target_pos) <= tolerance:
			break
			
		# Iterate backwards from the last joint
		for i in range(num_links - 1, -1, -1):
			current_positions = _get_joint_positions_2D(base_pos, link_lengths, angles)
			
			var joint_pos = current_positions[i]
			end_effector = current_positions[-1]
			
			var to_end = end_effector - joint_pos
			var to_target = target_pos - joint_pos
			
			if to_end.length_squared() < 0.001 or to_target.length_squared() < 0.001:
				continue
				
			var angle_diff = to_end.angle_to(to_target)
			
			angles[i] += angle_diff
			
	return angles


## Make each arm, which consists of multiple links, each with their own rotational angle
## Slight starting angle helps with initial guess[br][br]
##[param base] : ([code]Vector2[/code]) The location of the base of the arm [br]
##[param lengths] : ([code]Array[/code]) The lengths of the links of the arm [br]
##[param label] : ([code]String[/code]) What we cal it [br][br]
## returns : ([code]Dictionary[/code]) Dictionary element with the needed values for this particular arm
func make_arm(base: Vector2, lengths: Array, label: String) -> Dictionary:
	var link_lengths: Array[float] = []
	var angles: Array[float] = []
	for length in lengths:
		link_lengths.append(float(length))
		angles.append(0.35)
	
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
