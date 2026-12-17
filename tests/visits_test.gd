extends SceneTree

func key(code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event)

func _init():
	var map = load("res://scenes/voyage.tscn").instantiate()
	root.add_child(map)
	await process_frame
	var raider = map.get_node("Pirates/Pirate0")
	var start = raider.position
	await physics_frame
	await physics_frame
	assert(start != raider.position)
	map.get_node("Ship").position = map.get_node("Ports/West").position
	raider.position = map.get_node("Ship").position
	map.update_options()
	var saved = raider.position
	key(KEY_E)
	assert(map.visit.name == "Market")
	await physics_frame
	await physics_frame
	assert(raider.position == saved)
	key(KEY_ESCAPE)
	await process_frame
	key(KEY_F)
	assert(map.visit.name == "Battle")
	assert(map.visit.started)
	map.visit.primary.pressed.emit()
	assert(map.visit.duel.enemy == 80)
	key(KEY_ESCAPE)
	await process_frame
	assert(map.visit == null and map.is_physics_processing())
	assert(map.get_node("Ship").position == saved)
	print("PASS: patrol, market, battle, return")
	quit()
