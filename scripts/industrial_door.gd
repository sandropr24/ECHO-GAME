extends StaticBody3D

signal opened
signal opening

@export var open_height := 4.5
@export var open_duration := 1.35

@onready var leaf: MeshInstance3D = $DoorMesh
@onready var collision: CollisionShape3D = $DoorCollision
@onready var accent: MeshInstance3D = get_node_or_null("DoorPanel")

var is_open := false
var _opening := false


func open() -> void:
	if is_open or _opening:
		return

	_opening = true
	opening.emit()
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(leaf, "position:y", open_height, open_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if is_instance_valid(accent):
		tween.tween_property(accent, "position:y", accent.position.y + open_height, open_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.finished.connect(_finish_opening)


func unlock() -> void:
	open()


func _finish_opening() -> void:
	collision.disabled = true
	_opening = false
	is_open = true
	opened.emit()
