extends "res://scripts/interactable.gd"

signal collected(item_id: String)

const ITEM_ID := "industrial_fuse"


func _ready() -> void:
	super._ready()
	prompt_text = "[F] Recoger fusible"


func interact(interactor: Node3D) -> String:
	var inventory: Node = interactor.get_node_or_null("Inventory")
	if inventory == null or not inventory.add_item(ITEM_ID):
		return "YA LLEVAS EL FUSIBLE"

	collected.emit(ITEM_ID)
	interacted.emit(interactor)
	queue_free()
	return "FUSIBLE ADQUIRIDO"
