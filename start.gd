extends Node2D

const VALUE = preload("uid://bq4vp7gejvfgw")
const BUTTON = preload("uid://b783p6lphl0ug")
const SHINY = preload("uid://cq0xgaiylm16t")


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
		$Current.get_child(i).mouse_entered.connect(func():
			if len(Global.current) > i:
				$RichTextLabel.show()
			$Current.get_child(i).modulate.a = 0.8
			Global.playsound("click.mp3"))
		$Current.get_child(i).mouse_exited.connect(func():
			$RichTextLabel.hide()
			$Current.get_child(i).modulate.a = 1)
			
	$next.pressed.connect(func():
		if len(Global.current) == 4:
			var tween = create_tween()
			tween.tween_property(self, "position:y", -705.0, 2)
			get_viewport().gui_disable_input = true
			Global.playsound("add.mp3")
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
		var shine := TextureRect.new()
		shine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shine.custom_minimum_size = Vector2(128, 128)
		shine.texture = SHINY
		if not Global.shinies.has(i):
			shine.hide()
		button.add_child(shine)
		button.mouse_entered.connect(func():
			Global.playsound("selection.wav")
			$details/TextureRect.texture = load(foods[i]["Image"])
			$details/title.text = i
			var data = Global.load_json()
			if data["food"].has(i):
				if Global.shinies.has(i):
					$details/desc.text = "Right click to De-evolve!\n"
				else:
					$details/desc.text = "Right click to Evolve!\n"
				for connection in button.gui_input.get_connections():
					button.gui_input.disconnect(connection.callable)
				button.gui_input.connect(func(event: InputEvent):
					if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
						if Global.shinies.has(i):
							Global.shinies.erase(i)
							shine.hide()
						else:
							Global.shinies.append(i)
							shine.show()
						added(null)
						button.emit_signal("mouse_entered")
				)
			else:
				$details/desc.text = ""
			$details/desc.text += foods[i]["Desc"]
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
		$Current.get_child(i).texture_normal = load(foods[Global.current[i]]["Image"])
		if Global.shinies.has(Global.current[i]):
			$Current.get_children()[i].get_child(0).show()
		else:
			$Current.get_children()[i].get_child(0).hide()
