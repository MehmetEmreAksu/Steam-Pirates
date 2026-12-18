extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func click(at: Vector2, button: MouseButton) -> void:
	var event := InputEventMouseButton.new()
	event.position = at
	event.button_index = button
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)

func run() -> void:
	var chart = load("res://scenes/ortho.tscn").instantiate()
	root.add_child(chart)
	await process_frame
	await process_frame
	var nav = chart.navigation
	for i in chart.Navigation.PORTS.size():
		var port: Vector3 = chart.get_node("Port%d" % i).position
		var point: Vector2 = chart.camera.unproject_position(port)
		assert(chart.destination_at(point) == chart.Navigation.PORTS[i])
	var cursor := Vector2(742, 395)
	click(cursor, MOUSE_BUTTON_LEFT)
	assert(chart.screen_to_chart(cursor).distance_to(nav.flight.target) < .1)
	click(cursor, MOUSE_BUTTON_RIGHT)
	assert(nav.flight.target == nav.flight.position)
	var box: Rect2 = chart.get_node("HUD").map_rect()
	click(box.get_center(), MOUSE_BUTTON_LEFT)
	assert(nav.flight.target == Vector2(1225,460))
	click(box.position + box.size * chart.Navigation.PORTS[1] / nav.flight.LIMIT, MOUSE_BUTTON_LEFT)
	assert(nav.flight.target == Vector2(975,690))
	print("Projection, port picking, stop and minimap passed")
	quit()
