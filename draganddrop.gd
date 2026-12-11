extends Sprite2D

var board: TextureRect
@export var target_size := Vector2(128, 128)

func _ready() -> void:
	fit_to_size()

func set_new_texture(new_tex: Texture2D) -> void:
	texture = new_tex
	fit_to_size()

func fit_to_size() -> void:
	if texture:
		var tex_size := texture.get_size()
		if tex_size.x > 0 and tex_size.y > 0:
			scale = target_size / tex_size
func _process(delta: float) -> void:
	global_position = get_global_mouse_position()
	if Input.is_action_just_released("mouse1hold"):
		Global.emit_signal("hover", false)
		if board:
			get_parent().amount -= 1
			board.enter(get_parent())
		elif get_parent().par:
			var audio := AudioStreamPlayer.new()
			audio.stream = load("res://sounds/remove.wav")
			audio.bus = "SFX"
			audio.finished.connect(audio.queue_free)
			get_parent().par.add_child(audio)
			audio.play()
			get_parent().par.amount += 1
			get_parent().queue_free()
			Global.emit_signal("check")
		queue_free()
