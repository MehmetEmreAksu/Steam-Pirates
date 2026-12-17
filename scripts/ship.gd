extends Sprite2D

var phase := 0.0

func _process(delta):
	phase += delta
	offset.y = round(sin(phase * 1.85) * 14)
