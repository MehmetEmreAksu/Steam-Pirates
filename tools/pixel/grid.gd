extends RefCounted

# Each unit is one final art pixel. No filtering or subpixel coverage.
const INK := Color("211e32")
const SHALE := Color("42344b")
const ROCK := Color("705065")
const DUST := Color("a86e5e")
const WOOD := Color("713733")
const COPPER := Color("b45b37")
const AMBER := Color("e99241")
const GOLD := Color("ffcc64")
const IVORY := Color("fff0b7")
const BRICK := Color("972e37")
const RED := Color("e74d36")
const PINE := Color("163740")
const SEA := Color("176361")
const JADE := Color("2e9d83")
const FOAM := Color("7ed9ab")
const MOSS := Color("538442")
const LIME := Color("b0cd55")
const STEEL := Color("53697b")
const BLUE := Color("65b4c2")
const ICE := Color("c0eed6")
const PALETTE := [INK,SHALE,ROCK,DUST,WOOD,COPPER,AMBER,GOLD,IVORY,BRICK,RED,PINE,SEA,JADE,FOAM,MOSS,LIME,STEEL,BLUE,ICE]

var image: Image

func _init(side: int) -> void:
	image = Image.create_empty(side,side,false,Image.FORMAT_RGBA8)

func dot(x: int,y: int,c: Color) -> void:
	image.set_pixel(x,y,c)

func box(x: int,y: int,w: int,h: int,c: Color) -> void:
	image.fill_rect(Rect2i(x,y,w,h),c)

func line(a: Vector2i,b: Vector2i,c: Color) -> void:
	var delta := (b-a).abs()
	var count := maxi(delta.x,delta.y)
	for i in count+1:
		var p := Vector2(a).lerp(b,float(i)/maxi(count,1)).round()
		dot(int(p.x),int(p.y),c)

func oval(x: int,y: int,rx: int,ry: int,c: Color) -> void:
	for j in range(-ry,ry+1):
		var half := roundi(rx*sqrt(1.0-pow(j/(ry+.25),2)))
		box(x-half,y+j,half*2+1,1,c)

func polygon(coords: Array, c: Color) -> void:
	var points := PackedVector2Array()
	for i in range(0,coords.size(),2):
		points.append(Vector2(coords[i],coords[i+1]))
	var bounds := Rect2(points[0],Vector2.ZERO)
	for p in points:
		bounds = bounds.expand(p)
	for y in range(bounds.position.y,bounds.end.y+1):
		for x in range(bounds.position.x,bounds.end.x+1):
			if Geometry2D.is_point_in_polygon(Vector2(x,y),points):
				dot(x,y,c)

func outline() -> void:
	var mask := image.duplicate() as Image
	var rect := mask.get_used_rect()
	for y in range(rect.position.y,rect.end.y):
		for x in range(rect.position.x,rect.end.x):
			if mask.get_pixel(x,y).a > 0:
				for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var p := Vector2i(x,y)+Vector2i(step)
					if mask.get_pixelv(p).a == 0:
						image.set_pixelv(p,INK)
