extends Node3D

signal prompt_changed(text: String)
signal feedback_requested(text: String)

@onready var ray: RayCast3D = $RayCast3D
@onready var player: CharacterBody3D = get_node("../../..")
@onready var inventory: Node = player.get_node("Inventory")

var current_target: Area3D


func _ready() -> void:
	inventory.inventory_changed.connect(_refresh_current_prompt)


func _process(_delta: float) -> void:
	ray.force_raycast_update()
	var target: Area3D
	if ray.is_colliding():
		var collider := ray.get_collider()
		if collider is Area3D and collider.has_method("get_interaction_prompt"):
			target = collider

	if target == current_target:
		return

	current_target = target
	_refresh_current_prompt()


func _refresh_current_prompt(_item_id: String = "", _acquired: bool = false) -> void:
	if is_instance_valid(current_target):
		prompt_changed.emit(current_target.get_interaction_prompt(player))
	else:
		prompt_changed.emit("")


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or event.is_echo():
		return

	if not is_instance_valid(current_target) or not current_target.has_method("interact"):
		return

	var feedback: String = current_target.interact(player)
	if not feedback.is_empty():
		feedback_requested.emit(feedback)
	if is_instance_valid(current_target) and not current_target.is_queued_for_deletion():
		_refresh_current_prompt()
	else:
		current_target = null
		prompt_changed.emit("")
	get_viewport().set_input_as_handled()
