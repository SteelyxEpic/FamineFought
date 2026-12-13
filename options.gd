extends Node2D



func _on_sfx_value_changed(value: float) -> void:
	var bus_index: int = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))


func _on_music_value_changed(value: float) -> void:
	var bus_index: int = AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func _on_texture_button_3_pressed() -> void:
	hide()
	$"../Main".show()
