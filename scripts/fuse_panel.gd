extends "res://scripts/interactable.gd"

signal fuse_installed

const ITEM_ID := "industrial_fuse"

@onready var indicator: MeshInstance3D = $Indicator

var installed := false


func _ready() -> void:
	super._ready()
	prompt_text = "[F] Instalar fusible"


func get_interaction_prompt(interactor: Node3D) -> String:
	if installed:
		return "PANEL ENERGIZADO"

	var inventory: Node = interactor.get_node_or_null("Inventory")
	if inventory != null and inventory.has_item(ITEM_ID):
		return "[F] Instalar fusible"
	return "PANEL SIN ENERGIA"


func interact(interactor: Node3D) -> String:
	if installed:
		return "EL PANEL YA ESTA ENERGIZADO"

	var inventory: Node = interactor.get_node_or_null("Inventory")
	if inventory == null or not inventory.remove_item(ITEM_ID):
		return "NECESITAS UN FUSIBLE"

	installed = true
	indicator.material_override = load("res://materials/lamp_diffuser.tres")
	fuse_installed.emit()
	interacted.emit(interactor)
	return "FUSIBLE INSTALADO"
