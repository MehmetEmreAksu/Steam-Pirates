extends CPUParticles3D

func _ready() -> void:
	position = Vector3(-1.2,.46,0)
	local_coords = false
	direction = Vector3(-1,1,0)
	gravity = Vector3(0,.45,0)
	initial_velocity_min = .65
	initial_velocity_max = 1.2
	lifetime = 1.5
	amount = 14
	var puff := SphereMesh.new()
	puff.radius = .095
	puff.height = .19
	var vapor := StandardMaterial3D.new()
	vapor.vertex_color_use_as_albedo = true
	vapor.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puff.material = vapor
	mesh = puff
	color_ramp = Gradient.new()
	color_ramp.colors = PackedColorArray([Color(1,1,1,.75), Color(1,1,1,0)])
