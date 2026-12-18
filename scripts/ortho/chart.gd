extends Node3D

const Navigation = preload("res://scripts/world/navigation.gd")
const Island = preload("res://scripts/ortho/island.gd")
const SCALE := 42.0
const FLIGHT_PLANE := Plane(Vector3.UP, 0)
const HEIGHTS := [-.9, .8, -1.65]
var navigation := Navigation.new()
@onready var camera: Camera3D = $Camera3D

func world_point(point: Vector2) -> Vector3:
	return Vector3(point.x, 0, point.y) / SCALE

func _ready() -> void:
	$HUD.destination_selected.connect(navigation.travel_to)
	for i in Navigation.PORTS.size():
		var island := Island.new()
		add_child(island)
		island.position = world_point(Navigation.PORTS[i]) + Vector3.UP*HEIGHTS[i]
		island.name = "Port%d" % i
		island.build(i)
	update_camera()

func screen_to_chart(point: Vector2) -> Vector2:
	var hit: Vector3 = FLIGHT_PLANE.intersects_ray(camera.project_ray_origin(point), camera.project_ray_normal(point))
	return Vector2(hit.x,hit.z)*SCALE

# The port's visible surface can lie above or below the flight plane.
func destination_at(point: Vector2) -> Vector2:
	for i in Navigation.PORTS.size():
		var center: Vector3 = world_point(Navigation.PORTS[i]) + Vector3.UP * HEIGHTS[i]
		var port_plane := Plane(Vector3.UP, center.y)
		var hit: Vector3 = port_plane.intersects_ray(camera.project_ray_origin(point), camera.project_ray_normal(point))
		if hit.distance_to(center) <= 3.25:
			return Navigation.PORTS[i]
	return screen_to_chart(point)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			navigation.travel_to(destination_at(event.position))
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			navigation.stop()
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()

func _physics_process(delta: float) -> void:
	navigation.advance(delta)

func update_camera() -> void:
	var point := world_point(navigation.flight.position)
	camera.position = point + Vector3(0, 22, 34)
	camera.look_at(point)

func _process(delta: float) -> void:
	var ship := navigation.flight
	update_camera()
	$Ship.position = world_point(ship.position)
	$Ship.present(ship, delta)
	$Marker.position = world_point(ship.target)
	$Marker.visible = ship.position.distance_to(ship.target) > 8
	$Background/Sky.material.set_shader_parameter("scroll", ship.position - Vector2(576,324))
	$Background/Sky.material.set_shader_parameter("storm", navigation.storm_strength())
	$HUD.present(navigation)
