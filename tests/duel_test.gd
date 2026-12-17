extends SceneTree

func _init():
	var scene = load("res://scenes/battle.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.primary.pressed.emit()
	for i in range(4):
		scene.primary.pressed.emit()
	assert(scene.duel.hull == 0 and not scene.defend.visible)
	scene.primary.pressed.emit()
	assert(scene.duel.hull == 60 and scene.duel.turn == 1)
	for i in range(7):
		if i % 2 == 0:
			scene.primary.pressed.emit()
		else:
			scene.defend.pressed.emit()
	assert(scene.duel.enemy == 0 and scene.duel.hull == 30)
	scene.primary.pressed.emit()
	scene.defend.pressed.emit()
	assert(scene.duel.hull == 53 and scene.duel.enemy == 100)
	print("PASS: defeat, restart, victory")
	quit()
