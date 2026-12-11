extends Node2D

var current
@onready var custext: TextureRect = $text
@onready var person: Sprite2D = $Person
@export var slices: Array[Dictionary] = [
	{"label": "under", "value": 45.0, "color": Color("bab100ff")},
	{"label": "just right", "value": 30.0, "color": Color("00ab6aff")},
	{"label": "over", "value": 25.0, "color": Color("fd4700ff")},
]
var requirements = {}
var personality

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$reset.mouse_entered.connect(func():
		$reset.flip_h = true)
	$reset.mouse_exited.connect(func():
		$reset.flip_h = false)
	$reset.pressed.connect(func():
		Global.emit_signal("reset")
	)
	Global.IncreaseJustRightThreshold.connect(func():
		slices[0]["value"] *= 0.75
		slices[2]["value"] *= 0.75)
	Global.foodgiven.connect(check)
	await get_tree().process_frame
	new_customer()

func check(x):
	if x > slices[0]["value"]:
		if x - slices[0]["value"] > slices[1]["value"]:
			custext.get_child(0).text = "Too much..."
		else:
			print ((x - slices[0]["value"]) / slices[1]["value"])
			custext.get_child(0).text = "Thanks!"
	else:
		custext.get_child(0).text = "Not enough..."
	var tween = create_tween()
	tween.tween_property(custext, "modulate:a", 0, 1.5)
	tween.tween_callback(func():
		custext.modulate.a = 1
		custext.hide())
	$Person/AnimationPlayer.play("leave")
	await $Person/AnimationPlayer.animation_finished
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
