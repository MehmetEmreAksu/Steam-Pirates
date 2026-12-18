extends Node2D

const Navigation = preload("res://scripts/world/navigation.gd")
const ATLAS = preload("res://art/skyports.png")
const TOWN := Rect2(0, 0, 625, 610)
const MILL := Rect2(630, 0, 624, 610)
const WIDTHS := [294, 220, 350]
var clock := 0.0
var scroll := Vector2.ZERO
var destination := Vector2.ZERO

func present(offset: Vector2, target: Vector2, storm: float, delta: float) -> void:
	clock += delta
	scroll = offset
	destination = target
	$Sky.position = offset
	$Sky.size = get_viewport_rect().size
	$Sky.material.set_shader_parameter("scroll", offset)
	$Sky.material.set_shader_parameter("storm", storm)
	queue_redraw()

func sprite(region: Rect2, point: Vector2, width: float, tint := Color.WHITE) -> void:
	var size := region.size * width/region.size.x
	draw_texture_rect_region(ATLAS,Rect2(point-size/2,size),region,tint)

func _draw() -> void:
	draw_set_transform(scroll)
	# Distant silhouettes move more slowly than the ship.
	for i in 12:
		if i == 3 or i == 5:
			continue
		var p := Vector2(i*273-280,170+sin(i*8.4)*134)-scroll*0.42
		sprite(MILL if i%2 else TOWN,p,80+i%4*22,Color(.31,.49,.56,.23))
	for i in 9:
		var p := Vector2(i*390-120,230+cos(i*1.7)*104)-scroll*.55
		for j in 4:
			var b := p+Vector2(j*13, sin(j*2.3)*9)
			var flap := sin(clock*4+j)*3
			draw_polyline([b+Vector2(-5,flap),b+Vector2(0,2),b+Vector2(5,flap)],Color("36465499"),1.6)
	draw_set_transform(Vector2.ZERO)
	for i in Navigation.PORTS.size():
		var tint := Color("ffdfb4") if i == 1 else Color.WHITE
		sprite(MILL if i == 2 else TOWN, Navigation.PORTS[i], WIDTHS[i], tint)
	if destination.distance_to($Ship.position) > 4:
		draw_dashed_line($Ship.position, destination, Color("fff2d5"), 2, 9)
		draw_arc(destination, 12 + sin(clock * 5) * 3, 0, TAU, 32, Color("ffcd75"), 3)
