extends Node3D

const ChartCamera = preload("res://scripts/ortho/chart_camera.gd")
const Session = preload("res://scripts/core/session.gd")
const Island = preload("res://scripts/ortho/island.gd")
const Navigation = preload("res://scripts/world/navigation.gd")
var animation := preload("res://scripts/ortho/battle_animation.gd").new()
var game := Session.new()
var navigation := game.navigation
@onready var camera: ChartCamera = $Camera3D

func _ready() -> void:
	$HUD.destination_selected.connect(game.sail)
	$HUD.threat = Session.PIRATE
	for i in Navigation.DATA.size():
		var island := Island.new()
		island.name = "Port%d" % i
		island.configure(Navigation.DATA[i])
		add_child(island)
		island.position = camera.world_point(Navigation.PORTS[i])
	$Pirate.position = camera.world_point(Session.PIRATE)
	$Pirate.rotation.y = PI
	camera.follow(navigation.flight.position)
	$Actions.setup(game, camera)
	add_child(animation)
	animation.setup(game, camera, $Ship, $Pirate)
	$Actions.combat_requested.connect(animation.command)

func screen_to_chart(point: Vector2) -> Vector2:
	return camera.screen_to_chart(point)

func destination_at(point: Vector2) -> Vector2:
	if point.distance_to(camera.screen_point(Session.PIRATE)) < 85:
		return Session.PIRATE
	for port in Navigation.PORTS:
		if point.distance_to(camera.screen_point(port)) < 134:
			return port
	return screen_to_chart(point)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if game.phase == Session.Phase.BATTLE:
			if event.position.y >= $Actions.size.y - 109:
				return
			if event.button_index == MOUSE_BUTTON_LEFT:
				animation.command("move", screen_to_chart(event.position))
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				animation.command("face", screen_to_chart(event.position))
		elif event.button_index == MOUSE_BUTTON_LEFT:
			game.sail(destination_at(event.position))
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			game.stop()

func _physics_process(delta: float) -> void:
	game.advance(delta)

func _process(delta: float) -> void:
	var sailing := game.phase == Session.Phase.SAIL
	var ship := navigation.flight

	$HUD.visible = sailing
	$Ship.upgraded = game.voyage.upgraded
	$Marker.visible = sailing and ship.position.distance_to(ship.target) > 8
	$Marker.position = camera.world_point(ship.target)
	if sailing:
		$Pirate.position = camera.world_point(Session.PIRATE)
		$Pirate.pose(PI,delta)
		camera.follow(ship.position)
		$Ship.position = camera.world_point(ship.position)
		$Ship.present(ship, delta)
		$HUD.present(navigation)
	else:
		camera.follow((Session.PIRATE + Session.STAGING) / 2)
		if not animation.busy:
			$Ship.position = camera.world_point(game.battle.position)
			$Ship.pose(game.battle.heading, delta)
			$Pirate.position = camera.world_point(game.battle.opponent)
			$Pirate.pose(game.battle.enemy_heading,delta)
		else:
			$Ship.idle(delta)
			$Pirate.idle(delta)
	$Background/Sky.material.set_shader_parameter("scroll", ship.position - Vector2(576,324))
	$Background/Sky.material.set_shader_parameter("storm", navigation.storm_strength())
	$Actions.refresh(animation.busy)
