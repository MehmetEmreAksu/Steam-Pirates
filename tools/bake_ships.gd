extends SceneTree

# The fixed world camera sees three copies of the source rig, spaced one
# frame apart. Positive chart angles point towards +Z, hence negative yaw.
const Layout = preload("res://scripts/ortho/atlas_layout.gd")
const Rig = preload("res://tools/ship_rig.gd")
const Grid = preload("res://tools/pixel/grid.gd")
const WIDTH := Layout.FRAME / Layout.PIXELS_PER_UNIT
const SUPERSAMPLE := 4
const RIG_SCALE := 0.94
var lookup := {}

func _initialize() -> void:
	call_deferred("capture")

func swatch(c: Color) -> Color:
	var key := c.to_rgba32()
	if lookup.has(key):
		return lookup[key]
	var nearest := INF
	var result := Grid.INK
	for color in Grid.PALETTE:
		var diff := Vector3(c.r-color.r,c.g-color.g,c.b-color.b)
		if diff.length_squared() < nearest:
			result = color
			nearest = diff.length_squared()
	lookup[key] = result
	return result

func pixelize(image: Image) -> void:
	image.convert(Image.FORMAT_RGBA8)
	# Halving twice accounts for every sample in a 4x4 cell.
	while image.get_height() > Layout.FRAME:
		image.resize(image.get_width()/2,image.get_height()/2,Image.INTERPOLATE_BILINEAR)
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x,y)
			image.set_pixel(x,y,swatch(c) if c.a >= .5 else Color.TRANSPARENT)

func capture() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(Layout.VARIANTS.size(),1) * Layout.FRAME * SUPERSAMPLE
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = WIDTH
	viewport.add_child(camera)
	var up_scale := Layout.VIEW_OFFSET.normalized().z
	var focus := Vector3.UP * (Layout.LIFT / Layout.PIXELS_PER_UNIT) / up_scale
	camera.position = focus + Layout.VIEW_OFFSET
	camera.look_at(focus)
	var rigs: Array[Rig] = []
	var pages: Array[Image] = []
	for i in Layout.VARIANTS.size():
		var rig := Rig.new()
		rig.pirate = Layout.VARIANTS[i] == "raider"
		viewport.add_child(rig)
		rig.position.x = (i-1) * WIDTH
		rig.scale = Vector3.ONE * RIG_SCALE
		rig.booster.visible = Layout.VARIANTS[i] == "boiler"
		rigs.append(rig)
		pages.append(Image.create_empty(Layout.FRAME*Layout.COLUMNS,Layout.FRAME*Layout.ROWS,false,Image.FORMAT_RGBA8))
	for frame in Layout.COUNT:
		for rig in rigs:
			rig.rotation.y = Layout.yaw(frame)
		await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		pixelize(image)
		for i in Layout.VARIANTS.size():
			var region := Rect2i(i*Layout.FRAME,0,Layout.FRAME,Layout.FRAME)
			pages[i].blit_rect(image,region,Layout.origin(frame))
	for i in Layout.VARIANTS.size():
		var filename := "res://assets/sprites/pixel_%s.png" % Layout.VARIANTS[i]
		if pages[i].save_png(filename) != OK:
			push_error(filename)
			quit(1)
			return
	print("Rendered 3 x 360 headings from the complete ship rig")
	quit()
