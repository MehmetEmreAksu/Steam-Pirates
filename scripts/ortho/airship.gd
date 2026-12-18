extends Node3D

const Flight = preload("res://scripts/world/flight.gd")
const Layout = preload("res://scripts/ortho/atlas_layout.gd")
const Exhaust = preload("res://scripts/ortho/exhaust.gd")
const COURIER = preload("res://assets/sprites/pixel_courier.png")
const UPGRADED = preload("res://assets/sprites/pixel_boiler.png")
const RAIDER = preload("res://assets/sprites/pixel_raider.png")

@export var pirate := false
var upgraded := false
var sprite := Sprite3D.new()
var clock := 0.0

func _ready() -> void:
	sprite.name = "HeadingSprite"
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.texture = RAIDER if pirate else COURIER
	sprite.hframes = Layout.COLUMNS
	sprite.vframes = Layout.ROWS
	sprite.pixel_size = 1.0 / Layout.PIXELS_PER_UNIT
	sprite.offset.y = Layout.LIFT
	sprite.render_priority = 1
	add_child(sprite)
	var exhaust := Exhaust.new()
	add_child(exhaust)
	exhaust.position = Vector3(-1.28,.72,0)

func pose(angle: float, delta: float) -> void:
	rotation.y = rotate_toward(rotation.y, -angle, delta * 6)
	idle(delta)

func idle(delta: float) -> void:
	clock += delta
	sprite.offset.y = Layout.LIFT + roundf(sin(clock*2.5))
	sprite.frame = Layout.index(rotation.y)
	if not pirate:
		sprite.texture = UPGRADED if upgraded else COURIER

func present(ship: Flight, delta: float) -> void:
	if ship.velocity.length() > 1:
		rotation.y = rotate_toward(rotation.y, -ship.velocity.angle(), delta*4)
	idle(delta)
