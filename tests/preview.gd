extends SceneTree
func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var scene = load("res://scenes/ortho.tscn").instantiate()
	root.add_child(scene)
	for region in ["dawn","ash","combat","wind","diagonal","bow","volley"]:
		if region == "volley":
			scene.game.sail(scene.game.PIRATE)
			for i in 450:
				scene.game.advance(1.0/60)
			scene.get_node("Ship").rotation.y = 0
			await RenderingServer.frame_post_draw
			scene.animation.command("0")
			await create_timer(.14).timeout
		if region == "diagonal":
			scene.game.voyage.upgraded = true
			scene.get_node("Ship").rotation.y = -.68
		if region == "bow":
			scene.get_node("Ship").rotation.y = -PI/2
		if region == "wind":
			scene.game.battle = null
			scene.game.phase = 0
			scene.navigation.flight.position = Vector2(1405,690)
			scene.navigation.flight.steer(scene.navigation.flight.position)
		if region == "combat":
			scene.game.sail(scene.game.PIRATE)
			for i in 450:
				scene.game.advance(1.0/60)
		if region == "ash":
			scene.navigation.flight.position = Vector2(1800,410)
			scene.navigation.flight.steer(scene.navigation.flight.position)
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var err := root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://.godot/"+region+".png"))
		assert(err==OK)
	quit()
