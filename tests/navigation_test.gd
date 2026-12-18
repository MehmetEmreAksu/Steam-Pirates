extends SceneTree
const Navigation = preload("res://scripts/world/navigation.gd")

func _init() -> void:
	var nav := Navigation.new()
	for i in [0, 1, 2, 1]:
		nav.travel_to(Navigation.PORTS[i])
		assert(nav.flight.target != Navigation.PORTS[i])
		for frame in 600:
			nav.advance(1.0 / 60)
		assert(nav.nearest == i and nav.arrived())
	nav.travel_to(Vector2.ZERO)
	nav.advance(.016)
	nav.stop()
	var stopped := nav.flight.position
	nav.advance(.016)
	assert(nav.flight.position == stopped and nav.flight.velocity == Vector2.ZERO)
	print("Navigation checks passed")
	quit()
