extends Node

signal check
signal reset
signal hover(ishovering:bool)
signal foodgiven(fullness:float)
signal starttime(time:float)
signal eat(item:String)

signal transition

# modifiers
signal IncreaseJustRightThreshold
signal RemoveMinThreshold

const JSON_PATH = "user://unlockedevos.json"
var current = []
var shinies = []
var unlocked = []
var board
var resist
var flavours
var money: int = 0:
	set(new_value):
		if money < new_value:
			playsound("kaching.wav")
		else:
			playsound("lose.wav")
		money = new_value

var personalities = ["picky", "Food lover", "Critics", "Rich"]
var currentcombos = []
var Comboevo = []

func load_json(file_path: String = JSON_PATH):
	if not FileAccess.file_exists(file_path):
		if file_path == JSON_PATH:
			return {
				"food":[],
				"combos":[]
			}
		print("File not found: ", file_path)
		return null

	var json_text = FileAccess.get_file_as_string(file_path)
	var data = JSON.parse_string(json_text)
	return data

func foodcheck(food, modifyer = 1) -> Dictionary:
	var total := 0.0
	for i in food["Types"].values():
		total += i
	var value = food["Types"].duplicate(true)
	for i in value.keys():
		value[i] = (value[i] / total) * food["value"] * modifyer
	return value
	

func highestvalue(dict: Dictionary):
	flavours = dict
	if dict.is_empty():
		return {"key": "", "value": 0}
		
	var max_key = ""
	var max_val = -INF
	
	for key in dict:
		if dict[key] > max_val:
			max_val = dict[key]
			max_key = key
			
	return {"key": max_key, "value": max_val}

func playsound(sound):
	var audio := AudioStreamPlayer.new()
	audio.stream = load("res://sounds/" + sound)
	audio.bus = "SFX"
	audio.finished.connect(audio.queue_free)
	add_child(audio)
	audio.play()
	return audio

func switchscene(scene):
	get_viewport().gui_disable_input = true
	var tween = create_tween()
	tween.tween_property(Transition, "modulate:a", 1, 1)
	tween.tween_callback(func():
		get_tree().change_scene_to_file(scene)
		var tweens = create_tween()
		tweens.tween_property(Transition, "modulate:a", 0, 1)
		tweens.tween_callback(func():
			get_viewport().gui_disable_input = false
			emit_signal("transition")))

func save_json(string_array: Dictionary) -> void:
	var file = FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if file:
		var json_string = JSON.stringify(string_array, "\t")
		file.store_string(json_string)
