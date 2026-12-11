extends Node2D

var current
@onready var custext: TextureRect = $text
@onready var person: Sprite2D = $Person
@export var slices: Array[Dictionary] = [
	{"label": "under", "value": 45.0, "color": Color("bab100ff")},
	{"label": "just right", "value": 30.0, "color": Color("00ab6aff")},
	{"label": "over", "value": 25.0, "color": Color("fd4700ff")},
]
@export var slicesmod: Array[float] = [1, 1, 1]
var requirements = {}
var personality

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.board = $Board
	$reset.mouse_entered.connect(func():
		$reset.flip_h = true)
	$reset.mouse_exited.connect(func():
		$reset.flip_h = false)
	$reset.pressed.connect(func():
		Global.emit_signal("reset")
	)
	var food = Global.load_json("food.json")
	for i in range(len( Global.current)):
		$CenterContainer/VBoxContainer.get_child(i).texture_normal = load(food[Global.current[i]]["Image"])
		$CenterContainer/VBoxContainer.get_child(i).food = Global.current[i]
	Global.RemoveMinThreshold.connect(func():
		slicesmod[0] *= 0)
	Global.IncreaseJustRightThreshold.connect(func():
		slicesmod[0] *= 0.75
		slicesmod[1] *= 1.5
		slicesmod[2] *= 0.75)
	Global.foodgiven.connect(check)
	await get_tree().process_frame
	new_customer()

func freeze_frame(time_scale: float = 0.05, duration: float = 0.3) -> void:
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

	
func check(x):
	for i in range(3):
		slices[i]["value"] *= slicesmod[i]
	if x > slices[0]["value"]:
		if x - slices[0]["value"] > slices[1]["value"]:
			custext.get_child(0).text = "Too much..."
			var blehaudio := AudioStreamPlayer.new()
			blehaudio.stream = load("res://sounds/bleh.wav")
			blehaudio.bus = "SFX"
			blehaudio.finished.connect(blehaudio.queue_free)
			add_child(blehaudio)
			blehaudio.play()
		else:
			Global.money += 10 #temp
			var treshold = (x - slices[0]["value"]) / slices[1]["value"]
			freeze_frame()
			$flash.show()
			var tweens = create_tween()
			tweens.set_ignore_time_scale(true)
			tweens.tween_property($flash, "modulate:a", 0, 0.3
			)
			tweens.tween_callback(func():
				$flash.hide()
				$flash.modulate.a = 1
				)
			var audio := AudioStreamPlayer.new()
			audio.stream = load("res://sounds/new.wav")
			audio.bus = "SFX"
			audio.finished.connect(audio.queue_free)
			add_child(audio)
			audio.play()
			var mmaudio := AudioStreamPlayer.new()
			mmaudio.stream = load("res://sounds/mmmm.wav")
			mmaudio.bus = "SFX"
			mmaudio.finished.connect(mmaudio.queue_free)
			add_child(mmaudio)
			mmaudio.play()
			var combo = Global.load_json("combo.json")
			for i in Global.currentcombos:
				var evolve = true
				for y in combo[i]["Evo"]["Requirements"].get("zero", []):
					if Global.board.flavour.has(y):
						evolve = false
						break
				if combo[i]["Evo"]["Requirements"].get("most", false):
					if combo[i]["Evo"]["Requirements"]["most"] != Global.board.most:
						evolve = false
				var Threshold = combo[i]["Evo"]["Requirements"].get("Threshold", 0)
				if (treshold < Threshold and Threshold > 0) or (treshold > Threshold and Threshold < 0):
					evolve = false
				if evolve:
					var tada := AudioStreamPlayer.new()
					tada.stream = load("res://sounds/tada.wav")
					tada.bus = "SFX"
					tada.finished.connect(tada.queue_free)
					add_child(tada)
					tada.play()
					Global.Comboevo.append(i)
			custext.get_child(0).text = "Thanks!"
	else:
		Global.money += 10 #temp
		custext.get_child(0).text = "Not enough..."
	var tween = create_tween()
	tween.tween_property(custext, "modulate:a", 0, 1.5)
	tween.tween_callback(func():
		custext.modulate.a = 1
		custext.hide())
	$Person/AnimationPlayer.play("leave")
	await $Person/AnimationPlayer.animation_finished
	slicesmod = [1, 1, 1]
	new_customer()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func new_customer():
	if $Bg/Windowleft/windowright.position.x != -520:
		var tween = create_tween()
		tween.tween_property($Bg/Windowleft/windowright, "position:x", -520, 1)
	$Person/AnimationPlayer.play("enter")
	await $Person/AnimationPlayer.animation_finished
	personality = Global.personalities.pick_random()
	$Requirements/Personality.text = personality
	custext.show()
	var type = Global.load_json("types.json")
	requirements = {}
	for i in range(0, randi_range(1, 4)):
		requirements[type.pick_random()] = randi_range(1, 10)
	var temptext = ""
	var keys := requirements.keys()
	keys.sort_custom(func(a, b): return requirements[a] < requirements[b])
	for key in keys:
		temptext += "\n-"
		if requirements[key] > 7:
			temptext += "ULTRA "
		elif requirements[key] > 4:
			temptext += "Very "
		elif requirements[key] > 2:
			temptext += "" 
		else:
			temptext += "A little "
		temptext += key
	custext.get_child(0).text = "give me something " + temptext
	slices = [
	{"label": "under", "value": randf_range(50, 100), "color": Color("bab100ff")},
	{"label": "just right", "value": randf_range(50, 100), "color": Color("00ab6aff")},
	{"label": "over", "value": randf_range(50, 100), "color": Color("fd4700ff")}
]
	$Requirements/circle.set_data(slices)
	Global.emit_signal("check")
