extends Node3D

@export_range(0.5, 2.0, 0.05) var base_energy := 1.35
@export_range(3.0, 10.0, 0.1) var flicker_period := 5.8

@onready var emergency_light: OmniLight3D = $OmniLight3D

var _elapsed := 0.0


func _ready() -> void:
	_elapsed = float(get_instance_id() % 1000) / 1000.0 * flicker_period


func _process(delta: float) -> void:
	_elapsed += delta
	var cycle_position := fposmod(_elapsed, flicker_period)
	var multiplier := 0.94 + sin(_elapsed * 2.7) * 0.06
	if cycle_position > flicker_period - 0.18:
		multiplier = 0.18
	elif cycle_position > flicker_period - 0.3:
		multiplier = 0.55
	emergency_light.light_energy = base_energy * multiplier
