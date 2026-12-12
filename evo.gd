extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var currentevo = Global.load_json()
	for i in currentevo:
		var check := CheckBox.new()
		check.text = i
		$VBoxContainer.add_child(check)
