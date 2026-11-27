extends Area3D

signal interacted(interactor: Node3D)

@export var prompt_text := "F  INTERACTUAR"


func _ready() -> void:
	collision_layer = 2
	collision_mask = 0


func get_interaction_prompt(_interactor: Node3D) -> String:
	return prompt_text


func interact(interactor: Node3D) -> String:
	interacted.emit(interactor)
	return ""
