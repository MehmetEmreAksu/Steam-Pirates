extends SceneTree

const Port = preload("res://tools/pixel/ports.gd")

func _init() -> void:
	var ports := Image.create_empty(Port.SIDE*3,Port.SIDE,false,Image.FORMAT_RGBA8)
	for i in 3:
		var island := Port.new(Port.SIDE).draw_port(i)
		ports.blit_rect(island,Rect2i(Vector2i.ZERO,island.get_size()),Vector2i(i*Port.SIDE,0))
	if ports.save_png("res://assets/sprites/pixel_ports.png") != OK:
		quit(1)
		return
	print("Pixel art complete: 3 ports")
	quit()
