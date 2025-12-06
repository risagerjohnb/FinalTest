extends Node3D

@onready var rain_heavy_audio_stream_player_2d: AudioStreamPlayer2D = $RainHeavyAudioStreamPlayer2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rain_heavy_audio_stream_player_2d.autoplay = true
	rain_heavy_audio_stream_player_2d.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
