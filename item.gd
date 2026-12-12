extends TextureButton
const DRAGANDDROP = preload("uid://dglm6740pptoq")
@onready var main: Node2D
@export var amount: int = 10
@export var par: TextureButton
@export var food: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.hover.connect(func(e):
		if e and par:
			mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			set_deferred("mouse_filter", Control.MOUSE_FILTER_STOP))
	button_down.connect(pressing)
	if !amount == 0:
		mouse_entered.connect(func():
			$"../../../CanvasGroup/hover".text = food + ", " + str(amount) + " remaining"
			$"../../../CanvasGroup/hover".show())
		mouse_exited.connect(func():
			$"../../../CanvasGroup/hover".hide())
	if !par:
		main = $"../../.."


func pressing():
	var instance = DRAGANDDROP.instantiate()
	Global.emit_signal("hover", true)
	Global.playsound("select.wav")
	main.current = instance
	instance.texture = texture_normal
	add_child(instance)
	if par:
		instance.board = Global.board
		self_modulate.a = 0
