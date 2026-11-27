extends Node

@onready var player: CharacterBody3D = $"../Player"
@onready var fuse_pickup: Area3D = $"../FusePickup"
@onready var fuse_panel: Area3D = $"../FusePanel"
@onready var locked_door: StaticBody3D = $"../IndustrialZone/DoorA"
@onready var exit_door: StaticBody3D = $"../IndustrialZone/DoorB"
@onready var door_a_navigation_link: NavigationLink3D = $"../IndustrialZone/DoorALink"
@onready var door_b_navigation_link: NavigationLink3D = $"../IndustrialZone/DoorBLink"
@onready var exit_approach: Area3D = $"../ExitApproach"
@onready var victory_zone: Area3D = $"../VictoryZone"
@onready var echo_pulse: Node3D = $"../EchoPulse"
@onready var soundscape: Node = $"../Soundscape"
@onready var hud: CanvasLayer = player.get_node("EchoInterface")
@onready var interaction: Node = player.get_node("Head/Camera3D/InteractionController")

var completed := false
var defeated := false


func _ready() -> void:
	fuse_pickup.collected.connect(_on_fuse_collected)
	fuse_panel.fuse_installed.connect(_on_fuse_installed)
	locked_door.opened.connect(_enable_door_a_navigation)
	exit_door.opened.connect(_enable_door_b_navigation)
	exit_approach.body_entered.connect(_on_exit_approached)
	victory_zone.body_entered.connect(_on_victory_zone_entered)
	interaction.prompt_changed.connect(hud.set_interaction_prompt)
	interaction.feedback_requested.connect(hud.show_message)
	echo_pulse.cooldown_changed.connect(hud.set_sonar_cooldown)
	echo_pulse.pulse_started.connect(soundscape.play_sonar)
	locked_door.opening.connect(soundscape.play_unlock)
	exit_door.opening.connect(soundscape.play_unlock)

	hud.set_objective("ENCUENTRA EL FUSIBLE")
	hud.set_sonar_cooldown(echo_pulse.cooldown_remaining, echo_pulse.cooldown_duration)


func _on_fuse_collected(_item_id: String) -> void:
	hud.set_objective("INSTALA EL FUSIBLE EN EL PANEL ELECTRICO")
	hud.show_message("FUSIBLE ADQUIRIDO")
	soundscape.play_pickup()


func _on_fuse_installed() -> void:
	locked_door.unlock()
	hud.set_objective("ENCUENTRA LA SALIDA")
	hud.show_message("ACCESO RESTABLECIDO")


func _on_exit_approached(body: Node3D) -> void:
	if not body.is_in_group("player") or not locked_door.is_open:
		return

	exit_door.open()
	hud.show_message("PUERTA DE SALIDA: APERTURA")


func _on_victory_zone_entered(body: Node3D) -> void:
	if completed or defeated or not body.is_in_group("player") or not exit_door.is_open:
		return

	completed = true
	soundscape.play_victory()
	hud.show_victory()
	get_tree().paused = true


func trigger_defeat() -> void:
	if completed or defeated:
		return

	defeated = true
	hud.show_defeat()
	get_tree().paused = true


func _enable_door_a_navigation() -> void:
	door_a_navigation_link.enabled = true


func _enable_door_b_navigation() -> void:
	door_b_navigation_link.enabled = true
