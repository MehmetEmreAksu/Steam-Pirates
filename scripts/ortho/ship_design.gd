extends RefCounted

const Grid = preload("res://scripts/ortho/voxel_mesh.gd")
const INK := Color("29202b")
const OAK := Color("88432a")
const TEAK := Color("c37238")
const GOLD := Color("f4b951")
const LIGHT := Color("ffe29a")
const IRON := Color("434455")

const JADE := [Color("10393f"), Color("14535a"), Color("188186"), Color("58b8a2")]

const COAL := [Color("201c30"), Color("342838"), Color("524052"), Color("79606a")]

# Share immutable geometry across instances. Only node transforms animate.
static var hulls: Dictionary[bool, ArrayMesh] = {}
static var propeller_mesh: ArrayMesh
static var boiler_mesh: ArrayMesh

func build(pirate: bool) -> ArrayMesh:
	if hulls.has(pirate):
		return hulls[pirate]
	var grid := Grid.new()
	var trim := COAL if pirate else JADE
	_fittings(grid, trim)
	_gondola(grid, trim)
	_fins(grid, trim)
	hulls[pirate] = grid.bake()
	return hulls[pirate]

func envelope(pirate: bool) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/shaders/envelope.gdshader")
	material.set_shader_parameter("pirate",pirate)
	mesh.material = material
	return mesh

func _fittings(grid: Grid, trim: Array) -> void:
	grid.fill(Vector3i(23,16,-1), Vector3i(24,18,1), GOLD)
	grid.fill(Vector3i(-4,25,-2), Vector3i(4,26,2), INK)
	grid.fill(Vector3i(-3,27,-1), Vector3i(3,27,1), GOLD)
	grid.fill(Vector3i(-2,27,0), Vector3i(-2,32,0), INK)
	grid.fill(Vector3i(-8,30,0), Vector3i(-3,32,0), trim[2])
	grid.put(-9,32,0,trim[3])
	grid.put(-9,30,0,trim[3])

func _gondola(grid: Grid, trim: Array) -> void:
	for x in range(-19, 22):
		var width := roundi(6 * (1.0 - pow(absf(x / 22.0), 2)))
		var keel := -8 + roundi(7 * pow(absf(x / 21.0), 3))
		for y in range(keel, 1):
			var beam := maxi(1, width + floori(y * .44))
			var color := OAK if y % 2 == 0 else TEAK
			if y == keel or y == -1:
				color = INK
			if y == 0 or y == -5:
				color = GOLD
			grid.fill(Vector3i(x,y,-beam), Vector3i(x,y,beam), color)
	grid.fill(Vector3i(-12,1,-4), Vector3i(6,5,4), INK)
	grid.fill(Vector3i(-13,6,-5), Vector3i(7,6,5), trim[1])
	grid.fill(Vector3i(-11,7,-3), Vector3i(5,7,3), trim[2])
	for side in [-1,1]:
		for x in [-11,-6,-1]:
			grid.fill(Vector3i(x,2,5*side), Vector3i(x+2,5,5*side), Color("ffffd2"))
		for x in [-14,-5,5,14]:
			grid.fill(Vector3i(x,0,side*4), Vector3i(x,13,side*4), INK)
		for x in [-8,0,8]:
			grid.fill(Vector3i(x-1,-3,mini(4*side,8*side)),Vector3i(x+1,-2,maxi(4*side,8*side)),IRON)
			grid.put(x,-2,side*8,INK)
	grid.fill(Vector3i(-17,0,-1),Vector3i(-15,7,1),IRON)
	grid.fill(Vector3i(-18,7,-2),Vector3i(-14,8,2),TEAK)
	grid.fill(Vector3i(18,1,0),Vector3i(25,1,0),INK)
	grid.put(25,1,0,LIGHT)

func _fins(grid: Grid, trim: Array) -> void:
	for x in range(-26,-16):
		var length := 11 - (x+26)/2
		for z in range(-length,length+1):
			var edge := absi(z) == length or x == -26
			grid.put(x,16,z,GOLD if edge else trim[2])
		grid.fill(Vector3i(x,16,0),Vector3i(x,25-(x+26)/2,0),trim[1])
		grid.put(x,25-(x+26)/2,0,GOLD)

func propeller() -> ArrayMesh:
	if propeller_mesh:
		return propeller_mesh
	var grid := Grid.new()
	grid.fill(Vector3i(-1,-1,-1), Vector3i(1,1,1), INK)
	for side in [-1,1]:
		for i in range(2,9):
			grid.put(0,i*side,0,TEAK)
			grid.put(0,i*side,side,GOLD if i < 8 else LIGHT)
	propeller_mesh = grid.bake()
	return propeller_mesh

func boiler() -> ArrayMesh:
	if boiler_mesh:
		return boiler_mesh
	var grid := Grid.new()
	for side in [-1,1]:
		for y in range(0,12):
			var color := GOLD if y in [1,7,10] else IRON
			var z: int = side * 7
			grid.fill(Vector3i(8,y,z-1),Vector3i(11,y,z+1),color)
			if y in [3,4,5]:
				grid.put(9,y,side*8,LIGHT)
		grid.fill(Vector3i(8,0,mini(4*side,7*side)),Vector3i(11,0,maxi(4*side,7*side)),OAK)
	boiler_mesh = grid.bake()
	return boiler_mesh
