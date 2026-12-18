extends Control

signal destination_selected(point: Vector2)

const Navigation = preload("res://scripts/world/navigation.gd")
const Flight = preload("res://scripts/world/flight.gd")
const MAP_SIZE := Vector2(170, 66)
const GOLD := Color("ffcd75")
var threat := Vector2.ZERO
var model: Navigation

func _ready() -> void:
	size = get_viewport_rect().size
	get_viewport().size_changed.connect(func(): size = get_viewport_rect().size)
	mouse_filter = Control.MOUSE_FILTER_PASS

func map_rect() -> Rect2:
	return Rect2(Vector2(size.x - MAP_SIZE.x - 24, 24), MAP_SIZE)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var box := map_rect()
		if box.grow(8).has_point(event.position):
			var uv: Vector2 = ((event.position - box.position) / box.size).clamp(Vector2.ZERO, Vector2.ONE)
			destination_selected.emit(uv * Flight.LIMIT)
			accept_event()

func present(navigation: Navigation) -> void:
	model = navigation
	queue_redraw()

func _draw() -> void:
	if not model:
		return
	var box := map_rect()
	draw_rect(box.grow(8), Color("102333ce"))
	var ratio := MAP_SIZE / Flight.LIMIT
	var points := PackedVector2Array()
	for port in Navigation.PORTS:
		points.append(box.position + port * ratio)
	draw_polyline(points, Color("a2b2b7"), 1.5)
	for point in points:
		draw_circle(point, 4, GOLD)
	if threat != Vector2.ZERO:
		draw_circle(box.position + threat * ratio, 5, Color("ff705a"))
	draw_circle(box.position + model.flight.position * ratio, 3, Color("66efed"))
	var text: String = Navigation.DATA[model.nearest].region
	if model.arrived():
		text = Navigation.DATA[model.nearest].title + "  ·  Varış"
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(24, 40), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color("162737"))
	draw_string(font, Vector2(24, 40), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18,  Color("fff2d5"))
