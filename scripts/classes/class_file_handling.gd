# res://scripts/utilities/class_file_handling.gd
class_name Files

## Everything to do with opening, reading from and writing to files, as well
## as looking through directories


## Get all images of a certain type in a directory (like png)
## [br][br]
## [param path] ([code]String[/code]): The location of the directory [br]
## [param extenstion] ([code]String[/code]): The filextenstion to check for
## [br][br]
## [u]returns[/u]: ([code]Array[String][/code]) A list of file paths that have the extension inside of the path
static func get_files_of_type_in_directory(path: String, extension: String) -> Array[String]:
	var images: Array[String] = []
	var dir := DirAccess.open(path)
	
	extension = extension.remove_chars(".") # remove the . in .file_extension if it is there
	if dir == null:
		push_error("Could not open directory: " + path)
		return images
	
	dir.list_dir_begin()
	var file_name := dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir() and file_name.get_extension().to_lower() == extension:
			images.append(path.path_join(file_name))
		file_name = dir.get_next()
	
	dir.list_dir_end()
	return images

## Get all the directories that are in a directory path
## [br][br]
## [param path] ([code]String[/code]): The location of the directory [br]
## [param extenstion] ([code]String[/code]): The filextenstion to check for
## [br][br]
## [u]returns[/u]: ([code]Array[String][/code]) A list of file paths that have the extension inside of the path
static func get_directories_in_directory(path: String) -> Array[String]:
	var directories: Array[String] = []
	
	var dir := DirAccess.open(path)
	if dir == null:
		push_error("Could not open directory: " + path)
		return directories
	
	dir.list_dir_begin()
	var file_name := dir.get_next()
	
	while file_name != "":
		if dir.current_is_dir() and not file_name.begins_with("."):
			directories.append(path.path_join(file_name))
	
		file_name = dir.get_next()
	
	dir.list_dir_end()
	return directories
	
	
## Copies a files from one place to another, and overwrites it if same name is 
## there. Creates a new directory if possible
## [br][br]
## [param source_path] ([code]String[/code]): The file to copy [br]
## [param dest_path] ([code]String[/code]): The location to copy there
## [br][br]
## [u]returns[/u]: ([code]Error[/code]) Error if it doesn't work
static func copy_and_overwrite(source_path: String, dest_path: String) -> Error:
	# Ensure the destination directory exists (create it if it doesn't)
	var dest_dir := dest_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dest_dir):
		var dir_err := DirAccess.make_dir_recursive_absolute(dest_dir)
		if dir_err != OK:
			push_error("Failed to create destination directory: %s" % error_string(dir_err))
			return dir_err
	
	# Copy the file (overwrites automatically if dest_path already exists)
	var err := DirAccess.copy_absolute(source_path, dest_path)
	if err != OK:
		push_error("Failed to copy file: %s" % error_string(err))
	
	return err
