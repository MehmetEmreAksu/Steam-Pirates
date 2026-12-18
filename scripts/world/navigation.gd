extends RefCounted

const Flight = preload("res://scripts/world/flight.gd")
const PORTS := [Vector2(260, 298), Vector2(1190, 650), Vector2(2130, 300)]
const NAMES := ["Günışığı Limanı", "Rüzgâr İskelesi", "Kül Tersanesi"]
const REGIONS := ["Şafak Adaları", "Rüzgâr Geçidi", "Kül Havzası"]
const PORT_RADIUS := 145.0
const ARRIVAL_RADIUS := 224.0

var flight := Flight.new()
var nearest := 0

func travel_to(point: Vector2) -> void:
	for port in PORTS:
		if point.distance_to(port) < PORT_RADIUS:
			var side := -1 if flight.position.x < port.x else 1
			flight.steer(port + Vector2(215 * side, 40))
			return
	flight.steer(point)

func stop() -> void:
	flight.steer(flight.position)

func advance(delta: float) -> void:
	flight.advance(delta)
	for i in PORTS.size():
		if flight.position.distance_squared_to(PORTS[i]) < flight.position.distance_squared_to(PORTS[nearest]):
			nearest = i

func arrived() -> bool:
	return flight.velocity.is_zero_approx() and flight.position.distance_to(PORTS[nearest]) < ARRIVAL_RADIUS

func storm_strength() -> float:
	return smoothstep(650.0, 2020.0, flight.position.x)
