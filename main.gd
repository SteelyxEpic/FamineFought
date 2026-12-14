extends Node2D

const VALUE = preload("uid://bq4vp7gejvfgw")
var current
@onready var custext: TextureRect = $text
@onready var person: Sprite2D = $Person
@export var slices: Array[Dictionary] = [
	{"label": "under", "value": 45.0, "color": Color("bab100ff")},
	{"label": "just right", "value": 30.0, "color": Color("00ab6aff")},
	{"label": "over", "value": 25.0, "color": Color("fd4700ff")},
]
@export var slicesmod: Array[float] = [1, 1, 1]
@onready var customers = [preload("uid://ctdnwdxm6gcxd"), preload("uid://cq0ujmpb562hx"), preload("uid://cvxah4nccycq2"), preload("uid://ck10201tdahqj")]
var cusserved = 0
var cussatisfied = 0
var requirements = {}
var eaten: String
var kaseohtween
var foodeaten: int
const STAR = preload("uid://d3rjilg8ogqbm")
const STARHALF = preload("uid://csre85rj2s564")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$TextureButton.pressed.connect(func():
		Global.switchscene("res://start.tscn"))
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
		$CenterContainer/VBoxContainer.get_child(i).shiny = Global.shinies.has(Global.current[i])
	Global.RemoveMinThreshold.connect(func():
		slicesmod[0] *= 0)
	Global.IncreaseJustRightThreshold.connect(func():
		slicesmod[0] *= 0.75
		slicesmod[1] *= 1.5
		slicesmod[2] *= 0.75)
	Global.foodgiven.connect(check)
	Global.eat.connect(func(x):
		if eaten.is_empty():
			foodeaten += 1
			$TextureProgressBar.current -= 2
			Global.playsound("eat.mp3")
			eat(x)
			Global.emit_signal("check"))
	await Global.transition
	var audio = Global.playsound("daystart.mp3")
	await audio.finished
	if $bg/Windowleft/windowright.position.x != -180:
		var tween = create_tween()
		tween.tween_property($bg/Windowleft/windowright, "position:x", -180, 1)
	new_customer()
	Global.emit_signal("starttime", 90)
func eat(item:String) -> float:
	var foods = Global.load_json("food.json")
	var total := 0.0
	for i in requirements.values():
		total += i
	var increase := 1.2
	for i in requirements:
		if foods[item]["Types"].get(i, 0) > 0:
			increase += float(requirements[i])/total
	eaten = item
	return increase

func star(add:int):
	var starfull = 0
	for i in $Stars.get_children():
		if i.texture == STAR:
			starfull += 2
		elif i.texture == STARHALF:
			starfull += 1
	print(starfull)
	if starfull >= 3:
		starfull -= 1
	starfull += add
	for i in $Stars.get_children():
		i.texture = null
	for i in $Stars.get_children():
		if starfull >= 2:
			i.texture = STAR
			starfull-= 2
		elif starfull == 1:
			i.texture = STARHALF
			starfull -= 1
			break
		else:
			break
		

func freeze_frame(time_scale: float = 0.05, duration: float = 0.3) -> void:
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func movekaseoh():
	kaseohtween = create_tween()
	kaseohtween.tween_property($Kaseoh, "position", Vector2(randf_range(-213.0, 728.0), randf_range(-16.0, 232.0)), 4)
	kaseohtween.finished.connect(movekaseoh)

