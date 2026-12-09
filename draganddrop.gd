extends Sprite2D

var board: TextureRect

func _process(delta: float) -> void:
	global_position = get_global_mouse_position()
	if Input.is_action_just_released("mouse1hold"):
		if board:
			get_parent().amount -= 1
			board.enter(get_parent())
		elif get_parent().par:
			get_parent().par.amount += 1
			get_parent().queue_free()
		queue_free()
