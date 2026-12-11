extends Node2D

const VALUE = preload("uid://bq4vp7gejvfgw")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawnbuttons()
	for i in range(4):
		$Current.get_child(i).pressed.connect(func():
			if len(Global.current) > i:
				Global.current.pop_at(i)
				added(null))
	$start.pressed.connect(func():
		get_tree().change_scene_to_file("res://main.tscn")
)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func spawnbuttons():
	var foods = Global.load_json("food.json")
	for i in foods.keys():
		var button := TextureButton.new()
		button.texture_normal = load(foods[i]["Image"])
		button.ignore_texture_size = true
		button.stretch_mode = button.STRETCH_KEEP_ASPECT_CENTERED
		button.custom_minimum_size = Vector2(128, 128)
		button.mouse_entered.connect(func():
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
				added(i))
		$ScrollContainer/GridContainer.add_child(button)

func added(food):
	if food:
		Global.current.append(food)
	var foods = Global.load_json("food.json")
	for i in $Current.get_children():
		i.texture_normal = null
		
	for i in range(len(Global.current)):
		$Current.get_children()[i].texture_normal = load(foods[Global.current[i]]["Image"])
