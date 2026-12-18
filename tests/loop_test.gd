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
	Engine.time_scale = 8.0
	var session = chart.game
	var actions = chart.get_node("Actions")
	var nav = session.navigation
	click(actions.buttons.hunt.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	assert(session.approaching)
	for i in 180:
		session.advance(1.0/60)
	assert(session.battle != null)
	await process_frame
	var battle = session.battle
	assert(not battle.move(battle.position + Vector2(0,301)))
	click(chart.camera.screen_point(battle.position + Vector2(0,90)),MOUSE_BUTTON_LEFT)
	assert(chart.animation.busy)
	chart.animation.command("1")
	assert(battle.turn == 1 and battle.enemy == 60)
	assert(battle.moved and battle.steam == 4 and battle.broadside())
	assert(not battle.move(battle.position + Vector2(0,20)))
	assert(battle.turn == 1)
	while chart.animation.busy:
		await process_frame
	await process_frame
	click(chart.camera.screen_point(battle.position + Vector2(0,-90)),MOUSE_BUTTON_RIGHT)
	assert(chart.animation.busy and battle.steam == 3)
	for i in 8:
		while chart.animation.busy:
			await process_frame
		await process_frame
		if battle.finished():
			break
		click(actions.buttons["1"].get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	while chart.animation.busy:
		await process_frame
	await process_frame
	assert(battle.enemy == 0 and session.voyage.gold == 75)
	session.settle()
	assert(session.voyage.gold == 75)
	click(actions.buttons.resume.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	assert(session.battle == null)
	for port in [1,2]:
		session.sail(chart.Navigation.PORTS[port])
		for i in 600:
			session.advance(1.0/60)
		await process_frame
		assert(nav.arrived() and nav.nearest == port)
		var action: String = "buy" if port == 1 else "sell"
		click(actions.buttons[action].get_global_rect().get_center(),MOUSE_BUTTON_LEFT)
	assert(session.voyage.gold == 88 and session.voyage.grain == 0)
	click(actions.buttons.upgrade.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	assert(session.voyage.upgraded and session.voyage.gold == 28)
	session.trade("upgrade")
	assert(session.voyage.gold == 28)
	session.sail(session.PIRATE)
	for i in 600:
		session.advance(1.0/60)
	assert(session.battle.steam == 8 and session.battle.capacity == 10)
	for i in 30:
		session.battle.guard()
	session.settle()
	assert(session.battle.hull == 0)
	session.resume()
	assert(nav.arrived() and nav.nearest == 0 and session.voyage.upgraded)
	print("Loop passed: combat, victory, trade, upgrade, defeat and return")
	quit()
