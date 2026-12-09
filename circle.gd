extends Control

@export var slices: Array[Dictionary] = [
	{"label": "under", "value": 45.0, "color": Color("bab100ff")},
	{"label": "just right", "value": 30.0, "color": Color("00ab6aff")},
	{"label": "over", "value": 25.0, "color": Color("fd4700ff")},
]
@export var displayslices: Array[Dictionary] = [
	{"label": "under", "value": 45.0, "color": Color("bab100ff")},
	{"label": "just right", "value": 30.0, "color": Color("00ab6aff")},
	{"label": "over", "value": 25.0, "color": Color("fd4700ff")},
]
@export var point_count: int = 64

func set_data(new_slices: Array[Dictionary]) -> void:
	slices = new_slices
	displayslices = slices.duplicate(true)
	queue_redraw()
	
func override_data(data: float) -> void:
	var temp: float = data
	displayslices.assign(slices.duplicate(true))
	
	for i in displayslices:
		if temp <= 0.0:
			
			break
		if i["value"] - temp < 0.0:
			temp -= i["value"]
			i["color"] += Color("8f8f8775")
		else:
			i["value"] -= temp
			displayslices.insert(displayslices.find(i), {"label": "val", "value": temp, "color": i["color"] + Color("8f8f8775")})
			temp = 0.0
			
	
	queue_redraw()
func _draw() -> void:
	var total = 0.0
	for slice in displayslices:
		total += maxf(0.0, float(slice.get("value", 0.0)))
	if total <= 0.0:
		return

	var center = size * 0.5
	var radius = minf(size.x, size.y) * 0.5
	var start_angle = -PI * 0.5 

	for slice in displayslices:
		var val = maxf(0.0, float(slice.get("value", 0.0)))
		if val <= 0.0:
			continue

		var sweep = (val / total) * PI * 2
		var end_angle = start_angle + sweep
		var color: Color = slice.get("color", Color.WHITE)

		_draw_pie_slice(center, radius, start_angle, end_angle, color)
		start_angle = end_angle

func _draw_pie_slice(center: Vector2, radius: float, start_angle: float, end_angle: float, color: Color) -> void:
	var steps = maxi(3, int(ceil((end_angle - start_angle) / TAU * point_count)))
	var points = PackedVector2Array()
	points.append(center)

	for i in range(steps + 1):
		var t = float(i) / float(steps)
		var angle = lerpf(start_angle, end_angle, t)
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)

	draw_colored_polygon(points, color)
