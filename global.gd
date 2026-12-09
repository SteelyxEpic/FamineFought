extends Node


func load_json(file_path: String):
	if not FileAccess.file_exists(file_path):
		print("File not found: ", file_path)
		return null

	var json_text = FileAccess.get_file_as_string(file_path)
	var data = JSON.parse_string(json_text)
	
	return data
