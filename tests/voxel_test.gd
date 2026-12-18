extends SceneTree

const Grid = preload("res://scripts/ortho/voxel_mesh.gd")
const Design = preload("res://scripts/ortho/ship_design.gd")

func _init() -> void:
	var grid := Grid.new()
	grid.put(0, 0, 0, Color.WHITE)
	grid.put(1, 0, 0, Color.WHITE)
	# Two adjacent voxels expose ten quads, each made of two triangles.
	assert(grid.bake().get_faces().size() == 60)
	var design := Design.new()
	var hull := design.build(false)
	assert(hull == Design.new().build(false))
	assert(hull != design.build(true))
	assert(hull.get_surface_count() == 1)
	assert(hull.get_aabb().size.x > 3.8)
	print("Voxel checks passed: hidden faces, cache, variants and scale")
	quit()
