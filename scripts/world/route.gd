extends Node2D

const Flight = preload("res://scripts/world/flight.gd")
const ATLAS = preload("res://art/skyports.png")
const TOWN := Rect2(0,0,625,610)
const MILL := Rect2(630,0,624,610)
const SHIP := Rect2(0,710,621,462)
const PORTS := [Vector2(260,298),Vector2(1190,650),Vector2(2130,300)]
const NAMES := ["Günışığı Limanı", "Rüzgâr İskelesi", "Kül Tersanesi"]
const INK := Color("132737")
const GOLD := Color("ffcd75")
const CREAM := Color("fff2d5")
const CENTER := Vector2(576,324)
var flight := Flight.new()
var camera := Vector2.ZERO
var clock := 0.0
var nearest := 0
var fog := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if Rect2(918,22,210,96).has_point(event.position):
				choose_destination((event.position-Vector2(928,33))/Vector2(190,74)*Flight.LIMIT)
			else:
				choose_destination(event.position+camera)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			flight.steer(flight.position)
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()

func choose_destination(point: Vector2) -> void:
	for port in PORTS:
		if point.distance_to(port) < 145:
			var side := -1 if flight.position.x < port.x else 1
			flight.steer(port + Vector2(215*side,40))
			return
	flight.steer(point)

func _process(delta: float) -> void:
	clock += delta
	flight.advance(minf(delta,0.05))
	camera = (flight.position-CENTER).round()
	fog = smoothstep(650.0,2020.0,flight.position.x)
	$Sky.material.set_shader_parameter("scroll",camera)
	$Sky.material.set_shader_parameter("storm",fog)
	for i in PORTS.size():
		if flight.position.distance_to(PORTS[i]) < flight.position.distance_to(PORTS[nearest]):
			nearest = i
	queue_redraw()

func caption(at: Vector2, words: String, size: int, color: Color = CREAM) -> void:
	draw_string(ThemeDB.fallback_font,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func plate(box: Rect2) -> void:
	draw_rect(box, Color("102333ed"))
	draw_rect(box.grow(-3), Color("b99660"),false,1)

func sprite(region: Rect2, point: Vector2, width: float, tint := Color.WHITE) -> void:
	var size := region.size * width/region.size.x
	draw_texture_rect_region(ATLAS,Rect2(point-size/2,size),region,tint)

func _draw() -> void:
	# Distant silhouettes move more slowly than the ship.
	for i in 12:
		if i == 3 or i == 5:
			continue
		var p := Vector2(i*273-280,170+sin(i*8.4)*134)-camera*0.42
		sprite(MILL if i%2 else TOWN,p,80+i%4*22,Color(.31,.49,.56,.23))
	for i in 9:
		var p := Vector2(i*390-120,230+cos(i*1.7)*104)-camera*.55
		for j in 4:
			var b := p+Vector2(j*13, sin(j*2.3)*9)
			var flap := sin(clock*4+j)*3
			draw_polyline([b+Vector2(-5,flap),b+Vector2(0,2),b+Vector2(5,flap)],Color("36465499"),1.6)
	for i in PORTS.size():
		var p: Vector2 = PORTS[i]-camera
		if not Rect2(-250,-250,1652,1148).has_point(p):
			continue
		var w: float = [294,220,350][i]
		sprite(MILL if i==2 else TOWN,p,w,Color("ffdfb4") if i==1 else Color.WHITE)
		var label_pos := p+Vector2(-92,w*.49)
		plate(Rect2(label_pos,Vector2(184,36)))
		caption(label_pos+Vector2(12,23),"◆",14,GOLD)
		caption(label_pos+Vector2(32,24),NAMES[i],16)
	var aim := flight.target-camera
	if aim.distance_to(CENTER)>4:
		draw_dashed_line(CENTER,aim,CREAM,2,9)
		draw_arc(aim,12+sin(clock*5)*3,0,TAU,32,GOLD,3)
	var sign_x := -1.0 if flight.facing_left else 1.0
	var bob := sin(clock*2.3)*3
	for i in 14:
		var t := fmod(clock*.8+i/14.0,1.0)
		var smoke := Vector2(-sign_x*(42+40*t),-20-t*42+bob)-flight.velocity*t*.23
		draw_circle(CENTER+smoke,3+8*t,Color(.98,.93,.81,.46*(1-t)))
	draw_set_transform(CENTER+Vector2(0,bob),flight.velocity.y*.00048*sign_x,Vector2(sign_x,1))
	sprite(SHIP,Vector2.ZERO,148)
	draw_set_transform(Vector2.ZERO)
	plate(Rect2(24,22,265,74))
	caption(Vector2(41,49),"S T E A M   P I R A T E S",14,GOLD)
	caption(Vector2(41,78),["Şafak Adaları","Rüzgâr Geçidi","Kül Havzası"][nearest],21)
	plate(Rect2(918,22,210,96))
	var ratio := Vector2(190,74)/Flight.LIMIT
	var origin := Vector2(928,33)
	draw_polyline([origin+PORTS[0]*ratio,origin+PORTS[1]*ratio,origin+PORTS[2]*ratio],Color("73838b"),1.5)
	for p in PORTS:
		draw_circle(origin+p*ratio,5,GOLD)
	draw_circle(origin+flight.position*ratio,4,Color("66efed"))
	plate(Rect2(24,580,465,44))
	caption(Vector2(40,608),"Sol tık  •  Rota çiz      Sağ tık  •  Dur      Harita  •  Hedef seç",15)
	if flight.position.distance_to(PORTS[nearest]) < 224 and flight.velocity.is_zero_approx():
		plate(Rect2(463,408,226,42))
		caption(Vector2(479,435),NAMES[nearest]+"  ·  Varış",16,GOLD)
