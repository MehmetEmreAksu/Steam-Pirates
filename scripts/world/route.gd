extends Node2D

const Navigation = preload("res://scripts/world/navigation.gd")
var navigation := Navigation.new()

func _ready() -> void:
	$HUD.destination_selected.connect(navigation.travel_to)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			navigation.travel_to($Landscape.to_local(event.position))
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			navigation.stop()
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()

func _physics_process(delta: float) -> void:
	navigation.advance(delta)

func _process(delta: float) -> void:
	var ship := navigation.flight
	var scroll := (ship.position - get_viewport_rect().size / 2).round()
	$Landscape.position = -scroll
	$Landscape.present(scroll, ship.target, navigation.storm_strength(), delta)
	$Landscape/Ship.present(ship, delta)
	$HUD.present(navigation)
