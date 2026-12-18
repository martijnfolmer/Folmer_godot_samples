class_name Strings

## Returns a tab formated string
## [param _string_elements] : ([code] Array[String] [/code]) The list of the string elements we want to print tab sepperated [br]
## [param col_width] : ([code] int [/code]) The width of each column[br][br]
## [u]Returns [/u] : ([code] String [/code]) What we want to print[br]
static func print_tab_formated(_string_elements : Array[String], col_width : int = 15) -> String:
	
	var row_formated = ""
	for el in _string_elements:
		row_formated += el.rpad(col_width)
	
	return row_formated
	
