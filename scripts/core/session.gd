extends RefCounted

const Navigation = preload("res://scripts/world/navigation.gd")
const Voyage = preload("res://scripts/core/voyage_state.gd")
const Battle = preload("res://scripts/combat/skirmish.gd")
const PIRATE := Vector2(960, 270)
const STAGING := Vector2(680, 270)

enum Phase { SAIL, BATTLE, RESULT }
var phase := Phase.SAIL
var navigation := Navigation.new()
var voyage := Voyage.new()
var battle: Battle
var approaching := false
var message := ""

func sail(point: Vector2) -> void:
	if phase != Phase.SAIL:
		return
	message = ""
	approaching = point.distance_to(PIRATE) < 85
	navigation.travel_to(STAGING if approaching else point)

func stop() -> void:
	if phase == Phase.SAIL:
		approaching = false
		navigation.stop()

func advance(delta: float) -> void:
	if phase != Phase.SAIL:
		return
	navigation.advance(delta)
	if approaching and navigation.flight.position == STAGING:
		approaching = false
		battle = Battle.new(STAGING, PIRATE, voyage.upgraded)
		phase = Phase.BATTLE

func settle() -> void:
	if phase != Phase.BATTLE or not battle.finished():
		return
	phase = Phase.RESULT
	if battle.enemy == 0:
		voyage.reward()
		message = "Zafer   ·   +%d altın" % Voyage.REWARD
	else:
		message = "Gemi hasar aldı   ·   Günışığı'nda onarılacak"

func resume() -> void:
	if phase != Phase.RESULT:
		return
	navigation.flight.position = battle.position if battle.enemy == 0 else Navigation.PORTS[0] + Vector2(215,40)
	navigation.stop()
	navigation.advance(0.0)
	battle = null
	message = ""
	phase = Phase.SAIL

func trade(action: String) -> void:
	if phase != Phase.SAIL or not navigation.arrived():
		return
	var port = Navigation.DATA[navigation.nearest]
	match action:
		"buy": message = "Tahıl alındı" if voyage.buy(port) else "Ambar dolu veya altın yetersiz"
		"sell": message = "Tahıl satıldı" if voyage.sell(port) else "Ambar boş"
		"upgrade": message = "Kazan yükseltildi   ·   İlk tur +3 buhar" if voyage.upgrade(port) else "60 altın gerekiyor"
