extends CharacterBody3D

const WALK_SPEED := 3.2
const SPRINT_SPEED := 5.0
const ACCELERATION := 9.0
const AIR_ACCELERATION := 3.0
const STOP_SPEED := 11.0
const JUMP_VELOCITY := 4.2
const GRAVITY := 18.0
const MOUSE_SENSITIVITY := 0.0022
const BOB_FREQUENCY := 10.0
const BOB_AMPLITUDE := 0.025
const FALL_RECOVERY_HEIGHT := -8.0
const WALK_NOISE_RADIUS := 4.0
const RUN_NOISE_RADIUS := 10.0
const LANDING_NOISE_RADIUS := 7.0
const SONAR_NOISE_RADIUS := 18.0
const WALK_NOISE_INTERVAL := 0.72
const RUN_NOISE_INTERVAL := 0.42

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var echo: CanvasLayer = $EchoInterface
@onready var echo_pulse: Node3D = get_node_or_null("../EchoPulse")
@onready var noise_events: Node = get_node_or_null("../NoiseEvents")

var pitch := 0.0
var bob_time := 0.0
var base_camera_position := Vector3.ZERO
var spawn_position := Vector3.ZERO
var movement_noise_timer := 0.0
var jumped_since_ground := false


func _ready() -> void:
	base_camera_position = camera.position
	spawn_position = global_position
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		pitch = clamp(pitch - event.relative.y * MOUSE_SENSITIVITY, deg_to_rad(-85.0), deg_to_rad(85.0))
		camera.rotation.x = pitch

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED

	if event.is_action_pressed("echo_pulse"):
		trigger_echo_pulse()


func _physics_process(delta: float) -> void:
	if global_position.y < FALL_RECOVERY_HEIGHT:
		global_position = spawn_position
		velocity = Vector3.ZERO
		bob_time = 0.0
		movement_noise_timer = 0.0
		jumped_since_ground = false
		camera.position = base_camera_position
		return

	var grounded_before_move := is_on_floor()
	if not grounded_before_move:
		velocity.y -= GRAVITY * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = JUMP_VELOCITY
		jumped_since_ground = true

	var input_direction := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_direction.x, 0.0, input_direction.y)).normalized()
	var target_speed := SPRINT_SPEED if Input.is_action_pressed("sprint") else WALK_SPEED

	if direction:
		var rate := ACCELERATION if is_on_floor() else AIR_ACCELERATION
		var target_velocity := direction * target_speed
		velocity.x = move_toward(velocity.x, target_velocity.x, rate * target_speed * delta)
		velocity.z = move_toward(velocity.z, target_velocity.z, rate * target_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, STOP_SPEED * delta)
		velocity.z = move_toward(velocity.z, 0.0, STOP_SPEED * delta)

	update_camera_bob(delta, direction)
	move_and_slide()
	_update_noise(delta, direction, grounded_before_move)


func _update_noise(delta: float, direction: Vector3, grounded_before_move: bool) -> void:
	if jumped_since_ground and not grounded_before_move and is_on_floor():
		_emit_noise(LANDING_NOISE_RADIUS, &"landing")
		jumped_since_ground = false

	if direction.length_squared() < 0.01 or not is_on_floor():
		movement_noise_timer = 0.0
		return

	movement_noise_timer -= delta
	if movement_noise_timer > 0.0:
		return

	var running := Input.is_action_pressed("sprint")
	if running:
		_emit_noise(RUN_NOISE_RADIUS, &"run")
		movement_noise_timer = RUN_NOISE_INTERVAL
	else:
		_emit_noise(WALK_NOISE_RADIUS, &"walk")
		movement_noise_timer = WALK_NOISE_INTERVAL


func _emit_noise(radius: float, kind: StringName) -> void:
	if noise_events == null:
		push_error("NoiseEvents node is missing from the level.")
		return
	noise_events.call("emit_noise", self, radius, kind)


func update_camera_bob(delta: float, direction: Vector3) -> void:
	if not is_on_floor() or direction.length_squared() < 0.01:
		bob_time = move_toward(bob_time, 0.0, delta * 2.0)
		camera.position = camera.position.lerp(base_camera_position, delta * 8.0)
		return

	bob_time += delta * BOB_FREQUENCY
	var bob_offset := Vector3(
		cos(bob_time * 0.5) * BOB_AMPLITUDE * 0.35,
		sin(bob_time) * BOB_AMPLITUDE,
		0.0
	)
	camera.position = camera.position.lerp(base_camera_position + bob_offset, delta * 10.0)


func trigger_echo_pulse() -> void:
	if echo == null:
		return
	if echo_pulse and echo_pulse.activate(global_position + Vector3(0.0, 0.4, 0.0)):
		echo.activate_pulse()
		_emit_noise(SONAR_NOISE_RADIUS, &"sonar")
	else:
		echo.show_message("SONAR EN RECARGA")
