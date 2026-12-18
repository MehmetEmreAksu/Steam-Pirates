extends RefCounted

const VIEW_OFFSET := Vector3(0,22,34)
const FRAME := 48
const COLUMNS := 20
const ROWS := 18
const COUNT := COLUMNS * ROWS
const PIXELS_PER_UNIT := 10.5
const LIFT := 7
const VARIANTS := ["courier", "boiler", "raider"]

static func yaw(frame: int) -> float:
	return -TAU * frame / COUNT

static func index(yaw: float) -> int:
	return posmod(roundi(-yaw * COUNT / TAU), COUNT)

static func origin(frame: int) -> Vector2i:
	return Vector2i(frame % COLUMNS, frame / COLUMNS) * FRAME
