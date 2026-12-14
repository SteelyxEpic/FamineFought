extends TextureRect

var audio


func check():
	show()
	get_viewport().gui_disable_input = true
	var tween = create_tween()
	tween.tween_property(self, "position:y", 0, 2)
	await tween.finished
	tween = create_tween()
	tween.tween_method(func(x):
		if str(x) != $menu/serve/RichTextLabel3.text:
			if audio:
				audio.queue_free()
			audio = Global.playsound("add.mp3")
			$menu/serve/RichTextLabel3.text = str(x), 0, $"..".cusserved, 1)
	await tween.finished
	tween = create_tween()
	tween.tween_method(func(x):
		if str(x) != $menu/served/RichTextLabel3.text:
			if audio:
				audio.queue_free()
			audio = Global.playsound("add.mp3")
			$menu/served/RichTextLabel3.text = str(x), 0, Global.board.foodgiven, 1)
	await tween.finished
	tween = create_tween()
	tween.tween_method(func(x):
		if str(x) != $menu/eaten/RichTextLabel3.text:
			if audio:
				audio.queue_free()
			audio = Global.playsound("add.mp3")
			$menu/eaten/RichTextLabel3.text = str(x), 0, $"..".foodeaten, 1)
	await tween.finished
	tween = create_tween()
	tween.tween_method(func(x):
		if str(x) != $menu/satisfy/RichTextLabel3.text:
			if audio:
				audio.queue_free()
			audio = Global.playsound("add.mp3")
			$menu/satisfy/RichTextLabel3.text = str(x), 0, $"..".cussatisfied, 1)
	await tween.finished
	tween = create_tween()
	tween.tween_method(func(x):
		if not $menu/unlock.text.find(Global.unlocked[x]):
			var data = Global.load_json("food.json")
			if audio:
				audio.queue_free()
			audio = Global.playsound("add.mp3")
			$menu/unlock.text += "\nUnlocked " + Global.unlocked[x]
			if data.keys().has(Global.unlocked[x]):
				$menu/unlock.text += " shiny", 0, len(Global.unlocked) - 1, len(Global.unlocked) * 2)
	Global.unlocked = []
	await tween.finished
	Global.switchscene("res://start.tscn")
	await tween.finished
	$return.show()
	tween = create_tween()
	tween.tween_method(func(x):
		if "Returning in " + str(x) != $return.text:
			if audio:
				audio.queue_free()
			audio = Global.playsound("doop.mp3")
			$return.text = "Returning in " + str(x), 5, 0, 5)
	await tween.finished
	Global.switchscene("res://start.tscn")
	
	
