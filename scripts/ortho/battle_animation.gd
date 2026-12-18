extends Node2D

const Camera = preload("res://scripts/ortho/chart_camera.gd")
const Session = preload("res://scripts/core/session.gd")
var busy := false
var game: Session
var view: Camera
var player: Node3D
var pirate: Node3D
var start: Vector2
var end: Vector2
var progress := 0.0
var effect := ""
var power := 0
var pellets := 1

func setup(session: Session, camera: Camera, ship: Node3D, enemy: Node3D) -> void:
	game = session
	view = camera
	player = ship
	pirate = enemy

func command(action: String, point := Vector2.ZERO) -> void:
	if busy or game.phase != Session.Phase.BATTLE:
		return
	var battle := game.battle
	var old_enemy := battle.opponent
	var aim := battle.locked_point if battle.turn % 3 == 0 else battle.position
	var enemy_shot: int = [1, 0, 2][battle.turn % 3]
	busy = true
	match action:
		"move", "turn", "face":
			var valid := false
			if action == "move":
				valid = battle.move(point)
			elif action == "turn":
				valid = battle.rotate_for_shot()
			elif point.distance_to(battle.position) > 8:
				valid = battle.turn_to(battle.position.direction_to(point).angle())
			if valid:
				await _sail(player, battle.position, battle.heading)
		"guard", "0", "1", "2":
			var guard := action == "guard"
			var valid := battle.guard() if guard else battle.shoot(action.to_int())
			if valid:
				if not guard:
					await _volley(battle.position, old_enemy, action.to_int(), battle.last_hit)
				if battle.enemy > 0:
					await _volley(old_enemy, aim, enemy_shot, battle.last_taken)
				if battle.opponent != old_enemy:
					await _sail(pirate, battle.opponent, battle.enemy_heading)
				game.settle()
	busy = false

func _sail(ship: Node3D, point: Vector2, angle: float) -> void:
	var destination := view.world_point(point)
	var turn := angle_difference(ship.rotation.y, -angle)
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(ship,"rotation:y",ship.rotation.y + turn,.14 + absf(turn)*.09)
	tween.parallel().tween_property(ship,"rotation:z",clampf(turn,-.14,.14),.16)
	if destination.distance_to(ship.position) > .1:
		var duration := clampf(ship.position.distance_to(destination) * .10, .24, .72)
		tween.tween_property(ship,"position",destination,duration)
	tween.tween_property(ship,"rotation:z",0.0,.12)
	await tween.finished

func _volley(source: Vector2, target: Vector2, weapon: int, damage: int) -> void:
	var a := view.screen_point(source) + Vector2.UP * 12
	var b := view.screen_point(target) + Vector2.UP * 12
	var direction := a.direction_to(b)
	start = a + direction * minf(52, a.distance_to(b)*.3)
	end = b
	power = damage
	pellets = 5 if weapon == 0 else 1
	effect = "flight"
	var tween := create_tween()
	tween.tween_method(_frame, 0.0, 1.0, .22 if weapon == 2 else .32)
	await tween.finished
	effect = "impact"
	tween = create_tween()
	tween.tween_method(_frame,0.0,1.0,.34)
	await tween.finished
	effect = ""
	queue_redraw()

func _frame(t: float) -> void:
	progress = t
	queue_redraw()

func _draw() -> void:
	var t := progress
	var direction := start.direction_to(end)
	if effect == "flight":
		var p := start.lerp(end,t) + Vector2.UP * sin(t*PI)*18
		for i in pellets:
			var shot := p + direction.orthogonal() * (i-(pellets-1)*.5)*7*sin(t*PI)
			draw_line(shot-direction*16, shot, Color("ffcc6b"),3)
			draw_circle(shot,4,Color("302033"))
			draw_circle(shot,2,Color("fff3ad"))
		if t < .4:
			draw_circle(start,14*(1-t*2),Color("ffda80"))
	elif effect == "impact":
		var color := Color("ffbc5b") if power else Color("c4efff")
		for i in 12:
			var ray := Vector2.from_angle(TAU*i/12)
			draw_line(end+ray*t*40,end+ray*(t*40+10*(1-t)),color,3)
		var text := "−%d" % power if power else "0"
		var at := end + Vector2(-17,-38-48*t)
		draw_string_outline(ThemeDB.fallback_font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,22,5,Color("241c2d"))
		draw_string(ThemeDB.fallback_font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,22,color)
