extends Node2D

const AREA := Vector2(1600, 1000)
var velocity := Vector2.ZERO

func _ready():
	update_camera()

func _physics_process(delta):
	var axis := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	axis.x += int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A))
	axis.y += int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W))
	move_ship(axis.limit_length(), delta)

func move_ship(axis: Vector2, delta: float):
	velocity = velocity.move_toward(axis * 260, 850 * delta)
	$Ship.position = ($Ship.position + velocity * delta).clamp(Vector2(48,44), AREA - Vector2(48,44))
	if absf(velocity.x) > 2:
		$Ship.scale.x = signf(velocity.x)
	update_camera()

func update_camera():
	var half := get_viewport_rect().size / 2
	$Camera2D.position = $Ship.position.clamp(half, AREA - half)

func _draw():
	draw_rect(Rect2(Vector2.ZERO, AREA), Color("82c6dc"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 386
	for i in range(47):
		var p := Vector2(rng.randf()*AREA.x, rng.randf()*AREA.y)
		draw_set_transform(p, 0, Vector2(1,0.42)*rng.randf_range(0.5,1.5))
		for offset in [-55,0,52]:
			draw_circle(Vector2(offset,0),65-absf(offset)*0.53,Color("b5e0eb"))
			draw_circle(Vector2(offset,-13),64-absf(offset)*0.53,Color("d9eff2"))
	draw_set_transform(Vector2.ZERO)
