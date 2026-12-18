extends SceneTree
const Battle = preload("res://scripts/combat/skirmish.gd")
const Voyage = preload("res://scripts/core/voyage_state.gd")
const Navigation = preload("res://scripts/world/navigation.gd")

func _init() -> void:
	var bow := Vector2(280,0)
	const guns = Battle.Guns
	assert(guns.impact(14, guns.Zone.BOW) == 10)
	assert(guns.impact(14, guns.Zone.SIDE) == 14)
	assert(guns.impact(14, guns.Zone.STERN) == 22)
	assert(guns.impact(14, guns.Zone.BOW, true) == 14)
	var course := Battle.new(Vector2.ZERO, bow, false)
	assert(not course.turn_to(0.0) and course.steam == 5)
	assert(course.turn_to(PI) and course.incoming(course.position) == 20)
	var next := Vector2(0,90)
	var expected := course.incoming(next)
	assert(course.move(next) and course.incoming(next) == expected)
	var hit := course.damage(1)
	assert(course.shoot(1) and course.enemy == 60-hit and course.hull == 60-expected)
	assert(course.opponent.distance_to(next) >= 315)
	var battle := Battle.new(Vector2.ZERO, Vector2(280,0), false)
	assert(battle.damage(1) == 10)
	assert(battle.rotate_for_shot() and battle.steam == 4)
	assert(not battle.rotate_for_shot() and battle.steam == 4)
	assert(battle.damage(1) == 18)
	assert(battle.shoot(1) and battle.enemy == 42 and battle.steam == 5)
	assert(battle.guard() and battle.turn == 3 and battle.incoming(battle.position) >= 22)
	assert(battle.move(Vector2(0,85)) and battle.incoming(battle.position) == 0)
	battle.enemy = 1
	var hp := battle.hull
	assert(battle.shoot(0) and battle.hull == hp)
	assert(not battle.shoot(1) and not battle.guard())
	var voyage := Voyage.new()
	var port = Navigation.DATA[1]
	for i in 4:
		assert(voyage.buy(port))
	assert(not voyage.buy(port) and voyage.gold == 12)
	assert(not voyage.upgrade(Navigation.DATA[2]) and voyage.gold == 12)
	print("Rules passed: AP, heading, dodge, lethal shot, cargo and costs")
	quit()
