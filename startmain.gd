extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in $VBoxContainer.get_children():
		i.mouse_entered.connect(func():
			i.modulate.a = 0.8
			Global.playsound("click.mp3"))
		i.mouse_exited.connect(func():
			i.modulate.a = 1)
	$VBoxContainer/TextureButton4.pressed.connect(get_tree().quit)
	$VBoxContainer/TextureButton3.pressed.connect(func():
		Global.playsound("dovrm.mp3")
		hide()
		$"../Options".show())
	$VBoxContainer/TextureButton2.pressed.connect(func():
		Global.playsound("dovrm.mp3")
		$".".hide()
		$"../select".show())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
