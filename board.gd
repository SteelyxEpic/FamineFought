extends TextureRect

var mousein:bool = false
const ITEM = preload("uid://djwohgukcvqw0")
var offset: Vector2
var ori: Vector2
var inwindow = false
var hovering = false
var most := ""
var fullness := 0.0
var flavour = {}
var foodgiven = 0

func _ready() -> void:
	
	Global.check.connect(check)
	Global.reset.connect(reset)
	Global.hover.connect(func(e):
		hovering = e)
	ori = global_position
	mouse_entered.connect(func(): 
		Global.playsound("click.mp3")
		modulate.a = 0.8
		mousein = true
		for i in $CenterContainer3/HBoxContainer.get_children():
			if i.self_modulate.a == 0:
				$"..".current.board = self
				break
		if $"..".current and $CenterContainer3/HBoxContainer.get_child_count() < 3:
			$"..".current.board = self)
	mouse_exited.connect(func(): 
		modulate.a = 1
		mousein = false
		if $"..".current:
			$"..".current.board = null)
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("mouse1hold") and mousein and not hovering:
		mouse_filter = MOUSE_FILTER_IGNORE
		modulate.a = 0.5
		offset = global_position - get_global_mouse_position()
	if Input.is_action_just_released("mouse1hold") and offset != Vector2.ZERO:
		mouse_filter = MOUSE_FILTER_PASS
		modulate.a = 1
		var rect: Rect2 = $"../bg/window".get_global_rect()
		var ranged = 100
		if $"../Kaseoh".visible:
			rect = $"../Kaseoh".get_global_rect()
			ranged = 200
		print(get_global_rect().get_center().distance_to(rect.get_center()))
		
		if get_global_rect().get_center().distance_to(rect.get_center()) < ranged:
			Global.emit_signal("foodgiven", fullness)
			reset(false)
		global_position = ori
		offset = Vector2.ZERO
	if abs(offset.length()) > 0:
		global_position = get_global_mouse_position() + offset
func shinycheck(food):
	
	for i in $CenterContainer3/HBoxContainer.get_children():
		if i.par.food == food:
			return true
	return false
func enter(target:TextureButton):
	$AudioStreamPlayer2D.play()
	var item:TextureButton = ITEM.instantiate()
	item.texture_normal = target.texture_normal
	item.main = target.main
	item.amount = 0
	item.shiny = target.shiny
	if target.par:
		item.par = target.par
		target.queue_free()
	else:
		item.par = target
	$CenterContainer3/HBoxContainer.add_child(item)
	Global.emit_signal("check")

func check():
	await get_tree().process_frame
	fullness = 0.0
	var foods = []
	Global.currentcombos = []
		
	for i in $CenterContainer3/HBoxContainer.get_children():
		var food = Global.load_json("food.json")
		var cur = food[i.par.food]
		var value = Global.foodcheck(cur, 2 if i.shiny else 1)
		foods.append(value)
	var checking = checkfood(foods)
	print(Global.currentcombos)
	$"../Requirements/combos".text = "[color=#000000]"
	for i in checking[0]:
		$"../Requirements/combos".text += "\n" + i
	$"../Requirements/combos".text += "[/color]"
	var multi = checking[1]
	flavour = {}
	if not $"../Kaseoh".visible:
		for i in foods:
			var total := 0.0
			for x in $"..".requirements.keys():
				total += $"..".requirements[x]
			for x in i.keys():
				var value = 0
				if $"..".requirements.has(x):
					value = (i[x] * $"..".requirements[x] * 2 * multi[x]) / total
				else:
					value = (i[x] * multi[x]) / total
				flavour[x] = flavour.get(x, 0) + value
				fullness += value
	else:
		for i in foods:
			for x in i.keys():
				var value = 0
				value = i[x] * multi[x]
				if x == Global.resist:
					value /= 2.0
				flavour[x] = flavour.get(x, 0) + value
				fullness += value
	most = Global.highestvalue(flavour)["key"]
	var tween = create_tween()
	tween.tween_method($"../Requirements/circle".override_data, 0.0, fullness, 0.5)

func reset(full = true):
	
	for i in $CenterContainer3/HBoxContainer.get_children():
		i.queue_free()
		if full:
			i.par.amount += 1
		else:
			if i.par.amount == 0:
				var data = Global.load_json()
				if not data["food"].has(i.par.food):
					Global.playsound("tada.wav")
					Global.unlocked.append(i.par.food)
					data["food"].append(i.par.food)
					print(data)
					Global.save_json(data)
	if full:
		Global.playsound("discard.wav")
	else:
		foodgiven += $CenterContainer3/HBoxContainer.get_child_count()
	Global.emit_signal("check")
	

func checkfood(foods:Array):
	$"..".slicesmod.assign([1.0, 1.0, 1.0])
	if $"..".eaten:
		$"..".slicesmod.assign([1.0 / $"..".eat($"..".eaten), 1.0 * $"..".eat($"..".eaten), 1.0])
	var types = []
	var multiplier = {}
	var count = {}
	var topcount = {}
	var type = Global.load_json("types.json")
	for i in type:
		multiplier[i] = 1
	for i in type:
		count[i] = 0
	for i in type:
		topcount[i] = 0
	if foods.is_empty():
		return [[],multiplier]
	for i in foods:
		for x in type:
			if i.get(x, 0) > 0:
				count[x] += 1
		var best_stat = ""
		var best_val := 0.0
		for stat_name in type:
			var val := float(i.get(stat_name, 0))
			if val > best_val:
				best_val = val
				best_stat = stat_name
		topcount[best_stat] += 1
	# multipling time!
	var combo = Global.load_json("combo.json")
	for i in combo.keys():
		var allowcombo = true
		for top in combo[i]["Requirements"].get("Top", {}).keys():
			if topcount[top] < combo[i]["Requirements"]["Top"][top]:
				allowcombo = false
				break
		for contain in combo[i]["Requirements"].get("Contains", {}).keys():
			if count[contain] < combo[i]["Requirements"]["Contains"][contain]:
				allowcombo = false
				break
		if allowcombo:
			if Global.Comboevo.has(i):
				Global.playsound("comboevo.mp3")
				types.append("[font_size=28][pulse freq=3.0][color=#ff0000]" + combo[i]["Evo"]["name"] + "[/color][/pulse][/font_size]")
				for combomult in combo[i]["Evo"]["Increase"].keys():
					multiplier[combomult] *= combo[i]["Evo"]["Increase"][combomult]
				for effect in combo[i]["Evo"].get("Effects", []):
					Global.emit_signal(effect)
						
			else:
				Global.playsound("combo.mp3")
				Global.currentcombos.append(i)
				types.append(i)
				for combomult in combo[i]["Increase"].keys():
					multiplier[combomult] *= combo[i]["Increase"][combomult]
	return [types, multiplier]
