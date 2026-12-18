extends Node3D

const ShipDesign = preload("res://scripts/ortho/ship_design.gd")
@export var pirate := false
var rotor: MeshInstance3D
var booster: MeshInstance3D

func _ready() -> void:
	var design := ShipDesign.new()
	var hull := _mount("Hull", design.build(pirate))
	var cloth := _mount("Cloth",design.envelope(pirate))
	cloth.reparent(hull, false)
	cloth.scale = Vector3(1.92,.74,.74)
	cloth.position.y = 1.36
	rotor = _mount("Propeller", design.propeller())
	rotor.position = Vector3(-1.68, -.2, 0)
	booster = _mount("Boiler", design.boiler())
	booster.visible = false


func _mount(part_name: String, mesh: Mesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	add_child(part)
	return part
