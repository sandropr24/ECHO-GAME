extends Node

signal noise_emitted(origin: Vector3, radius: float, source: Node3D, kind: StringName)


func emit_noise(source: Node3D, radius: float, kind: StringName) -> void:
	if not is_instance_valid(source):
		push_error("Noise event source is no longer valid.")
		return
	if radius <= 0.0:
		push_error("Noise event radius must be positive.")
		return

	noise_emitted.emit(source.global_position, radius, source, kind)
