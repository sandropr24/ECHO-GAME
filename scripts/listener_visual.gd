extends Node3D

const BODY_MATERIAL := preload("res://materials/listener_skin.tres")

@onready var spine: MeshInstance3D = $Spine
@onready var head_pivot: Node3D = $HeadPivot
@onready var left_arm: Node3D = $LeftArmPivot
@onready var right_arm: Node3D = $RightArmPivot
@onready var left_leg: Node3D = $LeftLegPivot
@onready var right_leg: Node3D = $RightLegPivot

var motion_state: StringName = &"idle"
var movement_speed := 0.0
var elapsed := 0.0


func _ready() -> void:
	_build_anatomy()


func set_motion_state(next_state: StringName, speed: float) -> void:
	motion_state = next_state
	movement_speed = clampf(speed / 3.2, 0.0, 1.0)


func _process(delta: float) -> void:
	elapsed += delta
	var gait := sin(elapsed * _gait_rate())
	var next_left_arm := Vector3.ZERO
	var next_right_arm := Vector3.ZERO
	var next_left_leg := Vector3.ZERO
	var next_right_leg := Vector3.ZERO
	var next_head := Vector3.ZERO
	var next_spine := Vector3.ZERO
	var breathing := sin(elapsed * 2.15) * 0.035 + sin(elapsed * 3.7) * 0.012

	match motion_state:
		&"patrol":
			next_left_arm.x = -0.34 - gait * 0.25 * movement_speed
			next_right_arm.x = -0.18 + sin(elapsed * 1.7 + 0.8) * 0.13 * movement_speed
			next_left_leg.x = gait * 0.34 * movement_speed
			next_right_leg.x = -gait * 0.27 * movement_speed
			next_head.z = sin(elapsed * 1.8) * 0.045
		&"investigate":
			next_spine.z = sin(elapsed * 2.4) * 0.07
			next_left_arm.x = -0.31 + sin(elapsed * 1.4) * 0.06
			next_right_arm.x = -0.12 + sin(elapsed * 1.1 + 1.0) * 0.12
			next_head.y = sin(elapsed * 1.3) * 0.2
			next_head.z = -0.12
		&"chase":
			next_left_arm.x = -0.2 - sin(elapsed * 8.0) * 0.55 * movement_speed
			next_right_arm.x = -0.16 + sin(elapsed * 7.1 + 0.8) * 0.52 * movement_speed
			next_left_arm.z = -0.16
			next_right_arm.z = 0.22
			next_left_leg.x = sin(elapsed * 8.0) * 0.44 * movement_speed
			next_right_leg.x = -sin(elapsed * 7.3 + 0.5) * 0.39 * movement_speed
			next_head.x = -0.08 + sin(elapsed * 10.0) * 0.07
			next_head.z = sin(elapsed * 7.0) * 0.08
			next_spine.x = -0.09 + sin(elapsed * 9.0) * 0.035
		_:
			next_left_arm.x = -0.2 + sin(elapsed * 1.4) * 0.035
			next_right_arm.x = -0.14 + sin(elapsed * 2.1 + 1.2) * 0.055
			next_left_arm.z = -0.045
			next_right_arm.z = 0.08
			next_head.y = sin(elapsed * 0.7) * 0.1
			next_head.z = sin(elapsed * 1.1) * 0.035

	spine.position.y = lerpf(spine.position.y, 0.42 + breathing, delta * 4.0)
	spine.rotation = spine.rotation.lerp(next_spine, delta * 5.0)
	head_pivot.rotation = head_pivot.rotation.lerp(next_head, delta * 5.5)
	left_arm.rotation = left_arm.rotation.lerp(next_left_arm, delta * 7.0)
	right_arm.rotation = right_arm.rotation.lerp(next_right_arm, delta * 7.0)
	left_leg.rotation = left_leg.rotation.lerp(next_left_leg, delta * 9.0)
	right_leg.rotation = right_leg.rotation.lerp(next_right_leg, delta * 9.0)


func _gait_rate() -> float:
	if motion_state == &"chase":
		return 8.1
	if motion_state == &"patrol":
		return 4.8
	return 1.8


