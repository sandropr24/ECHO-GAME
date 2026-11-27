extends CharacterBody3D

enum State { PATROL, INVESTIGATE, CHASE, SEARCH }

const GRAVITY := 18.0
const SEARCH_OFFSETS: Array[Vector3] = [
	Vector3(1.1, 0.0, 0.0),
	Vector3(0.0, 0.0, 1.1),
	Vector3(-1.1, 0.0, 0.0),
	Vector3(0.0, 0.0, -1.1)
]

@export var patrol_route_path: NodePath = NodePath("../PatrolRoute")
@export_range(0.5, 3.0, 0.1) var patrol_speed := 1.15
@export_range(1.0, 4.0, 0.1) var investigate_speed := 1.9
@export_range(1.5, 5.0, 0.1) var chase_speed := 3.0
@export_range(0.1, 1.0, 0.05) var occluded_sound_multiplier := 0.35
@export_range(0.5, 5.0, 0.1) var chase_memory_seconds := 2.2
@export_range(1.0, 8.0, 0.1) var search_duration := 3.8

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var noise_events: Node = get_node("../NoiseEvents")
@onready var capture_area: Area3D = $CaptureArea
@onready var visual: Node3D = $Visual

var state: State = State.PATROL
var patrol_points: Array[Node3D] = []
var patrol_index := -1
var last_known_position := Vector3.ZERO
var time_since_heard := 0.0
var search_time_remaining := 0.0
var search_step_remaining := 0.0
var search_index := 0
var _navigation_ready := false
var _last_navigation_target := Vector3.ZERO
var _has_navigation_target := false


func _ready() -> void:
	var route := get_node_or_null(patrol_route_path)
	if route == null:
		push_error("THE LISTENER requires a patrol route.")
		return
	for point in route.get_children():
		if point is Node3D:
			patrol_points.append(point)
	if patrol_points.is_empty():
		push_error("THE LISTENER patrol route has no points.")

	noise_events.connect("noise_emitted", _on_noise_emitted)
	capture_area.body_entered.connect(_on_capture_area_body_entered)


func _physics_process(delta: float) -> void:
	if not _navigation_ready:
		var map := navigation_agent.get_navigation_map()
		if not map.is_valid() or NavigationServer3D.map_get_iteration_id(map) == 0:
			return
		_navigation_ready = true
		_enter_patrol()
		return

	_update_state(delta)
	_move_along_path(delta)
	_update_visuals(delta)


func _on_noise_emitted(origin: Vector3, radius: float, source: Node3D, kind: StringName) -> void:
	if source == self:
		return

	var hearing_radius := radius
	if _sound_is_occluded(origin, source):
		hearing_radius *= occluded_sound_multiplier
	if global_position.distance_to(origin) > hearing_radius:
		return

	last_known_position = origin
	time_since_heard = 0.0
	if source.is_in_group("player") and (kind == &"run" or kind == &"sonar"):
		state = State.CHASE
	else:
		state = State.INVESTIGATE
	_set_navigation_target(last_known_position)


func _sound_is_occluded(origin: Vector3, source: Node3D) -> bool:
	var excluded: Array[RID] = [get_rid()]
	if source is CollisionObject3D:
		excluded.append(source.get_rid())

	var query := PhysicsRayQueryParameters3D.create(
		global_position + Vector3(0.0, 1.15, 0.0),
		origin + Vector3(0.0, 0.8, 0.0),
		1,
		excluded
	)
	query.collide_with_areas = false
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _update_state(delta: float) -> void:
	match state:
		State.PATROL:
			if navigation_agent.is_navigation_finished():
				_advance_patrol()
		State.INVESTIGATE:
			time_since_heard += delta
			if navigation_agent.is_navigation_finished():
				_enter_search()
		State.CHASE:
			time_since_heard += delta
			if time_since_heard >= chase_memory_seconds:
				_enter_search()
		State.SEARCH:
			search_time_remaining -= delta
			search_step_remaining -= delta
			if search_time_remaining <= 0.0:
				_enter_patrol()
			elif search_step_remaining <= 0.0:
				search_index = (search_index + 1) % SEARCH_OFFSETS.size()
				_set_navigation_target(last_known_position + SEARCH_OFFSETS[search_index])
				search_step_remaining = 0.95


func _move_along_path(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	if navigation_agent.is_navigation_finished():
		velocity.x = move_toward(velocity.x, 0.0, 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 5.0 * delta)
		move_and_slide()
		return

	var direction := navigation_agent.get_next_path_position() - global_position
	direction.y = 0.0
	direction = direction.normalized()
	var speed := patrol_speed
	if state == State.INVESTIGATE or state == State.SEARCH:
		speed = investigate_speed
	elif state == State.CHASE:
		speed = chase_speed

	velocity.x = move_toward(velocity.x, direction.x * speed, 7.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, 7.0 * delta)
	move_and_slide()


func _update_visuals(delta: float) -> void:
	var horizontal_velocity := Vector2(velocity.x, velocity.z)
	if horizontal_velocity.length_squared() > 0.04:
		var target_yaw := atan2(-horizontal_velocity.x, -horizontal_velocity.y)
		visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw, minf(delta * 5.0, 1.0))

	var animation_name: StringName = &"idle"
	var is_moving := horizontal_velocity.length_squared() > 0.04
	if state == State.PATROL and is_moving:
		animation_name = &"patrol"
	elif state == State.INVESTIGATE or state == State.SEARCH:
		animation_name = &"investigate"
	elif state == State.CHASE and is_moving:
		animation_name = &"chase"
	if visual.has_method("set_motion_state"):
		visual.call("set_motion_state", animation_name, horizontal_velocity.length())


func _enter_patrol() -> void:
	state = State.PATROL
	_advance_patrol()


func _advance_patrol() -> void:
	if patrol_points.is_empty():
		velocity.x = 0.0
		velocity.z = 0.0
		return

	patrol_index = (patrol_index + 1) % patrol_points.size()
	_set_navigation_target(patrol_points[patrol_index].global_position)


func _enter_search() -> void:
	state = State.SEARCH
	search_time_remaining = search_duration
	search_step_remaining = 0.95
	search_index = 0
	_set_navigation_target(last_known_position + SEARCH_OFFSETS[search_index])


func _set_navigation_target(target: Vector3) -> void:
	if not _has_navigation_target or _last_navigation_target.distance_to(target) > 0.55:
		navigation_agent.target_position = target
		_last_navigation_target = target
		_has_navigation_target = true


func _on_capture_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		get_node("../GameFlow").call("trigger_defeat")
