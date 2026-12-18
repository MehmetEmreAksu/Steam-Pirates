extends SceneTree

const Layout = preload("res://scripts/ortho/atlas_layout.gd")
const Ship = preload("res://scripts/ortho/airship.gd")

func _init() -> void:
	var page := Ship.COURIER.get_image()
	var side := Layout.FRAME
	var grid := Image.create_empty(4*side,2*side,false,Image.FORMAT_RGBA8)
	grid.fill(Color("92b9bb"))
	for i in 8:
		var source := Rect2i(Layout.origin(i*45),Vector2i.ONE*side)
		grid.blend_rect(page,source,Vector2i(i%4,i/4)*side)
	grid.resize(grid.get_width()*5,grid.get_height()*5,Image.INTERPOLATE_NEAREST)
	var error := grid.save_png("res://.godot/headings.png")
	assert(error == OK)
	quit()
