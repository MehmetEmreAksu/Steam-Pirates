extends SceneTree
func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var scene = load("res://scenes/ortho.tscn").instantiate()
	root.add_child(scene)
	for region in ["dawn","ash"]:
		if region == "ash":
			scene.navigation.flight.position = Vector2(1800,410)
			scene.navigation.flight.steer(scene.navigation.flight.position)
		await process_frame
		await RenderingServer.frame_post_draw
		var err := root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://.godot/"+region+".png"))
		assert(err==OK)
	quit()
