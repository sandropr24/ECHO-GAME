extends CanvasLayer

@onready var status: Label = $Status
@onready var fps_label: Label = $FPS
@onready var objective: Label = $Objective
@onready var sonar_indicator: Label = $SonarIndicator
@onready var interaction_prompt: Label = $InteractionPrompt
@onready var message: Label = $Message
@onready var victory_overlay: Control = $VictoryOverlay
@onready var defeat_overlay: Control = $DefeatOverlay

var message_generation := 0


func _ready() -> void:
	status.text = "ECHO // SECTOR 04"
	interaction_prompt.visible = false
	message.visible = false
	victory_overlay.visible = false
	defeat_overlay.visible = false
	$VictoryOverlay/RestartButton.pressed.connect(_restart_game)
	$DefeatOverlay/RetryButton.pressed.connect(_restart_game)


func _process(_delta: float) -> void:
	fps_label.text = "FPS %d" % Engine.get_frames_per_second()


func activate_pulse() -> void:
	status.text = "ECHO // PULSO 03"
	get_tree().create_timer(0.9).timeout.connect(func() -> void:
		status.text = "ECHO // SECTOR 04"
	)


func set_objective(text: String) -> void:
	objective.text = "OBJETIVO  //  " + text


func set_sonar_cooldown(remaining: float, _duration: float) -> void:
	if remaining <= 0.0:
		sonar_indicator.text = "SONAR  [E]  LISTO"
		sonar_indicator.add_theme_color_override("font_color", Color(0.42, 0.86, 0.92, 0.9))
	else:
		sonar_indicator.text = "SONAR  [E]  %.1f S" % remaining
		sonar_indicator.add_theme_color_override("font_color", Color(0.48, 0.63, 0.65, 0.78))


func set_interaction_prompt(text: String) -> void:
	interaction_prompt.text = text
	interaction_prompt.visible = not text.is_empty()


func show_message(text: String) -> void:
	message_generation += 1
	var current_generation := message_generation
	message.text = text
	message.visible = true
	get_tree().create_timer(1.8).timeout.connect(_clear_message.bind(current_generation))


func show_victory() -> void:
	victory_overlay.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func show_defeat() -> void:
	defeat_overlay.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _clear_message(generation: int) -> void:
	if generation == message_generation:
		message.visible = false


func _restart_game() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().reload_current_scene()
