extends Node

@onready var ambience: AudioStreamPlayer = $Ambience
@onready var one_shot: AudioStreamPlayer = $OneShot

var _streams: Dictionary = {}


func _ready() -> void:
	_streams = {
		"ambience": load("res://audio/industrial_ambience.wav"),
		"sonar": load("res://audio/sonar_pulse.wav"),
		"pickup": load("res://audio/fuse_pickup.wav"),
		"unlock": load("res://audio/door_unlock.wav"),
		"victory": load("res://audio/level_complete.wav")
	}

	for key in _streams:
		if _streams[key] == null:
			push_error("Audio resource failed to load: %s" % key)
			return

	ambience.stream = _streams["ambience"]
	ambience.finished.connect(_loop_ambience)
	ambience.play()


func play_sonar() -> void:
	_play("sonar", -4.0)


func play_pickup() -> void:
	_play("pickup", -5.0)


func play_unlock() -> void:
	_play("unlock", -3.0)


func play_victory() -> void:
	ambience.stop()
	_play("victory", -2.0)


func _play(key: String, volume: float) -> void:
	one_shot.stream = _streams[key]
	one_shot.volume_db = volume
	one_shot.play()


func _loop_ambience() -> void:
	if is_inside_tree():
		ambience.play()
