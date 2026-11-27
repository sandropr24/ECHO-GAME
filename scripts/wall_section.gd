@tool
extends StaticBody3D

@export var section_size := Vector3(0.18, 4.2, 1.0):
	set(value):
		section_size = value
		if is_inside_tree():
			_sync_geometry()

func _ready() -> void:
	_sync_geometry()


func _sync_geometry() -> void:
	var mesh_instance := get_node_or_null("MeshInstance3D") as MeshInstance3D
	var collision_shape := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if mesh_instance == null or collision_shape == null:
		return

	var mesh := BoxMesh.new()
	mesh.size = section_size
	mesh_instance.mesh = mesh

	var shape := BoxShape3D.new()
	shape.size = section_size
	collision_shape.shape = shape
