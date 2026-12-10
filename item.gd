extends TextureButton
const DRAGANDDROP = preload("uid://dglm6740pptoq")
@onready var main: Node2D
@export var amount: int = 10
@export var par: TextureButton
@export var food: String


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	button_down.connect(press)
	if !amount == 0:
		mouse_entered.connect(func():
			$"../../../CanvasGroup/hover".text = food + ", " + str(amount) + " remaining"
			$"../../../CanvasGroup/hover".show())
		mouse_exited.connect(func():
			$"../../../CanvasGroup/hover".hide())
	if !par:
		main = $"../../.."


func press():
	var instance = DRAGANDDROP.instantiate()
	main.current = instance
	instance.texture = texture_normal
	add_child(instance)
	if par:
		self_modulate.a = 0
