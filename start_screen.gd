extends Node3D

@onready var rain_heavy_audio_stream_player_2d: AudioStreamPlayer2D = $RainHeavyAudioStreamPlayer2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rain_heavy_audio_stream_player_2d.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	Transition._transition()
	await Transition.on_transition_finished
	get_tree().change_scene_to_file("res://scenes_and_scripts/short_introduction.tscn")
