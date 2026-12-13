extends Sprite2D

var board: TextureRect
@export var target_size := 128

func _ready() -> void:
	fit_to_size()

func set_new_texture(new_tex: Texture2D) -> void:
	texture = new_tex
	fit_to_size()

func fit_to_size() -> void:
	if texture:
		var tex_size := texture.get_size()
		if tex_size.x > 0 and tex_size.y > 0:
			var scale_factor := target_size / maxf(tex_size.x, tex_size.y)
			scale = Vector2.ONE * scale_factor
			
func _process(delta: float) -> void:
	global_position = get_global_mouse_position()
	if Input.is_action_just_released("mouse1hold"):
		Global.emit_signal("hover", false)
		if board:
			if get_parent().shiny:
				
				if board.shinycheck(get_parent().food):
					Global.playsound("cant.wav")
					queue_free()
					return
			get_parent().amount -= 1
			board.enter(get_parent())
		elif get_parent().par:
			Global.playsound("remove.wav")
			get_parent().par.amount += 1
			get_parent().queue_free()
			Global.emit_signal("check")
		queue_free()
