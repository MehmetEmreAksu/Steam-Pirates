extends "res://tools/pixel/grid.gd"

const SIDE := 64

func draw_port(index: int) -> Image:
	_cliff(index)
	match index:
		0: _lighthouse()
		1: _mill()
		2: _forge()
	_pier()
	outline()
	return image

func _cliff(index: int) -> void:
	polygon([4,32,11,25,47,24,55,31,53,40,47,43,45,49,40,48,37,55,32,53,29,60,25,56,22,49,16,51,13,44,7,42],SHALE)
	polygon([5,34,31,37,28,57,24,47,20,45,17,49,14,41,9,41],ROCK)
	polygon([6,35,15,36,13,42,9,40],DUST)
	polygon([15,37,21,38,17,48],SHALE)
	polygon([32,39,43,37,36,52,33,50],INK)
	polygon([37,38,43,37,39,44,36,48],ROCK)
	polygon([45,36,52,34,50,39,45,45],ROCK)
	box(23,41,2,5,DUST)
	box(30,44,1,7,SHALE)
	oval(29,32,25,8,INK)
	oval(29,30,25,8,WOOD)
	oval(29,29,25,8,[MOSS,AMBER,STEEL][index])
	oval(24,29,20,6,[LIME,GOLD,ROCK][index])
	for x in [9,14,32,39]:
		box(x,36,3,2,[SEA,COPPER,SHALE][index])
	if index == 0:
		polygon([12,34,18,35,17,47,14,54,14,41],BLUE)
		box(13,35,2,8,ICE)
		box(16,44,1,5,ICE)
		dot(14,56,ICE)

func _pier() -> void:
	for i in 6:
		box(41+i*3,32,3,5,WOOD)
		box(41+i*3,32,2,3,AMBER)
		box(41+i*3,32,2,1,GOLD)
	for x in [42,55]:
		box(x,30,2,10,INK)
		box(x,30,2,2,GOLD)
		box(x,33,1,5,COPPER)
	line(Vector2i(48,42),Vector2i(54,37),WOOD)

func _pine(x: int,y: int) -> void:
	box(x-1,y-4,2,5,WOOD)
	for n in 3:
		var top := y-16+n*4
		for r in 6:
			var w := (r+n)/2
			box(x-w,top+r,w*2+1,1,PINE)
			box(x-w,top+r,w+1,1,JADE if n == 0 else SEA)
		dot(x-1,top+2,FOAM)

func _house(x: int,y: int) -> void:
	box(x,y,10,7,WOOD)
	box(x,y,7,6,IVORY)
	box(x+2,y+2,2,4,INK)
	box(x+5,y+1,1,2,COPPER)
	polygon([x-2,y,x+2,y-5,x+8,y-5,x+11,y],BRICK)
	polygon([x-1,y-1,x+2,y-5,x+6,y-5,x+4,y-1],RED)
	box(x+2,y-5,6,1,AMBER)

func _lighthouse() -> void:
	_pine(11,31)
	_pine(46,29)
	_house(15,23)
	box(26,16,12,16,WOOD)
	box(26,16,8,15,IVORY)
	box(34,17,3,13,AMBER)
	box(25,25,14,2,COPPER)
	box(29,28,3,4,INK)
	box(24,15,16,2,INK)
	box(26,11,12,4,AMBER)
	box(28,11,5,4,IVORY)
	for x in [26,31,36]:
		box(x,11,1,4,WOOD)
	polygon([23,10,30,4,33,4,40,10],PINE)
	polygon([24,10,30,4,32,4,30,10],JADE)
	box(31,2,1,4,INK)
	box(32,2,6,2,RED)
	oval(30,21,4,4,INK)
	oval(30,21,3,3,GOLD)
	box(30,19,1,3,WOOD)
	box(30,21,3,1,WOOD)
	_house(39,26)
	_pine(21,35)

func _mill() -> void:
	for i in 4:
		line(Vector2i(7+i*4,27),Vector2i(15+i*4,34),COPPER)
		line(Vector2i(8+i*4,27),Vector2i(16+i*4,34),IVORY)
	_house(39,24)
	polygon([21,32,26,14,34,14,39,32],COPPER)
	polygon([21,32,26,14,31,14,32,32],IVORY)
	box(26,28,4,5,WOOD)
	polygon([20,15,28,7,32,7,40,15],BRICK)
	box(23,13,10,2,RED)
	var hub := Vector2i(28,17)
	for i in 4:
		var dir := Vector2i(1,1)
		for j in i:
			dir = Vector2i(-dir.y,dir.x)
		var cross := Vector2i(-dir.y,dir.x)
		var a := hub + dir*3
		var b := hub + dir*12
		var c := b + cross*3
		var d := hub + dir*5 + cross*3
		polygon([a.x,a.y,b.x,b.y,c.x,c.y,d.x,d.y],IVORY)
		line(hub,b,WOOD)
		line(c,d,WOOD)
		line(c,b,WOOD)
		line(a,d,WOOD)
		line(a,b,INK)
	oval(28,17,3,3,INK)
	oval(28,17,2,2,AMBER)
	dot(28,17,IVORY)

func _forge() -> void:
	for x in [13,23,43]:
		var y := 5 if x==23 else 10
		box(x,y,6,22,SHALE)
		box(x,y,3,21,COPPER)
		for i in [0,6]:
			box(x-1,y+i,8,2,INK)
			box(x,y+i,4,1,AMBER)
	oval(33,21,12,10,PINE)
	oval(30,21,8,9,SEA)
	box(29,13,2,6,JADE)
	box(10,21,39,11,SHALE)
	box(9,20,41,2,COPPER)
	for x in [12,18,40,45]:
		box(x,24,3,6,RED)
		box(x,26,3,4,GOLD)
	for i in 8:
		var p := Vector2i(Vector2.from_angle(i*PI/4)*10)
		box(30+p.x-2,27+p.y-2,4,4,AMBER)
	oval(30,27,9,9,WOOD)
	oval(30,27,8,8,AMBER)
	oval(30,27,6,6,INK)
	for i in 6:
		line(Vector2i(30,27),Vector2i(30,27)+Vector2i(Vector2.from_angle(i*PI/3)*7),GOLD)
	oval(30,27,3,3,COPPER)
	oval(30,27,1,1,IVORY)
