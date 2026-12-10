extends TextureRect

var mousein:bool = false
const ITEM = preload("uid://djwohgukcvqw0")
var offset: Vector2
var ori: Vector2

func _ready() -> void:
	Global.check.connect(check)
	ori = global_position
	mouse_entered.connect(func(): 
		mousein = true
		if $"..".current:
			$"..".current.board = self)
	mouse_exited.connect(func(): 
		mousein = false
		if $"..".current:
			$"..".current.board = null)
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("mouse1hold") and mousein:
		modulate.a = 0.5
		offset = global_position - get_global_mouse_position()
	if Input.is_action_just_released("mouse1hold"):
		modulate.a = 1
		global_position = ori
		offset = Vector2.ZERO
	if abs(offset.length()) > 0:
		global_position = get_global_mouse_position() + offset

func enter(target:TextureButton):
	var item:TextureButton = ITEM.instantiate()
	item.texture_normal = target.texture_normal
	item.main = target.main
	item.amount = 0
	if target.par:
		item.par = target.par
		target.queue_free()
	else:
		item.par = target
	$CenterContainer3/HBoxContainer.add_child(item)
	Global.emit_signal("check")

func check():
	await get_tree().process_frame
	var fullness := 0.0
	
	for i in $CenterContainer3/HBoxContainer.get_children():
		var food = Global.load_json("food.json")
		var cur = food[i.par.food]
		var value = Global.foodcheck(cur)
		var total := 0.0
		for x in $"..".requirements.keys():
			total += $"..".requirements[x]
		for x in $"..".requirements.keys():
			if value.has(x):
				fullness += value[x] * $"..".requirements[x] / total
	print (fullness)
	var tween = create_tween()
	tween.tween_method($"../text/circle".override_data, 0.0, fullness, 0.5)
