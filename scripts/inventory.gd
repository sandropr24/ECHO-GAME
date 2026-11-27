extends Node

signal inventory_changed(item_id: String, acquired: bool)

var items: Dictionary = {}


func add_item(item_id: String) -> bool:
	if has_item(item_id):
		return false

	items[item_id] = 1
	inventory_changed.emit(item_id, true)
	return true


func remove_item(item_id: String) -> bool:
	if not has_item(item_id):
		return false

	items.erase(item_id)
	inventory_changed.emit(item_id, false)
	return true


func has_item(item_id: String) -> bool:
	return items.has(item_id)
