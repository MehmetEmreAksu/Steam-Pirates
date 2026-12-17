@tool
extends Node2D

func _draw():
	var ink := Color("263449")
	draw_set_transform(Vector2.ZERO,0,Vector2(1,0.5))
	draw_circle(Vector2(0,59),31,Color("24445b44"))
	draw_set_transform(Vector2.ZERO)
	for x in [-19,19]:
		draw_line(Vector2(x,-7),Vector2(x,17),ink,3)
	draw_colored_polygon([Vector2(-33,12),Vector2(36,12),Vector2(19,27),Vector2(-21,27)],ink)
	draw_line(Vector2(-30,14),Vector2(31,14),Color("f1ab54"),4)
	for x in [-12,0,12]:
		draw_circle(Vector2(x,21),2,Color("ffe397"))
	draw_set_transform(Vector2(0,-12),0,Vector2(1,0.56))
	draw_circle(Vector2.ZERO,41,ink)
	draw_circle(Vector2.ZERO,37,Color("d55138"))
	draw_circle(Vector2(0,-6),31,Color("f48045"))
	draw_line(Vector2(-33,-9),Vector2(34,-9),Color("ffe5a0"),10)
	draw_set_transform(Vector2.ZERO)
	draw_line(Vector2(-37,2),Vector2(-37,22),ink,4)
