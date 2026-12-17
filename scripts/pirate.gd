extends Node2D

@export var speed := 58.0
var target: Vector2
var rng := RandomNumberGenerator.new()

func _ready():
	_pick_target()

func _pick_target():
	var bounds = get_parent().get_parent().AREA
	target = Vector2(rng.randf_range(85, bounds.x-85), rng.randf_range(60,bounds.y-60))
	$Hull.scale.x = absf($Hull.scale.x) * (-1 if target.x < position.x else 1)

func _physics_process(delta):
	position = position.move_toward(target, speed * delta)
	if position.distance_to(target) < 1:
		_pick_target()
