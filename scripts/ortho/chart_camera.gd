extends Camera3D

const Layout = preload("res://scripts/ortho/atlas_layout.gd")
const SCALE := 42.0
const FLIGHT_PLANE := Plane(Vector3.UP, 0)

func world_point(point: Vector2) -> Vector3:
	return Vector3(point.x, 0, point.y) / SCALE

func follow(point: Vector2) -> void:
	var focus := world_point(point)
	position = focus + Layout.VIEW_OFFSET
	look_at(focus)

func screen_to_chart(point: Vector2) -> Vector2:
	var hit: Vector3 = FLIGHT_PLANE.intersects_ray(project_ray_origin(point), project_ray_normal(point))
	return Vector2(hit.x, hit.z) * SCALE

func screen_point(point: Vector2) -> Vector2:
	return unproject_position(world_point(point))
