extends RefCounted

# All costs use the same steam reserve. A shot or guard resolves the turn.
const WEAPONS := ["Saçma", "Standart", "Uzun namlu"]
const COST := [3, 2, 4]
const Guns = preload("res://scripts/combat/ballistics.gd")
const Maneuver = preload("res://scripts/combat/maneuver.gd")
const TURN_COST := 1
var enemy_heading := PI
var last_hit := 0
var last_taken := 0

var arena_center: Vector2
var hull := 60
var enemy := 60
var steam := 5
var capacity := 8
var turn := 1
var position: Vector2
var opponent: Vector2
var heading: float
var locked_point: Vector2
var moved := false
var report := "Kesikli sınır 1 buhar   ·   Dış alan 2 buhar   ·   Yanal kaçış −6"

func _init(start: Vector2, target: Vector2, upgraded: bool) -> void:
	arena_center = (start + target) / 2
	position = start
	opponent = target
	enemy_heading = target.direction_to(start).angle()
	locked_point = start
	heading = (target - start).angle()
	if upgraded:
		capacity = 10
		steam = 8

func finished() -> bool:
	return hull == 0 or enemy == 0

func broadside() -> bool:
	return Guns.zone(position, heading, opponent) == Guns.Zone.SIDE

func turn_to(angle: float) -> bool:
	if finished() or steam < TURN_COST or absf(angle_difference(heading, angle)) < .01:
		return false
	heading = angle
	steam -= TURN_COST
	return true

func rotate_for_shot() -> bool:
	return not broadside() and turn_to(position.direction_to(opponent).angle() + PI / 2)

func move_cost(point: Vector2) -> int:
	return Maneuver.cost(position.distance_to(point))

func can_move(point: Vector2) -> bool:
	if finished() or moved or steam < move_cost(point):
		return false
	var travel := position.distance_to(point)
	return travel > 1 and travel <= Maneuver.RADIUS and Maneuver.clear_path(position,point,opponent,arena_center)

func move(point: Vector2) -> bool:
	if not can_move(point):
		return false
	steam -= move_cost(point)
	heading = (point - position).angle()
	position = point
	moved = true
	return true

func projected_heading(point: Vector2) -> float:
	return heading if position.is_equal_approx(point) else position.direction_to(point).angle()

func incoming(point: Vector2) -> int:
	var face := Guns.zone(point, projected_heading(point), opponent)
	if turn % 3 == 0:
		return Guns.impact(26, face) if point.distance_to(locked_point) <= 64 else 0
	var weapon := 0 if turn % 3 == 1 else 2
	var power: int = Guns.PROFILES[weapon][Guns.band(point.distance_to(opponent))]
	# Crossing the firing line at speed spoils tracking, even after a final turn.
	var lateral := absf((point - locked_point).cross(locked_point.direction_to(opponent)))
	var evasion := 6 if lateral >= 150.0 else 0
	return maxi(0, Guns.impact(power, face, weapon == 2) - evasion)

func damage(index: int) -> int:
	return Guns.volley(index, position, heading, opponent, enemy_heading)

func pirate_target() -> Vector2:
	return Maneuver.plan(opponent,position,heading,arena_center,turn+1)

func _reposition_enemy() -> void:
	var next := pirate_target()
	if opponent.distance_to(next) > 1:
		enemy_heading = opponent.direction_to(next).angle()
		opponent = next

func shoot(index: int) -> bool:
	if finished() or index < 0 or index >= COST.size() or steam < COST[index]:
		return false
	steam -= COST[index]
	_resolve(damage(index), 0)
	return true

func guard() -> bool:
	if finished():
		return false
	_resolve(0, 12)
	return true

func _resolve(hit: int, block: int) -> void:
	last_hit = mini(enemy, hit)
	enemy -= last_hit
	var taken := maxi(0, incoming(position) - block) if enemy > 0 else 0
	last_taken = mini(hull, taken)
	hull -= last_taken
	report = "%d vurdun   ·   %d hasar aldın" % [last_hit, last_taken]
	if not finished():
		_reposition_enemy()
		turn += 1
		moved = false
		locked_point = position
		steam = mini(capacity, steam + 3)
