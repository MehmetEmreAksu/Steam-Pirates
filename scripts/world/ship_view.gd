extends Sprite2D

const Flight = preload("res://scripts/world/flight.gd")
var clock := 0.0

func _ready() -> void:
	texture = preload("res://art/merchant.tres")
	scale = Vector2.ONE * 148.0 / texture.get_width()
	var steam := CPUParticles2D.new()
	steam.local_coords = false
	steam.amount = 16
	steam.lifetime = 1.15
	steam.direction = Vector2.UP
	steam.gravity = Vector2(-8, -20)
	steam.initial_velocity_min = 12
	steam.initial_velocity_max = 24
	steam.scale_amount_min = 4
	steam.scale_amount_max = 8
	steam.color_ramp = Gradient.new()
	steam.color_ramp.colors = PackedColorArray([Color(1,.93,.8,.52), Color(1,1,1,0)])
	steam.name = "Steam"
	add_child(steam)

func present(ship: Flight, delta: float) -> void:
	clock += delta
	position = ship.position + Vector2(0, sin(clock * 2.3) * 3)
	flip_h = ship.facing_left
	var direction := -1 if flip_h else 1
	rotation = ship.velocity.y * .00048 * direction
	$Steam.position = Vector2(-42 * direction, -20) / scale.x
