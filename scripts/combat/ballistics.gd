extends RefCounted

enum Zone { BOW, SIDE, STERN }
const NAMES := ["Pruva", "Borda", "Kıç"]
const SHOOTING_BONUS := 8
const PROFILES := [[24, 12, 4], [12, 14, 10], [6, 16, 22]]

static func zone(target: Vector2, heading: float, source: Vector2) -> Zone:
	var alignment := Vector2.from_angle(heading).dot(target.direction_to(source))
	if alignment > .5:
		return Zone.BOW
	if alignment < -.5:
		return Zone.STERN
	return Zone.SIDE

static func impact(power: int, face: Zone, piercing := false) -> int:
	match face:
		Zone.BOW: return power if piercing else maxi(0, power - 4)
		Zone.STERN: return power + 8
		_: return power

static func band(distance: float) -> int:
	return 0 if distance < 215 else (1 if distance < 315 else 2)

static func volley(weapon: int, source: Vector2, heading: float, target: Vector2, facing: float) -> int:
	var power: int = PROFILES[weapon][band(source.distance_to(target))]
	if zone(source, heading, target) == Zone.SIDE:
		power += SHOOTING_BONUS
	return impact(power, zone(target, facing, source), weapon == 2)
