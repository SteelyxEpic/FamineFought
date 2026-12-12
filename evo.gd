extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$next.pressed.connect(func():
		Global.switchscene("res://main.tscn"))
	var currentevo = Global.load_json()
	for i in currentevo:
		var check := CheckBox.new()
		check.text = i
		check.toggled.connect(func(t):
			if t:
				Global.Comboevo.append(i)
			else:
				Global.Comboevo.erase(i))
		$VBoxContainer.add_child(check)
