## res://scripts/utils/class_arrays
class_name Arrays

## All additional functions to do with arrays


## Finds all indexes in an array that contain the maximum value.[br][br]
## [param _array] : ([code]Array[/code]) The array to search through [br][br]
## [u]returns [/u] ([code]Array[int][/code]) : An array of all indexes containing the maximum value, 
## or an empty array if the input array is null or empty
static func get_all_max_indexes(_array : Array) -> Array[int]:
	if _array == null or _array.size() == 0:
		return []
	
	var maxVal = _array.max()
	var allIndexes : Array[int] = []
	for i_val in range(_array.size()):
		if is_equal_approx(_array[i_val], maxVal):
			allIndexes.append(i_val)
	return allIndexes


## Finds all indexes in an array that contain the minimum value.[br][br]
## [param _array] : ([code]Array[/code]) The array to search through [br][br]
## [u]returns [/u] ([code]Array[int][/code]) : An array of all indexes containing the minimum value, 
## or an empty array if the input array is null or empty
static func get_all_min_indexes(_array : Array) -> Array[int]:
	if _array == null or _array.size() == 0:
		return []
	
	var minVal = _array.min()
	var allIndexes : Array[int] = []
	for i_val in range(_array.size()):
		if is_equal_approx(_array[i_val], minVal):
			allIndexes.append(i_val)
	return allIndexes


## Returns the minimum value of an array, optionally excluding certain values.[br][br]
## [param arr] : ([code]Array[/code]) The array to search through [br]
## [param exclude_values] : ([code]Array[/code]) Values to ignore during the search [br][br]
## [u]returns [/u] ([code]Variant[/code]) : The minimum value found, 
## or null if the array is empty or all values are excluded
static func get_min_arr(arr: Array, exclude_values : Array = []):
	var index = get_min_index_arr(arr, exclude_values)
	if index>=0 and index<arr.size():
		return arr[index]
	return null


## Returns the index of the minimum value of an array, optionally excluding certain values.[br][br]
## [param arr] : ([code]Array[/code]) The array to search through [br]
## [param exclude_values] : ([code]Array[/code]) Values to ignore during the search [br][br]
## [u]returns [/u] ([code]int[/code]) : The index of the minimum value, 
## or -1 if the array is empty or all values are excluded
static func get_min_index_arr(arr: Array, exclude_values : Array = []) -> int:
	if arr.is_empty():
		return -1
	var min_index : int = -1
	var min_val := INF
	for i in range(0, arr.size()):
		if arr[i] < min_val and arr[i] not in exclude_values:
			min_index = i
			min_val = arr[i]
	return min_index


## Returns the maximum value of an array, optionally excluding certain values.[br][br]
## [param arr] : ([code]Array[/code]) The array to search through [br]
## [param exclude_values] : ([code]Array[/code]) Values to ignore during the search [br][br]
## [u]returns [/u] ([code]Variant[/code]) : The maximum value found, 
## or null if the array is empty or all values are excluded
static func get_max_arr(arr: Array, exclude_values : Array = []):
	var index = get_max_index_arr(arr, exclude_values)
	if index>=0 and index<arr.size():
		return arr[index]
	return null


## Returns the index of the maximum value of an array, optionally excluding certain values.[br][br]
## [param arr] : ([code]Array[/code]) The array to search through [br]
## [param exclude_values] : ([code]Array[/code]) Values to ignore during the search [br][br]
## [u]returns [/u] ([code]int[/code]) : The index of the maximum value, 
## or -1 if the array is empty or all values are excluded
static func get_max_index_arr(arr: Array, exclude_values : Array = []) -> int:
	if arr.is_empty():
		return -1
	var max_index := -1
	var max_val := -INF
	for i in range(0, arr.size()):
		if arr[i] > max_val and arr[i] not in exclude_values:
			max_index = i
			max_val = arr[i]
	return max_index
	

## Get the index of the point in the list which is closest to the given point [br][br]
## [param point] : ([code]Vector2[/code]) The point to find the closest to [br]
## [param points] : ([code]Array[Vector2][/code]) The array of points to check trough[br][br]
## [u]returns [/u] ([code]int[/code]) : The index of the point which is closest, or 0 if points array is empty
static func idx_of_closest_point(point : Vector2, points : Array[Vector2]) -> int:
	
	if len(points) == 0:
		push_error("ERROR : the points array that was passed on is empty")
		return 0
	
	var closest_idx : int = 0
	var closest_dist : float = point.distance_to(points[closest_idx])
	for idx in range(2, len(points)):
		var check_dist : float = point.distance_to(points[idx])
		if check_dist < closest_dist:
			closest_idx = idx
			closest_dist = check_dist
	
	return closest_idx


## Get the value of the point in the list which is closest to the given point [br][br]
## [param point] : ([code]Vector2[/code]) The point to find the closest to [br]
## [param points] : ([code]Array[Vector2][/code]) The array of points to check trough[br][br]
## [u]returns [/u] ([code]Vector2[/code]) : The value of the point from the list which is closest, or Vector2.ZERO if points array is empty
static func val_of_closest_point(point : Vector2, points : Array[Vector2]) -> Vector2:
	
	if len(points) == 0:
		push_error("ERROR : the points array that was passed on is empty")
		return Vector2.ZERO
	
	var idx : int = idx_of_closest_point(point, points);
	return points[idx]




## Get the distance between a point and the closest point in a list [br][br]
## [param point] : ([code]Vector2[/code]) The point to find the closest to [br]
## [param points] : ([code]Array[Vector2][/code]) The array of points to check trough[br][br]
## [u]returns [/u] ([code]float[/code]) : The distance between the point and its closest neighbour from the list, or -1 if list is empty
static func dist_of_closest_point(point : Vector2, points : Array[Vector2]) -> float:
	
	if len(points) == 0:
		push_error("ERROR : the points array that was passed on is empty")
		return -1
	
	var closest_idx : int = 0
	var closest_dist : float = point.distance_to(points[closest_idx])
	for idx in range(2, len(points)):
		var check_dist : float = point.distance_to(points[idx])
		if check_dist < closest_dist:
			closest_idx = idx
			closest_dist = check_dist
	
	return closest_dist
