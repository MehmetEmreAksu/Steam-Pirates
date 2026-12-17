extends Node2D

const Duel = preload("res://scripts/duel.gd")
const INK := Color("152235")
const GOLD := Color("ffce77")
var duel = Duel.new()
var started := false
var report := "Korsan sancak tarafında! Gemini koru ve rakibi düşür."
var primary := Button.new()
var defend := Button.new()
var clock := 0.0

func _ready():
	for button in [primary, defend]:
		add_child(button)
		button.size = Vector2(232, 54)
		button.add_theme_font_size_override("font_size", 18)
		button.add_theme_color_override("font_color", INK)
		button.add_theme_color_override("font_hover_color", INK)
		for state in ["normal", "hover", "pressed"]:
			var style := StyleBoxFlat.new()
			style.bg_color = GOLD if button == primary else Color("85ded7")
			if state != "normal":
				style.bg_color = style.bg_color.lightened(0.3)
			button.add_theme_stylebox_override(state, style)
	primary.pressed.connect(_primary)
	defend.pressed.connect(_play.bind(true))
	_refresh()

func _primary():
	if started and not duel.finished():
		_play(false)
	else:
		duel = Duel.new()
		started = true
		report = "Düşmanın sıradaki atışını takip et."
		_refresh()

func _play(guard: bool):
	report = duel.play(guard)
	_refresh()

func _refresh():
	defend.visible = started and not duel.finished()
	defend.position = Vector2(488, 453)
	defend.text = "Savun  ·  10 karşı hasar" if duel.incoming() == 35 else "Savun  ·  7 hasar al"
	primary.position = Vector2(240 if defend.visible else 364, 453)
	primary.text = "Saldır  ·  20 hasar" if defend.visible else ("Yeniden başla" if started else "Başla")
	primary.grab_focus()

func _process(delta):
	clock += delta
	queue_redraw()

func caption(s: String, x: int, y: int, size: int, color := Color.WHITE):
	draw_string(ThemeDB.fallback_font, Vector2(x - 300, y), s, HORIZONTAL_ALIGNMENT_CENTER, 600, size, color)

func box(x, y, w, h, color):
	draw_rect(Rect2(x, y, w, h), color)

func ship(x, direction, paint):
	draw_set_transform(Vector2(x, round(229 + sin(clock * 1.6 + direction) * 5)), 0, Vector2(direction * 4, 4))
	for i in [-14, 12]:
		box(i, -6, 1, 15, INK)
	for i in range(-24, 24):
		var h := roundi(10 * sqrt(1 - pow((i + 0.5) / 24.0, 2)))
		box(i, -12-h, 1, 2*h, INK)
		box(i, -11-h, 1, 2*h-2, paint.darkened(0.3))
		box(i, -11-h, 1, h, paint)
		if i % 10 == 0:
			box(i, -12-h, 1, 2*h, INK)
	box(-13, -19, 10, 1, Color.WHITE)
	box(-19, 0, 4, 9, INK)
	box(-20, 0, 6, 2, GOLD)
	box(-9, 2, 14, 7, INK)
	box(12, 5, 13, 3, INK)
	for j in range(5):
		box(-23+j*2, 8+j*2, 46-j*4, 2, INK)
	box(-22, 8, 44, 1, GOLD)
	for j in range(-2, 3):
		box(j*6, 11, 2, 2, GOLD)
	draw_set_transform(Vector2.ZERO)

func _draw():
	box(0, 0, 960, 540, INK)
	for i in range(12):
		box(0, 105+i*20, 960, 20, Color("547d9c").lerp(Color("ffc38e"), i/11.0))
	draw_circle(Vector2(480, 209), 48, Color("ffe6ac"))
	for i in range(18):
		var x := int(i*137 + clock*9) % 1130 - 150
		var y := 260 + i*29 % 75
		box(x, y, 147, 10, Color("ffe1c1"))
		box(x+30, y-10, 66, 10, Color("ffe1c1"))
	ship(206, 1, Color("63dfce"))
	ship(754, -1, Color("f47762"))
	caption("ALBATROS    %d / 60" % duel.hull, 206, 49, 19)
	caption("KORSAN    %d / 100" % duel.enemy, 754, 49, 19)
	for x in [76, 624]:
		box(x, 66, 260, 10, Color("364459"))
	box(76, 66, 260.0*duel.hull/60, 10, Color("63dfce"))
	box(624, 66, 2.6*duel.enemy, 10, Color("f47762"))
	caption("STEAM", 480, 45, 19, GOLD)
	caption("PIRATES", 480, 75, 26, GOLD)
	var title := "Buhar Korsanları"
	if duel.finished():
		title = "Zafer! Korsan düştü." if duel.enemy == 0 else "Yenilgi! Gemin düştü."
	elif started:
		title = "Tur %d   /   Gelen atış %d hasar" % [duel.turn, duel.incoming()]
	caption(title, 480, 388, 26, GOLD)
	caption(report, 480, 424, 18)
