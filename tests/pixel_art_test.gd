extends SceneTree

const Grid = preload("res://tools/pixel/grid.gd")
const Ports = preload("res://scripts/world/navigation.gd")
const Ship = preload("res://scripts/ortho/airship.gd")

func check_grid(image: Image, side: int) -> void:
	assert(image.get_size() == Vector2i(side,side))
	var colors := {}
	for y in side:
		for x in side:
			var c := image.get_pixel(x,y)
			assert(c.a == 0.0 or c.a == 1.0)
			if c.a == 1.0:
				colors[c.to_rgba32()] = true
	for swatch in Grid.PALETTE:
		colors.erase(swatch.to_rgba32())
	assert(colors.is_empty())

func _init() -> void:
	for port in Ports.DATA:
		check_grid(port.artwork.get_image(),64)
	for atlas in [Ship.COURIER,Ship.UPGRADED,Ship.RAIDER]:
		var page: Image = atlas.get_image()
		for i in [0,45,90,135,180,225,270,315]:
			check_grid(page.get_region(Rect2i(Ship.Layout.origin(i),Vector2i(48,48))),48)
	print("Native pixel grids: correct dimensions, shared palette and binary alpha")
	quit()
