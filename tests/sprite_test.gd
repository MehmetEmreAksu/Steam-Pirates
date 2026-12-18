extends SceneTree
const Layout = preload("res://scripts/ortho/atlas_layout.gd")
const Ship = preload("res://scripts/ortho/airship.gd")

func _initialize() -> void:
	call_deferred("run")

# The lit side windows are below the envelope. Check the final atlas rather
# than just checking yaw arithmetic: a screen-aligned cabin would fail here.
func window_pixels(cell: Image) -> int:
	var count := 0
	for y in range(29,33):
		for x in range(14,34):
			var color := cell.get_pixel(x,y)
			if color.a > 0 and color.b > .7 and color.g > .75:
				count += 1
	return count

func run() -> void:
	var ship := Ship.new()
	root.add_child(ship)
	assert(ship.find_children("*","MeshInstance3D",true,false).is_empty())
	for texture in [Ship.COURIER,Ship.UPGRADED,Ship.RAIDER]:
		var page: Image = texture.get_image()
		assert(page.get_size() == Vector2i(Layout.COLUMNS,Layout.ROWS)*Layout.FRAME)
		var seen := {}
		for i in Layout.COUNT:
			ship.rotation.y = -deg_to_rad(i)
			ship.idle(0.0)
			assert(ship.sprite.frame == i)
			var cell := page.get_region(Rect2i(Layout.origin(i), Vector2i.ONE*Layout.FRAME))
			var bounds := cell.get_used_rect()
			assert(bounds.has_area() and bounds.position.x > 0 and bounds.position.y > 0)
			assert(bounds.end.x < Layout.FRAME and bounds.end.y < Layout.FRAME)
			if i in [0,180]:
				assert(window_pixels(cell) >= 5)
			if i in [90,270]:
				assert(window_pixels(cell) == 0)
			seen[hash(cell.get_data())] = true
		assert(seen.size() == Layout.COUNT)
	assert(Layout.index(TAU) == 0 and Layout.index(deg_to_rad(1)) == 359)
	print("Atlas: 1080 valid frames, window visibility, no clipping, no runtime ship meshes")
	quit()
