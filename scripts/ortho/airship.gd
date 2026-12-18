extends "res://scripts/ortho/geometry.gd"

const Flight = preload("res://scripts/world/flight.gd")
const BRASS := "f2a545"
const IRON := "283747"
var rotor: MeshInstance3D
var clock := 0.0

func _ready() -> void:
	# Hull and cabin. Local +X points toward the bow.
	drum(Vector3(0,-.45,0), .28, .52, .56, "78422e").scale.x = 2.9
	drum(Vector3(0,-.16,0), .54, .55, .09, BRASS).scale.x = 2.9
	box(Vector3(-.25,.02,0), Vector3(1.35,.48,.75), IRON)
	for side in [-1,1]:
		for i in 4:
			box(Vector3(-.72+i*.32,.04,side*.38), Vector3(.19,.2,.025),"ffcc65")
		for x in [-.93,.93]:
			box(Vector3(x,.22,.36*side),Vector3(.045,.85,.045),IRON)
		box(Vector3(-1.73,1,.55*side),Vector3(.85,.075,.69),"17797d")
	# Segmented gas envelope with separate brass retaining hoops.
	var radii := [.08,.4,.66,.8,.86,.88,.86,.8,.66,.4,.08]
	for i in 10:
		var color := "178387" if i in [0,1,4,5,9] else "ffda8c"
		drum(Vector3((i-4.5)*.38,1.16,0), radii[i], radii[i+1], .38, color, 12).rotation.z = -PI/2
		if i > 0:
			var r: float = radii[i]+.025
			drum(Vector3((i-5)*.38,1.16,0),r,r,.045,"9e5626",12).rotation.z = -PI/2
	box(Vector3(-1.75,1.57,0),Vector3(.65,.98,.09),"156271").rotation.z = .35
	drum(Vector3(-1.19,.03,0),.15,.15,.74,IRON)
	drum(Vector3(-1.19,.4,0),.18,.18,.09,BRASS)
	rotor = box(Vector3(-1.61,-.33,0),Vector3(.09,.14,1.32),BRASS)
	var steam := CPUParticles3D.new()
	steam.position = Vector3(-1.2,.46,0)
	steam.local_coords = false
	steam.direction = Vector3(-1,1,0)
	steam.gravity = Vector3(0,.45,0)
	steam.initial_velocity_min = .65
	steam.initial_velocity_max = 1.2
	steam.lifetime = 1.5
	steam.amount = 14
	var puff := SphereMesh.new()
	puff.radius = .095
	puff.height = .19
	var vapor := StandardMaterial3D.new()
	vapor.vertex_color_use_as_albedo = true
	vapor.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puff.material = vapor
	steam.mesh = puff
	steam.color_ramp = Gradient.new()
	steam.color_ramp.colors = PackedColorArray([Color(1,1,1,.75), Color(1,1,1,0)])
	add_child(steam)

func present(ship: Flight, delta: float) -> void:
	clock += delta
	position.y = .08 * sin(clock * 2)
	if ship.velocity.length() > 1:
		var heading := -ship.velocity.angle()
		rotation.z = clampf(angle_difference(rotation.y, heading), -.15, .15)
		rotation.y = rotate_toward(rotation.y, heading, delta*4)
	else:
		rotation.z = move_toward(rotation.z, 0, delta)
	rotor.rotation.x += delta * (5 + ship.velocity.length() * .06)
