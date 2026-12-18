extends RefCounted

# One mesh per moving part. Neighbouring solid cells share no internal faces.
const AXES := [Vector3i.RIGHT, Vector3i.UP, Vector3i.BACK]
const CELL := 0.08
var cells: Dictionary[Vector3i, Color] = {}

func put(x: int, y: int, z: int, color: Color) -> void:
	cells[Vector3i(x, y, z)] = color

func fill(start: Vector3i, end: Vector3i, color: Color) -> void:
	for x in range(start.x, end.x + 1):
		for y in range(start.y, end.y + 1):
			for z in range(start.z, end.z + 1):
				put(x, y, z, color)

func bake() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for point in cells:
		for axis in 3:
			for side in [-1, 1]:
				var normal: Vector3i = AXES[axis] * side
				if cells.has(point + normal):
					continue
				var center := Vector3(point) + Vector3(normal) * .5
				var u := Vector3(AXES[(axis + 1) % 3]) * .5
				var v := Vector3(AXES[(axis + 2) % 3]) * .5 * float(side)
				var shade := 1.0 if normal.y > 0 else (.58 if normal.y < 0 else .81)
				surface.set_color(cells[point].darkened(1.0 - shade))
				surface.set_normal(Vector3(normal))
				for corner in [-u-v, -u+v, u+v, -u-v, u+v, u-v]:
					surface.add_vertex((center + corner) * CELL)
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	surface.set_material(paint)
	surface.index()
	return surface.commit()
