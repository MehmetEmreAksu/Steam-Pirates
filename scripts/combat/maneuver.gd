extends RefCounted

const RADIUS := 300.0
const SHORT := 150.0
const MIN_RANGE := 165.0
const MAX_RANGE := 530.0
const HALF_ARENA := Vector2(450, 252)
const PIRATE_STEP := 155.0

static func cost(distance: float) -> int:
	return 1 if distance <= SHORT else 2

static func clear_path(start: Vector2, point: Vector2, other: Vector2, center: Vector2) -> bool:
	var offset := (point - center).abs()
	if offset.x > HALF_ARENA.x or offset.y > HALF_ARENA.y:
		return false
	if point.distance_to(other) > MAX_RANGE:
		return false
	var nearest := Geometry2D.get_closest_point_to_segment(other, start, point)
	return nearest.distance_to(other) >= MIN_RANGE

# Plan after return fire using the next gun's preferred distance.
# A locked shot prefers crossing the player's wake to approach the stern.
static func plan(enemy: Vector2, player: Vector2, facing: float, center: Vector2, next_turn: int) -> Vector2:
	var aim := enemy
	var direction := player.direction_to(enemy)
	match next_turn % 3:
		1:
			if enemy.distance_to(player) < 215:
				return enemy
			aim = player + direction * 190
		2:
			if enemy.distance_to(player) >= 315:
				return enemy
			aim = player + direction * 370
		_: aim = player - Vector2.from_angle(facing) * 250
	var best := enemy
	var score := enemy.distance_squared_to(aim)
	for degrees in [0, 25, -25, 50, -50, 80, -80]:
		var bearing := enemy.direction_to(aim).rotated(deg_to_rad(degrees))
		for step in [PIRATE_STEP, 95.0, 45.0]:
			var point := enemy + bearing * minf(step, enemy.distance_to(aim))
			if point.distance_squared_to(aim) >= score:
				continue
			if clear_path(enemy,point,player,center):
				best = point
				score = point.distance_squared_to(aim)
	return best
