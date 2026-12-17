@tool
extends Node2D

@export var title := "Liman"
@export var roof := Color("c8533c")
const INK := Color("23384a")
const GOLD := Color("ffda85")


func poly(points: Array, tint: Color):
	draw_colored_polygon(PackedVector2Array(points), tint)

func _draw():
	var a := Vector2(-154, 0)
	var b := Vector2(0, -77)
	var c := Vector2(154, 0)
	var d := Vector2(0, 77)
	var base := Vector2(0, 154)
	poly([a,d,base,Vector2(-92,86)],Color("79585a"))
	poly([c,d,base,Vector2(108,73)],Color("493e51"))
	for i in range(-5,6):
		var x := i*24
		var y := 76-absf(x)*0.5
		var h := 31+sin(i*5)*15
		poly([Vector2(x-12,y-10),Vector2(x+12,y-10),Vector2(x,y+h)],Color("906856") if i<0 else Color("614957"))
	for layer in range(3):
		draw_set_transform(Vector2(0, 15-layer*8))
		poly([a,b,c,d],[Color("604945"),Color("58825a"),Color("a8cb70")][layer])
	draw_set_transform(Vector2.ZERO)
	for i in range(11):
		draw_line(Vector2(0,47+i*6),Vector2(0,53+i*6),INK,38)
		draw_rect(Rect2(-17,47+i*6,34,5),Color("d79959"))
	for x in [-19,19]:
		for y in [64,101]:
			draw_rect(Rect2(x-3,y-9,6,15),INK)
			draw_rect(Rect2(x-3,y-9,6,4),GOLD)
	for p in [Vector2(-105,1), Vector2(-76,-22), Vector2(27,-39), Vector2(105,4), Vector2(74,22), Vector2(-65,25)]:
		draw_set_transform(p)
		draw_rect(Rect2(-3,-16,6,17),INK)
		for j in range(3):
			var w := 17-j*3
			var y := -6-j*11
			poly([Vector2(-w,y),Vector2(0,y-27),Vector2(w,y)], [Color("205552"),Color("247164"),Color("469364")][j])
	draw_set_transform(Vector2(-13,5))
	poly([Vector2(-45,-42),Vector2(0,-20),Vector2(0,22),Vector2(-45,0)],Color("ffe1a2"))
	poly([Vector2(45,-42),Vector2(0,-20),Vector2(0,22),Vector2(45,0)],Color("b97850"))
	draw_rect(Rect2(-27,-14,14,25),INK)
	for x in [10,26]:
		draw_rect(Rect2(x,-18,9,13),GOLD)
	poly([Vector2(-52,-42),Vector2(0,-86),Vector2(52,-42),Vector2(0,-16)],roof)
	poly([Vector2(0,-86),Vector2(52,-42),Vector2(0,-16)],roof.darkened(0.24))
	draw_rect(Rect2(-2,-114,4,31),INK)
	poly([Vector2(2,-114),Vector2(32,-107),Vector2(2,-100)],GOLD)
	draw_set_transform(Vector2.ZERO)
