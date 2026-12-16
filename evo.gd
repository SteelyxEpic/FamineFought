extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$next.pressed.connect(func():
		Global.playsound("add.mp3")
		Global.switchscene("res://main.tscn"))
	var currentevo = Global.load_json()["combos"]
	var combos = Global.load_json("combo.json")
	if currentevo.is_empty():
		var check := RichTextLabel.new()
		check.add_theme_font_size_override("normal_font_size", 20)
		check.add_theme_font_override("normal_font", preload("uid://dgxwgp5tvt6m0"))
		check.text = "No evolutions yet! Play for a few runs first!~"
		check.fit_content = true
		$ScrollContainer/VBoxContainer.add_child(check)
		
	for i in currentevo:
		var check := CheckBox.new()
		check.add_theme_font_size_override("font_size", 20)
		check.add_theme_font_override("font", preload("uid://dgxwgp5tvt6m0"))
		check.text = i
		check.mouse_entered.connect(func():
			$Title3.show()
			Global.playsound("selection.wav")
			$Title.text = i
			$Title2.text = combos[i]["Evo"]["name"])
		check.toggled.connect(func(t):
			if t:
				Global.playsound("place.wav")
				Global.Comboevo.append(i)
				check.add_theme_font_size_override("font_size", 40)
				check.text = combos[i]["Evo"]["name"]
			else:
				Global.playsound("remove.wav")
				Global.Comboevo.erase(i)
				check.add_theme_font_size_override("font_size", 20)
				check.text = i)
		$ScrollContainer/VBoxContainer.add_child(check)
