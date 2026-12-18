extends RefCounted

const PortData = preload("res://scripts/world/port_data.gd")
const CAPACITY := 4
const UPGRADE_COST := 60
const REWARD := 35
var gold := 40
var grain := 0
var upgraded := false
var victories := 0

func buy(port: PortData) -> bool:
	if grain >= CAPACITY or gold < port.grain_price:
		return false
	gold -= port.grain_price
	grain += 1
	return true

func sell(port: PortData) -> bool:
	if grain <= 0:
		return false
	grain -= 1
	gold += port.grain_price
	return true

func upgrade(port: PortData) -> bool:
	if not port.shipyard or upgraded or gold < UPGRADE_COST:
		return false
	upgraded = true
	gold -= UPGRADE_COST
	return true

func reward() -> void:
	victories += 1
	gold += REWARD
