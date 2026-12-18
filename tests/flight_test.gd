extends SceneTree
const Flight = preload("res://scripts/world/flight.gd")
func _init() -> void:
	for fps in [30,60,120]:
		var ship := Flight.new()
		for point in [Vector2(2100,300),Vector2(40,50),Vector2(-50,1300)]:
			ship.steer(point)
			for i in 12*fps:
				ship.advance(1.0/fps)
			assert(ship.position == point.clamp(Vector2.ZERO,Flight.LIMIT))
			assert(ship.velocity == Vector2.ZERO)
		ship.steer(Vector2(1000,0))
		ship.advance(.04)
		ship.steer(ship.position)
		ship.advance(.04)
		assert(ship.velocity == Vector2.ZERO)
	print("Flight checks passed")
	quit()