func check(x):
	
	if not $Kaseoh.visible:
		$Requirements.hide()
		$bg/data.hide()
		for i in range(3):
			slices[i]["value"] *= slicesmod[i]
		if x > slices[0]["value"]:
			if x - slices[0]["value"] > slices[1]["value"]:
				star(1)
				custext.get_child(0).text = "Too much..."
				Global.playsound("bleh.wav")
				$TextureProgressBar.current -= 10
				freeze_frame()
				$flash.show()
				$flash.color = Color(1.0, 0.0, 0.0, 1.0)
				var tweens = create_tween()
				tweens.set_ignore_time_scale(true)
				tweens.tween_property($flash, "modulate:a", 0, 0.6
				)
				tweens.tween_callback(func():
					$flash.hide()
					$flash.modulate.a = 1
					)
			else:
				star(2)
				cussatisfied += 1
				var treshold = (x - slices[0]["value"]) / slices[1]["value"]
				$TextureProgressBar.current += 5
				freeze_frame()
				$flash.show()
				$flash.color = Color(1.0, 1.0, 1.0, 1.0)
				var tweens = create_tween()
				tweens.set_ignore_time_scale(true)
				tweens.tween_property($flash, "modulate:a", 0, 0.3
				)
				tweens.tween_callback(func():
					$flash.hide()
					$flash.modulate.a = 1
					)
				Global.playsound("new.wav")
				Global.playsound("mmmm.wav")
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
						var data = Global.load_json()
						if not data["combos"].has(i):
							Global.playsound("tada.wav")
							Global.unlocked.append(i)
							data["combos"].append(i)
							print(data)
							Global.save_json(data)
							Global.Comboevo.append(i)
				custext.get_child(0).text = "Thanks!"
		else:
			star(-1)
			custext.get_child(0).text = "Not enough..."
			Global.playsound("eh.mp3")
		var tween = create_tween()
		tween.tween_property(custext, "modulate:a", 0, 1.5)
		tween.tween_callback(func():
			custext.modulate.a = 1
			custext.hide())
		$Person/AnimationPlayer.play("leave")
		await $Person/AnimationPlayer.animation_finished
		slicesmod = [1, 1, 1]
		cusserved += 1
		var spawn = true
		for i in $Stars.get_children():
			if not i.texture == STAR:
				spawn = false
		if spawn:
			$Person.hide()
			$Board.hide()
			$CenterContainer.hide()
			$reset.hide()
			$TextureProgressBar.hide()
			$cutscene.show()
			$AudioStreamPlayer2D.stop()
			
			var tweens = create_tween()
			$cutscene.modulate.a = 0
			tweens.tween_property($cutscene, "modulate:a", 1, 1)
			await tweens.finished
			tweens = create_tween()
			tweens.tween_property($bg, "position:y", 750, 3)
			await tweens.finished
			$bg.hide()
			tweens = create_tween()
			$Kaseoh.show()
			tweens.tween_property($Kaseoh, "position:y", 55, 3.78)
			await Global.playsound("kaseohappear.mp3").finished
			await get_tree().create_timer(0.5).timeout
			await Global.playsound("ready.mp3").finished
			await get_tree().create_timer(0.5).timeout
			Global.emit_signal("starttime", 90)
			movekaseoh()
			$AudioStreamPlayer2D.stream = preload("uid://b072tca6hoy73")
			$cutscene.hide()
			$AudioStreamPlayer2D.play()
			$Requirements.show()
			$Board.show()
			$flavourskaseoh.show()
			$reset.show()
			$TextureProgressBar.show()
			$CenterContainer.show()
			$Requirements/Personality.text = "EVERYTHING"
			$Requirements/circle.hide()
		else:
			new_customer()
	else:
		kaseoh(x)

func kaseoh(_x):
	Global.playsound("kaseohmore.mp3")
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
	var won = false
	for i in Global.flavours:
		var found = false
		for y in $flavourskaseoh/VBoxContainer.get_children():
			if y.get_child(0).text == i:
				y.get_child(1).value += Global.flavours[i]
				found = true
				if y.get_child(1).value == 500:
					kaseohtween.stop()
					await Global.playsound("victory.mp3").finished
					won = true
					$"endscreen".check()
				break
		if won:
			break
		$Requirements/Personality.text = "EVERYTHING BUT " + Global.board.most
		Global.resist = Global.board.most
		if not found:
			var value = VALUE.instantiate()
			value.get_child(0).text = i
			value.get_child(1).max_value = 500
			value.get_child(1).value += Global.flavours[i]
			$flavourskaseoh/VBoxContainer.add_child(value)
		
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func new_customer():
	eaten = ""
	var anim = $Person/AnimationPlayer2.get_animation("idle")
	var track_idx = anim.find_track("TextureRect:texture", Animation.TYPE_VALUE)
	@warning_ignore("integer_division")
	var cusnumber = randi_range(0, len(customers)/2 - 1) * 2
	if track_idx != -1:
		anim.track_set_key_value(track_idx, 0, customers[cusnumber])
		anim.track_set_key_value(track_idx, 1, customers[cusnumber + 1])
	$Person/TextureRect.position.y = randf_range(2, 5) * -5
	$Person/AnimationPlayer.play("enter")
	await $Person/AnimationPlayer.animation_finished
	Global.playsound("ding.mp3")
	custext.show()
	
	var type = Global.load_json("types.json")
	requirements = {}
	var requireamount = randi_range(1, 4)
	var requirevalue = random_array(30, requireamount)
	for i in range(0, requireamount):
		requirements[type.pick_random()] = requirevalue[i]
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
	custext.get_child(0).text = "Give me something " + temptext
	requirevalue = random_array(15, 3)
	slices = [
	{"label": "under", "value": (requirevalue[0] + 1) * 5, "color": Color("bab100ff")},
	{"label": "just right", "value": (requirevalue[1] + 1) * 5, "color": Color("00ab6aff")},
	{"label": "over", "value": (requirevalue[2] + 1) * 5, "color": Color("fd4700ff")}
]
	$Requirements/circle.set_data(slices)
	$Requirements.show()
	$bg/data.show()
	Global.emit_signal("check")
func random_array(total: int, count: int):
	var result = []
	if count <= 0:
		return result
	if count == 1:
		return [total]
	var splits: Array[int] = [0, total]
	for i in range(count - 1):
		splits.append(randi_range(0, total))
	splits.sort()
	for i in range(count):
		result.append(splits[i + 1] - splits[i])
	result.shuffle()
	return result
