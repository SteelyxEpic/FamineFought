extends Node2D

const VALUE = preload("uid://bq4vp7gejvfgw")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawnbuttons()
	for i in range(4):
		$Current.get_child(i).pressed.connect(func():
			var audio := AudioStreamPlayer.new()
			if len(Global.current) > i:
				audio.stream = load("res://sounds/remove.wav")
				Global.current.pop_at(i)
				added(null)
			audio.bus = "SFX"
			audio.finished.connect(audio.queue_free)
			add_child(audio)
			audio.play())
	$start.pressed.connect(func():
		get_tree().change_scene_to_file("res://main.tscn")
)
	
func spawnbuttons():
	var foods = Global.load_json("food.json")
	for i in foods.keys():
		var button := TextureButton.new()
		button.texture_normal = load(foods[i]["Image"])
		button.ignore_texture_size = true
		button.stretch_mode = button.STRETCH_KEEP_ASPECT_CENTERED
		button.custom_minimum_size = Vector2(128, 128)
		button.mouse_entered.connect(func():
			var audio := AudioStreamPlayer.new()
			audio.stream = load("res://sounds/selection.wav")
			audio.bus = "SFX"
			audio.finished.connect(audio.queue_free)
			add_child(audio)
			audio.play()
			$details/TextureRect.texture = load(foods[i]["Image"])
			$details/title.text = i
			$details/desc.text = foods[i]["Desc"]
			for x in $details/ScrollContainer/VBoxContainer.get_children():
				x.queue_free()
			var total = 0
			for x in foods[i]["Types"].values():
				total += x
			for x in foods[i]["Types"]:
				var instance = VALUE.instantiate()
				instance.get_child(0).text = x
				instance.get_child(1).value = (foods[i]["Types"][x]/total) * foods[i]["value"]
				$details/ScrollContainer/VBoxContainer.add_child(instance)
				)
		button.pressed.connect(func():
			var audio := AudioStreamPlayer.new()
			if len(Global.current) < 4:
				audio.stream = load("res://sounds/place.wav")
				added(i)
			else:
				audio.stream = load("res://sounds/cant.wav")
			audio.bus = "SFX"
			audio.finished.connect(audio.queue_free)
			add_child(audio)
			audio.play())
		$ScrollContainer/GridContainer.add_child(button)

func added(food):
	if food:
		Global.current.append(food)
	var foods = Global.load_json("food.json")
	for i in $Current.get_children():
		i.texture_normal = null
	for i in range(len(Global.current)):
		$Current.get_children()[i].texture_normal = load(foods[Global.current[i]]["Image"])
