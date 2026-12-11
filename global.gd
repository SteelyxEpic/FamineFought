extends Node

signal check
signal reset
signal hover(ishovering:bool)
signal foodgiven(fullness:float)

# modifiers
signal IncreaseJustRightThreshold

var current = []
var board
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
var Comboevo = ["Crazy Saltiness", "Flavourbomb", "Sweet Tooth", "Meat Lover", "Cream Deluxe"]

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
