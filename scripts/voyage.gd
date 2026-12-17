extends Node2D

const AREA := Vector2(1600, 1000)
const MARKET := preload("res://scenes/market.tscn")
const BATTLE := preload("res://scenes/battle.tscn")
var velocity := Vector2.ZERO
var visit: Node
var port: Node2D
var pirate: Node2D

func _ready():
	update_camera()
	update_options()

func _physics_process(delta):
	var axis := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	axis.x += int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A))
	axis.y += int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W))
	move_ship(axis.limit_length(), delta)
	update_options()

func move_ship(axis: Vector2, delta: float):
	velocity = velocity.move_toward(axis * 260, 850 * delta)
	$Ship.position = ($Ship.position + velocity * delta).clamp(Vector2(64,52), AREA - Vector2(64,52))
	if absf(velocity.x) > 2:
		$Ship.flip_h = velocity.x < 0
	update_camera()

func update_camera():
	var half := get_viewport_rect().size / 2
	$Camera2D.position = $Ship.position.clamp(half, AREA - half)

	var drift: Vector2 = ($Camera2D.position - Vector2(550,450)) * Vector2(0.00092,0.0026)
	$Backdrop/Sky.material.set_shader_parameter("drift", drift)

func nearest(group: Node, radius: float) -> Node2D:
	var result: Node2D
	for item in group.get_children():
		var distance: float = item.position.distance_to($Ship.position)
		if distance <= radius:
			radius = distance
			result = item
	return result

func update_options():
	port = nearest($Ports, 205)
	pirate = nearest($Pirates, 166)
	var options := PackedStringArray()
	if port:
		options.append("[E]  %s pazarına gir" % port.title)
	if pirate:
		options.append("[F]  Korsanla savaş")
	$Overlay/Hint.text = "      ".join(options)

func _unhandled_key_input(event: InputEvent):
	if not event.pressed or event.echo:
		return
	if visit:
		if event.keycode == KEY_ESCAPE:
			leave()
		return
	if event.keycode == KEY_E and port:
		enter(MARKET)
	elif event.keycode == KEY_F and pirate:
		enter(BATTLE)

func enter(scene: PackedScene):
	if visit:
		return
	velocity = Vector2.ZERO
	set_physics_process(false)
	$Pirates.process_mode = Node.PROCESS_MODE_DISABLED
	$Overlay/Hint.hide()
	visit = scene.instantiate()
	if scene == MARKET:
		visit.get_node("Title").text = port.title + "  /  Pazar"
		visit.get_node("Port").texture = port.get_node("Island").texture
		visit.get_node("Port").flip_h = port.get_node("Island").scale.x < 0
	$Overlay.add_child(visit)
	if scene == BATTLE:
		visit.start_duel()
	var back := Button.new()
	back.text = "  Esc   ·   Haritaya dön  "
	back.position = Vector2(16, 12 if scene == MARKET else 489)
	back.pressed.connect(leave)
	visit.add_child(back)

func leave():
	if not visit:
		return
	visit.queue_free()
	visit = null
	$Pirates.process_mode = Node.PROCESS_MODE_INHERIT
	set_physics_process(true)
	$Overlay/Hint.show()
	update_options()