func _build_anatomy() -> void:
	head_pivot.position = Vector3(0.0, 1.82, 0.0)
	spine.mesh = _make_lobed_mesh(
		[
			Vector4(0.0, 0.15, 0.12, -0.02),
			Vector4(0.16, 0.22, 0.15, 0.02),
			Vector4(0.48, 0.29, 0.17, 0.0),
			Vector4(0.82, 0.34, 0.16, -0.04),
			Vector4(1.13, 0.27, 0.15, 0.03),
			Vector4(1.39, 0.18, 0.12, 0.0),
			Vector4(1.53, 0.11, 0.1, -0.035)
		],
		11,
		0.2
	)
	_add_mesh(
		head_pivot,
		Vector3(0.02, 0.0, 0.0),
		[
			Vector4(-0.15, 0.105, 0.12, 0.0),
			Vector4(0.0, 0.16, 0.15, 0.015),
			Vector4(0.17, 0.21, 0.17, -0.025),
			Vector4(0.37, 0.18, 0.15, -0.07),
			Vector4(0.53, 0.105, 0.1, -0.11),
			Vector4(0.6, 0.035, 0.05, -0.12)
		],
		9,
		1.7
	)
	_add_mesh(
		$Neck,
		Vector3(0.0, 1.62, 0.0),
		[
			Vector4(0.0, 0.12, 0.11, 0.0),
			Vector4(0.12, 0.13, 0.1, -0.02),
			Vector4(0.27, 0.1, 0.09, 0.035)
		],
		8,
		3.1
	)
	_add_limb(left_arm, Vector3(-0.27, 1.5, 0.0), -1.0, -0.09, 0.4)
	_add_limb(right_arm, Vector3(0.27, 1.53, 0.015), 1.0, -0.13, 1.4)
	_add_leg(left_leg, Vector3(-0.13, 0.9, 0.0), -0.07, 0.15)
	_add_leg(right_leg, Vector3(0.12, 0.92, 0.035), 0.1, 1.8)
	_add_spurs()


func _add_limb(parent: Node3D, position: Vector3, side: float, bend: float, phase: float) -> void:
	_add_mesh(
		parent,
		position,
		[
			Vector4(-0.06, 0.13, 0.13, 0.0),
			Vector4(-0.28, 0.11, 0.1, side * 0.015),
			Vector4(-0.53, 0.085, 0.09, bend),
			Vector4(-0.76, 0.075, 0.07, bend + side * 0.06),
			Vector4(-0.94, 0.09, 0.07, bend + side * 0.09),
			Vector4(-1.18, 0.065, 0.06, bend + side * 0.12),
			Vector4(-1.42, 0.045, 0.045, bend + side * 0.16),
			Vector4(-1.48, 0.018, 0.025, bend + side * 0.18)
		],
		7,
		phase
	)


func _add_leg(parent: Node3D, position: Vector3, bend: float, phase: float) -> void:
	_add_mesh(
		parent,
		position,
		[
			Vector4(-0.04, 0.15, 0.13, 0.0),
			Vector4(-0.22, 0.135, 0.12, bend),
			Vector4(-0.43, 0.095, 0.09, bend * 1.4),
			Vector4(-0.63, 0.07, 0.07, bend * 1.8),
			Vector4(-0.8, 0.08, 0.11, bend * 2.0),
			Vector4(-0.86, 0.12, 0.16, bend * 2.0)
		],
		8,
		phase
	)


func _add_spurs() -> void:
	_add_mesh(
		$ShoulderSpur,
		Vector3(-0.23, 1.47, 0.03),
		[
			Vector4(0.0, 0.12, 0.1, 0.0),
			Vector4(0.1, 0.1, 0.08, -0.06),
			Vector4(0.27, 0.055, 0.05, -0.15),
			Vector4(0.39, 0.012, 0.02, -0.22)
		],
		6,
		4.1
	)
	_add_mesh(
		$BackSpur,
		Vector3(0.04, 1.04, 0.1),
		[
			Vector4(-0.16, 0.08, 0.07, 0.0),
			Vector4(0.0, 0.11, 0.09, 0.04),
			Vector4(0.16, 0.07, 0.06, 0.13),
			Vector4(0.34, 0.012, 0.025, 0.22)
		],
		6,
		5.3
	)


