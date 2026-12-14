extends Node2D



func _on_sfx_value_changed(value: float) -> void:
	var bus_index: int = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))


func _on_music_value_changed(value: float) -> void:
	var bus_index: int = AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func _on_texture_button_3_pressed() -> void:
	Global.playsound("dovrm.mp3")
	hide()
	$"../Main".show()


func _on_sfx_drag_ended(_value_changed: bool) -> void:
	Global.playsound("dovrm.mp3")


func _on_texture_button_3_mouse_entered() -> void:
	$TextureButton3.modulate.a = 0.8
	Global.playsound("click.mp3")

func _on_texture_button_3_mouse_exited() -> void:
	$TextureButton3.modulate.a = 1
