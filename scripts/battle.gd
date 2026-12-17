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
		button.add_theme_font_size_override("font_size", 16)
		for color_name in ["font_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(color_name, INK)
		button.add_theme_color_override("font_hover_color", INK)
		for state in ["normal", "hover", "pressed"]:
			var style := StyleBoxFlat.new()
			style.bg_color = GOLD if button == primary else Color("a9bcb4")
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
		start_duel()

func start_duel():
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

func _draw():
	box(0, 0, 960, 105, INK)
	box(0, 345, 960, 195, INK)
	$Player.position.y = 224 + round(sin(clock * 1.6) * 5)
	$Enemy.position.y = 224 + round(cos(clock * 1.6) * 5)
	caption("ALBATROS    %d / 60" % duel.hull, 206, 49, 19)
	caption("KORSAN    %d / 100" % duel.enemy, 754, 49, 19)
	for x in [76, 624]:
		box(x, 66, 260, 10, Color("364459"))
	box(76, 66, 260.0*duel.hull/60, 10, Color("b6c7be"))
	box(624, 66, 2.6*duel.enemy, 10, Color("ce6145"))
	caption("STEAM", 480, 45, 19, GOLD)
	caption("PIRATES", 480, 75, 26, GOLD)
	var title := "Buhar Korsanları"
	if duel.finished():
		title = "Zafer! Korsan düştü." if duel.enemy == 0 else "Yenilgi! Gemin düştü."
	elif started:
		title = "Tur %d   /   Gelen atış %d hasar" % [duel.turn, duel.incoming()]
	caption(title, 480, 388, 26, GOLD)
	caption(report, 480, 424, 18)
