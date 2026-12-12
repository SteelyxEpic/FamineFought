extends TextureProgressBar

var maxtime:float = 0
var current:float = 0
const TICK = preload("uid://4wpayp06pwdg")
const TOCK = preload("uid://1ryjxs6x7v47")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.starttime.connect(starttime)


func starttime(time:float):
	maxtime = time
	current = time
	value = 200
	for connection in $AudioStreamPlayer2D.finished.get_connections():
		$AudioStreamPlayer2D.finished.disconnect(connection.callable)
	$AudioStreamPlayer2D.stream = TICK
	$AudioStreamPlayer2D.play()
	$AudioStreamPlayer2D.finished.connect(func():
		current -= 1
		value = current/maxtime * 200
		if $AudioStreamPlayer2D.stream == TICK:
			$AudioStreamPlayer2D.stream = TOCK
		else:
			$AudioStreamPlayer2D.stream = TICK
		$AudioStreamPlayer2D.play()
	)
	
