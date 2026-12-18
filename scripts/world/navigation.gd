extends RefCounted

const Flight = preload("res://scripts/world/flight.gd")
const DATA := [
	preload("res://data/ports/dawn.tres"),
	preload("res://data/ports/wind.tres"),
	preload("res://data/ports/ash.tres")
]
static var PORTS := DATA.map(func(port): return port.location)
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
