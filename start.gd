extends Node2D

const VALUE = preload("uid://bq4vp7gejvfgw")
const BUTTON = preload("uid://b783p6lphl0ug")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawnbuttons()
	added(null)
	for i in range(4):
		$Current.get_child(i).pressed.connect(func():
			if len(Global.current) > i:
				Global.playsound("remove.wav")
				Global.current.pop_at(i)
				added(null))
	$next.pressed.connect(func():
		if len(Global.current) == 4:
			var tween = create_tween()
			tween.tween_property(self, "position:y", -705.0, 2)
			get_viewport().gui_disable_input = true
			await tween.finished
			get_viewport().gui_disable_input = false
			hide()
			$"../Evo".show()
		else:
			Global.playsound("cant.wav")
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
			Global.playsound("selection.wav")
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
			if len(Global.current) < 4:
				Global.playsound("place.wav")
				added(i)
			else:
				Global.playsound("cant.wav"))
		$ScrollContainer/GridContainer.add_child(button)

func added(food):
	if food:
		Global.current.append(food)
	var foods = Global.load_json("food.json")
	for i in $Current.get_children():
		i.texture_normal = BUTTON
	for i in range(len(Global.current)):
		$Current.get_children()[i].texture_normal = load(foods[Global.current[i]]["Image"])
