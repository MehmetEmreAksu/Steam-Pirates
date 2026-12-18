extends "res://tools/pixel/grid.gd"

# Paint silhouettes on the destination grid. The angle changes the keel,
# fabric panels and fittings together. No source mesh or render texture.
const MID := Vector2(24,31)
const RISE := .54
const SUN := Vector3(-.4,.78,.48)
var axis: Vector2
var pirate: bool

func project(x: float, height: float, side := 0.0) -> Vector2i:
	var p := x*axis + side*axis.orthogonal()
	return Vector2i((MID + Vector2(p.x,p.y*RISE-height)).round())

func draw_ship(angle: float, variant: int) -> Image:
	axis = Vector2.from_angle(angle)
	pirate = variant == 2
	_keel()
	_tail()
	_canopy()
	_flag()
	if variant == 1:
		_boiler()
	outline()
	return image

func _keel() -> void:
	var length := roundi(11*absf(axis.x))+4
	var depth := roundi(5*absf(axis.y))+2
	oval(24,33,length-3,depth+1,WOOD)
	oval(24,32,length-1,depth+1,COPPER)
	oval(24,31,length,depth+1,INK)
	oval(24,30,length,depth,GOLD)
	oval(24,29,length-1,depth,WOOD)
	line(project(9,1),project(19,2),INK)
	line(project(10,2),project(18,3),GOLD)
	var cabin := project(-2,3)
	box(cabin.x-6,cabin.y-2,13,6,INK)
	box(cabin.x-6,cabin.y-2,13,1,COPPER)
	for i in [-4,0,4]:
		box(cabin.x+i-1,cabin.y,2,2,IVORY)
	for i in [-10,10]:
		line(project(i,0),project(i,10),WOOD)
	if absf(axis.x) > .42:
		for i in [-7,0,7]:
			var gun := project(i,-1,signf(axis.x)*2)
			box(gun.x-1,gun.y-1,3,2,INK)
			dot(gun.x-1,gun.y-1,STEEL)

func _tail() -> void:
	var fin := project(-17,14)
	box(fin.x-2,fin.y-4,5,9,BRICK if pirate else SEA)
	box(fin.x-2,fin.y+2,5,2,BRICK if pirate else PINE)
	box(fin.x-2,fin.y-4,5,1,GOLD)
	var prop := project(-18,0)
	line(project(-10,0),prop,INK)
	box(prop.x,prop.y-4,1,9,INK)
	box(prop.x,prop.y-4,1,3,AMBER)
	box(prop.x,prop.y+2,1,3,AMBER)
	box(prop.x-1,prop.y-1,3,2,GOLD)

func _canopy() -> void:
	# Intersect each pixel ray with the pitched balloon. Quantize highlights
	# and band widths explicitly rather than scaling a detailed illustration.
	var forward := Vector3(axis.x, -axis.y*RISE, -axis.y*sqrt(1-RISE*RISE))
	var inv := 1.0/64.0
	var diff := 1.0/(16.0*16.0) - inv
	var a := inv + diff*forward.z*forward.z
	var fabric := [BRICK, RED, AMBER] if pirate else [COPPER,GOLD,IVORY]
	var accent := [INK,SHALE,ROCK] if pirate else [PINE,SEA,JADE]
	for y in range(-13,14):
		for x in range(-16,17):
			var uv := Vector3(x,-y,0)
			var u := uv.dot(forward)
			var b := diff*u*forward.z
			var c := inv*uv.length_squared()+diff*u*u-1.0
			var det := b*b-a*c
			if det < 0:
				continue
			uv.z = (sqrt(det)-b)/a
			var along := absf(uv.dot(forward))
			var normal := (inv*uv + diff*uv.dot(forward)*forward).normalized()
			var light := normal.dot(SUN)
			var shade := 0 if light < .14 else (1 if light < .78 else 2)
			var color: Color = fabric[shade]
			if along < 4 or along > 12:
				color = accent[shade]
			if absf(along-4) < .62 or absf(along-12) < .58:
				color = INK if shade == 0 else WOOD
			if normal.z < .19:
				color = INK
			dot(24+x,17+y,color)
	# Unit badge faces the camera, even when the ship is turning.
	if absf(axis.x) > .7:
		var badge := Vector2i(24-roundi(axis.y*axis.x*7),18)
		oval(badge.x,badge.y,2,2,GOLD if not pirate else IVORY)
		box(badge.x-1,badge.y,3,1,INK)
		if not pirate:
			box(badge.x,badge.y-1,1,3,INK)

func _flag() -> void:
	var mast := project(-2,23)
	box(mast.x,mast.y-3,1,8,INK)
	var left := mast.x-5 if axis.x >= 0 else mast.x+1
	box(left,mast.y-3,5,3,BRICK if pirate else SEA)
	box(left,mast.y-3,5,1,RED if pirate else FOAM)

func _boiler() -> void:
	var stack := project(8,1,signf(axis.x)*5)
	box(stack.x-2,stack.y-5,5,7,INK)
	box(stack.x-1,stack.y-4,3,4,RED)
	box(stack.x-2,stack.y-6,5,2,GOLD)
	box(stack.x-1,stack.y-1,3,1,AMBER)
