extends Sprite3D

const PortData = preload("res://scripts/world/port_data.gd")
const Layout = preload("res://scripts/ortho/atlas_layout.gd")


func configure(port: PortData) -> void:
	texture = port.artwork
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	pixel_size = 1.0 / Layout.PIXELS_PER_UNIT
	render_priority = -1
