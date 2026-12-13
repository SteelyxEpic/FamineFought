extends TextureProgressBar

var maxtime:float = 0
var current: float = 0.0:
	set(new_value):
		var old = 615.0 - (current / maxtime * 615.0)
		var new = 615.0 - (new_value / maxtime * 615.0)
		if not is_equal_approx(current, new_value + 1.0) and not maxtime == new_value:
			var texts := RichTextLabel.new()
			texts.add_theme_font_override("normal_font", preload("uid://dgxwgp5tvt6m0"))
			texts.push_font_size(30)
			texts.fit_content = true
			texts.custom_minimum_size = Vector2(0, 64)
			$"../CanvasGroup/hover2/effect".add_child(texts)
			if current < new_value:
				Global.playsound("kaching.wav")
				$ColorRect.color = Color(0.0, 1.0, 0.0, 1.0)
				$ColorRect.size.y = old - new
				$ColorRect.position.y = new
				texts.push_color(Color(0.0, 1.0, 0.0, 1.0))
				texts.add_text(" +" + str(new_value - current))
				$ColorRect.show()
			else:
				print("losing")
				Global.playsound("lose.wav")
				$ColorRect.color = Color(1.0, 0.0, 0.0, 1.0)
				$ColorRect.size.y = new - old
				$ColorRect.position.y = old
				texts.push_color(Color(1.0, 0.0, 0.0, 1.0))
				texts.add_text(" -" + str(current - new_value))
				$ColorRect.show()
			var tween = create_tween()
			tween.tween_property(texts, "modulate:a", 0, 1)
			tween.tween_callback(func():
				texts.queue_free())
		elif $ColorRect.visible:
			var one_second_height = 615.0 / maxtime
			$ColorRect.size.y -= one_second_height
			
			if $ColorRect.color == Color(1.0, 0.0, 0.0, 1.0):
				$ColorRect.position.y = new - $ColorRect.size.y
			else:
				$ColorRect.position.y = new
			if $ColorRect.size.y <= 0.1:
				$ColorRect.hide()
		current = new_value
		value = (current / maxtime) * 200.0
		if current <= 0 and visible and $"../endscreen/RichTextLabel".text != "YOU RAN OUT OF TIME":
			$"../endscreen/RichTextLabel".text = "YOU RAN OUT OF TIME"
			await Global.playsound("lose.mp3")
			$"../endscreen".check()

const TICK = preload("uid://4wpayp06pwdg")
const TOCK = preload("uid://1ryjxs6x7v47")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.starttime.connect(starttime)


func starttime(time:float):
	$ColorRect.hide()
	maxtime = time
	current = time
	value = 200
	for connection in $AudioStreamPlayer2D.finished.get_connections():
		$AudioStreamPlayer2D.finished.disconnect(connection.callable)
	$AudioStreamPlayer2D.stream = TICK
	$AudioStreamPlayer2D.play()
	$AudioStreamPlayer2D.finished.connect(func():
		current -= 1
		if $AudioStreamPlayer2D.stream == TICK:
			$AudioStreamPlayer2D.stream = TOCK
		else:
			$AudioStreamPlayer2D.stream = TICK
		$AudioStreamPlayer2D.play()
	)
	
