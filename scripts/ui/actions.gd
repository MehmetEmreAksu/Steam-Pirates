extends Control

signal combat_requested(action: String)
var locked := false

const ChartCamera = preload("res://scripts/ortho/chart_camera.gd")
const Session = preload("res://scripts/core/session.gd")
const Battle = preload("res://scripts/combat/skirmish.gd")
const GOLD := Color("ffda90")
const WHITE := Color("f5f2e6")
const MINT := Color("76e6d1")
const RED := Color("ff9175")
const INK := Color("101f2af2")
var game: Session
var camera: ChartCamera
var buttons := {}
var active := {}

func setup(session: Session, view: ChartCamera) -> void:
	game = session
	camera = view
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for key in ["buy","sell","upgrade","turn","0","1","2","guard","resume","hunt"]:
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 15)
		button.add_theme_color_override("font_color", GOLD)
		for state in ["normal","hover","pressed","disabled"]:
			var style := StyleBoxFlat.new()
			style.bg_color = Color("234f59") if state == "normal" else Color("34767e")
			if state == "disabled":
				style.bg_color = Color("243340")
			style.set_corner_radius_all(4)
			button.add_theme_stylebox_override(state, style)
		button.pressed.connect(perform.bind(key))
		add_child(button)
		buttons[key] = button

func perform(key: String) -> void:
	match game.phase:
		Session.Phase.SAIL:
			if key == "hunt":
				game.sail(Session.PIRATE)
			else:
				game.trade(key)
		Session.Phase.BATTLE:
			combat_requested.emit(key)
			return
		Session.Phase.RESULT:
			if key == "resume":
				game.resume()
	refresh()

func action(key: String, title: String, x: float, width: float, enabled := true) -> void:
	var button: Button = buttons[key]
	button.text = title
	match key:
		"0": button.tooltip_text = "Saçma: yakın mesafede güçlü, uzaklaştıkça dağılır."
		"1": button.tooltip_text = "Standart: az buhar harcar, orta mesafede güçlü."
		"2": button.tooltip_text = "Uzun namlu: pruva zırhını deler, uzakta daha güçlü."
		"turn": button.tooltip_text = "Yan topları çevir. Borda atışı +8 hasar."
	button.position = Vector2(x, size.y-64)
	button.size = Vector2(width,44)
	button.disabled = locked or not enabled
	active[key] = true

func refresh(busy := false) -> void:
	locked = busy
	if locked:
		for button in buttons.values():
			button.disabled = true
		queue_redraw()
		return
	size = get_viewport_rect().size
	active.clear()
	var x := size.x / 2
	match game.phase:
		Session.Phase.SAIL:
			action("hunt","Korsana git",size.x-164,144)
			if game.navigation.arrived():
				var port = game.navigation.DATA[game.navigation.nearest]
				action("buy","Tahıl al   %d" % port.grain_price,x-225,130)
				action("sell","Sat   %d" % port.grain_price,x-85,120)
				if port.shipyard:
					action("upgrade","Yeni kazan   60",x+45,165,not game.voyage.upgraded)
		Session.Phase.RESULT:
			action("resume","Seyre dön",x-85,170)
		Session.Phase.BATTLE:
			var battle := game.battle
			action("turn","Borda aç   1",x-510,148,not battle.broadside() and battle.steam >= 1)
			for i in Battle.WEAPONS.size():
				var title := "%s   %d B  /  %d HP" % [Battle.WEAPONS[i], Battle.COST[i], battle.damage(i)]
				action(str(i), title, x-352 + i*232, 222, battle.steam >= Battle.COST[i])
			action("guard","Savun   −12",x+344,166)
	for key in buttons:
		buttons[key].visible = active.has(key)
	queue_redraw()

