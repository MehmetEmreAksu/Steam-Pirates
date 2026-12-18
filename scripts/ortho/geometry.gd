extends Node3D

# Small, flat-shaded meshes for the prototype. Dimensions use world units.
var materials := {}

func part(mesh: PrimitiveMesh, at: Vector3, color: String) -> MeshInstance3D:
	if not materials.has(color):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color(color)
		paint.roughness = .82
		materials[color] = paint
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = materials[color]
	item.position = at
	add_child(item)
	return item

func box(at: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(mesh, at, color)

func drum(at: Vector3, bottom: float, top: float, height: float, color: String, sides := 10) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 0
	var surface := SurfaceTool.new()
	surface.create_from(mesh, 0)
	surface.set_smooth_group(-1)
	surface.generate_normals()
	var item := part(mesh, at, color)
	item.mesh = surface.commit()
	return item
