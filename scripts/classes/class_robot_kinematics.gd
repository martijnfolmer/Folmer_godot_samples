class_name robot_kinematics

"""
	This class is about finding out where the ends of a robot arm is or should be. Currently only
	the 2D type is here, and we do not take rotation of the end effector into consideration. 
	Also, the constraints of how far each robot arm can bend are not taken into account
	
	Two flavors of calculating with robot arms. 
	
	- Forward kinematics: Given the link-lengths and rotations of the joints, where is the position
	of the end effector?
	- Backward kinematics ; Given a desired position of the end-effector, what are the optimal
	rotations of the joints to achieve that?
	
	
	Some terminology:
	link : the individual pieces which make up a robot arm, normally an unmovable stiff length
	joint : the rotational pieces that make the links attached to eachother. Think shoulder joint, elbow and wrist.
	base : the place where the robot arm is attached, for your human arm, it would be your shoulder
	end-effector : the end part of the robot, for your human arm, it would be your hand

"""


## Calculates the 2D global position of a robot arm end effector
## base_pos: Starting coordinates of the robot base, using global coordinates
## link_lengths: Array of the lengths of each link
## joint_angles: Array of joint angles in radians
func calculate_forward_kinematics_2D(base_pos: Vector2, link_lengths: Array[float], joint_angles: Array[float]) -> Vector2:
	if link_lengths.size() != joint_angles.size():
		push_error("Mismatch in length link_lengths and joint_angles: You must provide an angle for every link.")
		return base_pos
		
	var current_pos: Vector2 = base_pos
	var current_angle: float = 0.0
	
	for i in range(link_lengths.size()):
		current_angle += joint_angles[i]
		current_pos += Vector2.from_angle(current_angle) * link_lengths[i]
		
	return current_pos


## Returns the global positions of every joint, ending with the end effector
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

## Calculates the joint angles required to reach a target position in a 2D position
## initial_angles: The current state of the robot arm (needed for initial guess)
## target_pos: Where we want the end-effector to go
## iterations: How many times to refine the angles
## tolerance: Stop calculating if we are within this many pixels of the target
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
