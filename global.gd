extends Node

signal check
signal reset
signal hover(ishovering:bool)
signal foodgiven(fullness:float)

# modifiers
signal IncreaseJustRightThreshold
signal RemoveMinThreshold

var current = []
var board
var flavours
var money: int = 0:
	set(new_value):
		if money < new_value:
			var audio := AudioStreamPlayer.new()
			audio.stream = load("res://sounds/kaching.wav")
			audio.bus = "SFX"
			audio.finished.connect(audio.queue_free)
			add_child(audio)
			audio.play()
		else:
			var audio := AudioStreamPlayer.new()
			audio.stream = load("res://sounds/lose.wav")
			audio.bus = "SFX"
			audio.finished.connect(audio.queue_free)
			add_child(audio)
			audio.play()
		money = new_value

var personalities = ["picky", "Food lover", "Critics", "Rich"]
var currentcombos = []
var Comboevo = []

func load_json(file_path: String):
	if not FileAccess.file_exists(file_path):
		print("File not found: ", file_path)
		return null

	var json_text = FileAccess.get_file_as_string(file_path)
	var data = JSON.parse_string(json_text)
	return data

func foodcheck(food) -> Dictionary:
	var total := 0.0
	for i in food["Types"].values():
		total += i
	var value = food["Types"].duplicate(true)
	for i in value.keys():
		value[i] = (value[i] / total) * food["value"]
	return value
	

func highestvalue(dict: Dictionary):
	flavours = dict
	if dict.is_empty():
		return {"key": "", "value": 0}
		
	var max_key = null
	var max_val = -INF
	
	for key in dict:
		if dict[key] > max_val:
			max_val = dict[key]
			max_key = key
			
	return {"key": max_key, "value": max_val}