func label(at: Vector2, text: String, color := WHITE, font_size := 16) -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color("11202b"))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func ring(center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 65:
		points.append(camera.screen_point(center + radius * Vector2.from_angle(i * TAU / 64)))
	draw_polyline(points, color, 2, true)

func show_plan(battle: Battle) -> void:
	var start := camera.screen_point(battle.opponent)
	var target := camera.screen_point(battle.pirate_target())
	var intent: String = ["Saçma menzili", "Uzun menzil", "Kıça yönel"][battle.turn % 3]
	if target.distance_to(start) <= 1:
		intent = "Konumu koru"
	else:
		var delta := target - start
		draw_line(start,target,INK,4)
		draw_dashed_line(start,target,RED,2,6)
		draw_circle(target,7,INK)
		draw_circle(target,4,RED)
		var arrow := delta.normalized() * 11
		draw_colored_polygon([target,target-arrow.rotated(.5),target-arrow.rotated(-.5)],RED)
	label(Vector2(size.x-390,96),"Atış sonrası: " + intent, RED, 15)

var area_key := []
var outside := PackedVector2Array()
var inside := PackedVector2Array()

func movement_area(battle: Battle) -> void:
	var key := [battle.position,battle.opponent,battle.steam,size,camera.position]
	if key != area_key:
		area_key = key
		_build_area(battle)
	var origin := camera.screen_point(battle.position)
	for i in range(1, outside.size()):
		if absf((outside[i]-origin).cross(outside[i-1]-origin)) > .01:
			draw_colored_polygon([origin, outside[i-1], outside[i]], Color(.23,.85,.72,.065))
		if i % 2 == 0:
			draw_line(inside[i-1],inside[i],Color(.9,1,.92,.75),1.5)
	draw_polyline(outside, MINT, 2, true)

func _build_area(battle: Battle) -> void:
	# Draw only reachable distances including the limits imposed by the opponent.
	outside.clear()
	inside.clear()
	for i in 97:
		var ray := Vector2.from_angle(TAU*i/96.0)
		var low := 0.0
		var high := Battle.Maneuver.RADIUS if battle.steam >= 2 else Battle.Maneuver.SHORT
		for step in 8:
			var mid := (low + high) / 2
			if Battle.Maneuver.clear_path(battle.position,battle.position+ray*mid,battle.opponent,battle.arena_center):
				low = mid
			else:
				high = mid
		outside.append(camera.screen_point(battle.position+ray*low))
		inside.append(camera.screen_point(battle.position+ray*minf(low,Battle.Maneuver.SHORT)))

func _draw() -> void:
	if not game:
		return
	var mid := size.x / 2
	if game.phase == Session.Phase.SAIL:
		var v := game.voyage
		label(Vector2(24,66),"%d altın    ·    Tahıl  %d/4    ·    Kazan  %d" % [v.gold,v.grain,2 if v.upgraded else 1],GOLD)
		var target := camera.screen_point(Session.PIRATE)
		if target.y > 168:
			label(target + Vector2(-34,-112),"KORSAN",RED,14)
		var hint := "Kırmızı hedefe yelken aç veya bir liman seç."
		if game.approaching:
			hint = "Korsana yaklaşıyorsun   ·   Sağ tıkla dur"
		elif v.upgraded:
			hint = "Yeni kazan hazır   ·   Savaşa 8 buharla başla"
		elif v.gold >= 60:
			hint = "Kül Tersanesi'nde kazanı yükselt."
		if game.navigation.arrived() and v.gold < 60:
			hint = "Tahıl fiyatı   ·   Günışığı 12    /    Rüzgâr 7    /    Kül 20"
		if game.message != "":
			hint = game.message
		label(Vector2(20,size.y-87),hint)
		return
	draw_rect(Rect2(0,size.y-109,size.x,109), INK)
	if game.phase == Session.Phase.RESULT:
		label(Vector2(mid-142,size.y-80),game.message,GOLD,18)
		return
	var battle := game.battle
	var origin := camera.screen_point(battle.position)
	if locked:
		label(Vector2(mid-85,size.y-83),"Hamle uygulanıyor…",GOLD)
		return
	show_plan(battle)
	if battle.turn % 3 == 0:
		ring(battle.locked_point,64,RED)
	if not battle.moved and battle.steam >= 1:
		movement_area(battle)
		var point := camera.screen_to_chart(get_local_mouse_position())
		if battle.can_move(point):
			draw_dashed_line(origin,get_local_mouse_position(),MINT,2)
			var heading := battle.projected_heading(point)
			var face: String = Battle.Guns.NAMES[Battle.Guns.zone(point, heading, battle.opponent)]
			var target_face: String = Battle.Guns.NAMES[Battle.Guns.zone(battle.opponent, battle.enemy_heading, point)]
			var hint := "%d B  ·  %s  ·  Gelen %d  ·  Hedef: %s" % [battle.move_cost(point),face, battle.incoming(point), target_face]
			var at := get_local_mouse_position() + Vector2(12,-14)
			at.x = minf(at.x, size.x - 365)
			label(at,hint,MINT)
			var hits := PackedStringArray()
			for i in Battle.WEAPONS.size():
				var affordable: bool = battle.steam - battle.move_cost(point) >= Battle.COST[i]
				var hit := Battle.Guns.volley(i,point,heading,battle.opponent,battle.enemy_heading)
				hits.append("%s %s" % [Battle.WEAPONS[i], str(hit) if affordable else "—"])
			label(at + Vector2(0,21),"   ·   ".join(hits),GOLD,14)
		elif point.distance_to(battle.position) <= Battle.Maneuver.RADIUS and point.distance_to(battle.position) > 5:
			label(get_local_mouse_position()+Vector2(12,-14),"Menzil dışı",RED)
	var threat: String = ["Kilitli atış","Saçma","Uzun namlu"][battle.turn%3]
	label(Vector2(24,40),"TUR %02d     Gövde %d     Buhar %d/%d" % [battle.turn,battle.hull,battle.steam,battle.capacity],MINT,20)
	label(Vector2(24,70),battle.report)
	label(Vector2(size.x-390,40),"Korsan  %d HP   ·   %s  −%d" % [battle.enemy,threat,battle.incoming(battle.position)],RED,18)
	var angle: String = Battle.Guns.NAMES[Battle.Guns.zone(battle.position,battle.heading,battle.opponent)]
	var enemy_side: String = Battle.Guns.NAMES[Battle.Guns.zone(battle.opponent,battle.enemy_heading,battle.position)]
	label(Vector2(size.x-390,70),"Hedef: %s   ·   Açık yüzün: %s" % [enemy_side,angle],GOLD)
	if battle.broadside():
		angle += " +8"
	label(Vector2(mid-473,size.y-81),"%s    ·    Sol tık: ilerle (1–2)    ·    Sağ tık: yönel (1)    ·    Ateş veya savunma turu bitirir" % angle,GOLD)
