extends Node3D

const EXPANSION_SPEED := 8.5
const MAX_RADIUS := 18.0
@export_range(0.5, 30.0, 0.1) var cooldown_duration := 5.0

signal cooldown_changed(remaining: float, duration: float)
signal pulse_started

@onready var shell: MeshInstance3D = $Shell
@onready var shell_material: ShaderMaterial = shell.get_surface_override_material(0) as ShaderMaterial

var active := false
var pulse_radius := 0.0
var reveal_material: ShaderMaterial
var base_materials: Array[Material] = []
var cooldown_remaining := 0.0
var _hud_update_timer := 0.0


func _ready() -> void:
	shell.visible = false
	reveal_material = ShaderMaterial.new()
	reveal_material.shader = load("res://shaders/echo_reveal.gdshader")
	reveal_material.set_shader_parameter("pulse_radius", 0.0)
	reveal_material.set_shader_parameter("reveal_strength", 0.0)
	reveal_material.set_shader_parameter("reveal_width", 3.2)

	for path in [
		"res://materials/concrete.tres",
		"res://materials/metal_dark.tres",
		"res://materials/metal_rust.tres",
		"res://materials/emergency_red.tres",
		"res://materials/metal_worn.tres",
		"res://materials/concrete_grime.tres",
		"res://materials/oxide_paint.tres",
		"res://materials/hazard_yellow.tres",
		"res://materials/lamp_diffuser.tres",
		"res://materials/warning_lens.tres",
		"res://materials/listener_dark.tres",
		"res://materials/listener_skin.tres"
	]:
		var material := load(path) as Material
		if material:
			base_materials.append(material)
			material.next_pass = reveal_material


func _exit_tree() -> void:
	for material in base_materials:
		if material.next_pass == reveal_material:
			material.next_pass = null


func activate(origin: Vector3) -> bool:
	if active or cooldown_remaining > 0.0:
		return false

	global_position = origin
	pulse_radius = 0.1
	active = true
	cooldown_remaining = cooldown_duration
	shell.visible = true
	shell.scale = Vector3.ONE * 0.1
	reveal_material.set_shader_parameter("pulse_origin", origin)
	reveal_material.set_shader_parameter("pulse_radius", pulse_radius)
	reveal_material.set_shader_parameter("reveal_strength", 1.0)
	shell_material.set_shader_parameter("pulse_origin", origin)
	shell_material.set_shader_parameter("pulse_radius", pulse_radius)
	shell_material.set_shader_parameter("pulse_strength", 1.0)
	cooldown_changed.emit(cooldown_remaining, cooldown_duration)
	pulse_started.emit()
	return true


func _process(delta: float) -> void:
	if cooldown_remaining > 0.0:
		cooldown_remaining = maxf(0.0, cooldown_remaining - delta)
		_hud_update_timer -= delta
		if _hud_update_timer <= 0.0 or cooldown_remaining == 0.0:
			_hud_update_timer = 0.12
			cooldown_changed.emit(cooldown_remaining, cooldown_duration)

	if active:
		pulse_radius = move_toward(pulse_radius, MAX_RADIUS, EXPANSION_SPEED * delta)
		shell.scale = Vector3.ONE * pulse_radius
		reveal_material.set_shader_parameter("pulse_radius", pulse_radius)
		shell_material.set_shader_parameter("pulse_radius", pulse_radius)

		var fade := clampf((MAX_RADIUS - pulse_radius) / 4.0, 0.0, 1.0)
		reveal_material.set_shader_parameter("reveal_strength", fade)

		if pulse_radius >= MAX_RADIUS:
			active = false
			shell.visible = false
			reveal_material.set_shader_parameter("reveal_strength", 0.0)
			shell_material.set_shader_parameter("pulse_strength", 0.0)
