extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawnbuttons()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func spawnbuttons():
	var foods = Global.load_json("food.json")
	for i in foods.values():
		var button := TextureButton.new()
		button.texture_normal = load(i["Image"])
		button.ignore_texture_size = true
		button.stretch_mode = button.STRETCH_KEEP_ASPECT_CENTERED
		button.custom_minimum_size = Vector2(128, 128)
		$ScrollContainer/GridContainer.add_child(button)
