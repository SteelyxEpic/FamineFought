extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$VBoxContainer/TextureButton4.pressed.connect(get_tree().quit)
	$VBoxContainer/TextureButton3.pressed.connect(func():
		hide()
		$"../Options".show())
	$VBoxContainer/TextureButton2.pressed.connect(func():
		$".".hide()
		$"../select".show())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