func _add_mesh(
	parent: Node3D,
	position: Vector3,
	profile: Array[Vector4],
	side_count: int,
	phase: float
) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.position = position
	mesh_instance.mesh = _make_lobed_mesh(profile, side_count, phase)
	mesh_instance.material_override = BODY_MATERIAL
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh_instance)


func _make_lobed_mesh(profile: Array[Vector4], side_count: int, phase: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring_index in range(profile.size() - 1):
		var lower: Vector4 = profile[ring_index]
		var upper: Vector4 = profile[ring_index + 1]
		for side_index in range(side_count):
			var angle_a := TAU * float(side_index) / side_count
			var angle_b := TAU * float(side_index + 1) / side_count
			var p0 := _ring_point(lower, angle_a, phase)
			var p1 := _ring_point(lower, angle_b, phase)
			var p2 := _ring_point(upper, angle_b, phase)
			var p3 := _ring_point(upper, angle_a, phase)
			var uv0 := Vector2(float(side_index) / side_count, float(ring_index) / profile.size())
			var uv1 := Vector2(float(side_index + 1) / side_count, float(ring_index) / profile.size())
			var uv2 := Vector2(float(side_index + 1) / side_count, float(ring_index + 1) / profile.size())
			var uv3 := Vector2(float(side_index) / side_count, float(ring_index + 1) / profile.size())
			_add_triangle(surface, p0, p2, p1, uv0, uv2, uv1)
			_add_triangle(surface, p0, p3, p2, uv0, uv3, uv2)
	var bottom: Vector4 = profile[0]
	var top: Vector4 = profile[profile.size() - 1]
	var bottom_center := Vector3(bottom.w, bottom.x, 0.0)
	var top_center := Vector3(top.w, top.x, 0.0)
	for side_index in range(side_count):
		var angle_a := TAU * float(side_index) / side_count
		var angle_b := TAU * float(side_index + 1) / side_count
		var bottom_a := _ring_point(bottom, angle_a, phase)
		var bottom_b := _ring_point(bottom, angle_b, phase)
		var top_a := _ring_point(top, angle_a, phase)
		var top_b := _ring_point(top, angle_b, phase)
		var uv_center := Vector2(0.5, 0.5)
		var uv_a := Vector2(0.5 + cos(angle_a) * 0.5, 0.5 + sin(angle_a) * 0.5)
		var uv_b := Vector2(0.5 + cos(angle_b) * 0.5, 0.5 + sin(angle_b) * 0.5)
		_add_triangle(surface, bottom_center, bottom_a, bottom_b, uv_center, uv_a, uv_b)
		_add_triangle(surface, top_center, top_b, top_a, uv_center, uv_b, uv_a)
	var mesh := surface.commit()
	mesh.surface_set_material(0, BODY_MATERIAL)
	return mesh


func _ring_point(ring: Vector4, angle: float, phase: float) -> Vector3:
	var irregularity := 1.0 + 0.13 * sin(angle * 3.0 + phase) + 0.07 * sin(angle * 5.0 + phase * 1.7)
	var depth_irregularity := 1.0 + 0.1 * sin(angle * 4.0 + phase * 0.8)
	return Vector3(
		ring.w + cos(angle) * ring.y * irregularity,
		ring.x,
		sin(angle) * ring.z * depth_irregularity
	)


func _add_triangle(
	surface: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	uv_a: Vector2,
	uv_b: Vector2,
	uv_c: Vector2
) -> void:
	var normal := (b - a).cross(c - a).normalized()
	surface.set_normal(normal)
	surface.set_uv(uv_a)
	surface.add_vertex(a)
	surface.set_normal(normal)
	surface.set_uv(uv_b)
	surface.add_vertex(b)
	surface.set_normal(normal)
	surface.set_uv(uv_c)
	surface.add_vertex(c)
