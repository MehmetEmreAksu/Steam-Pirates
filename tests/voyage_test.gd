extends SceneTree

func _init():
	var map = load("res://scenes/voyage.tscn").instantiate()
	root.add_child(map)
	await process_frame
	for island in map.get_node("Ports").get_children():
		for i in range(600):
			var offset = island.position - map.get_node("Ship").position
			if offset.length() < 6:
				break
			map.move_ship(offset.normalized(),1.0/60)
		assert(map.get_node("Ship").position.distance_to(island.position)<6)
	for i in range(600):
		map.move_ship(Vector2.ONE.normalized(),1.0/60)
	assert(map.get_node("Ship").position == Vector2(1536,948))
	print("PASS: 3 islands and map boundary")
	quit()
