extends RefCounted

const LIMIT := Vector2(2450, 920)
const SPEED := 280.0
var position := Vector2(570, 400)
var target := position
var velocity := Vector2.ZERO
var facing_left := false

func steer(point: Vector2) -> void:
	target = point.clamp(Vector2.ZERO, LIMIT)

func advance(delta: float) -> void:
	var offset := target - position
	if offset.length() < 2.0:
		position = target
		velocity = Vector2.ZERO
		return
	var speed := minf(SPEED, sqrt(2.0 * 420.0 * offset.length()))
	velocity = velocity.move_toward(offset.normalized() * speed, 550.0 * delta)
	if absf(velocity.x) > 10:
		facing_left = velocity.x < 0
	position = (position + velocity * delta).clamp(Vector2.ZERO, LIMIT)

