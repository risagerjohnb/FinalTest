extends Control

var typing_scene = preload("res://minigames/typing_minigame.tscn")
var typing_instance = null

var popup_scene = preload("res://minigames/popup_minigame.tscn")
var popup_instance = null

var max_popups: int = 5
var popup_count: int = 0

var is_finished: bool = false

@onready var wurd_document: TextureRect = $WurdDocument
@onready var typing_audio_stream_player_2d: AudioStreamPlayer2D = $TypingAudioStreamPlayer2D
@onready var windows_start_audio_stream_player_2d: AudioStreamPlayer2D = $WindowsStartAudioStreamPlayer2D

func _ready() -> void:
	typing_instance = typing_scene.instantiate()
	add_child(typing_instance)
	global.current_task = "Write your friend back"

func _on_wurd_button_pressed() -> void:
	windows_start_audio_stream_player_2d.play()
	wurd_document.show()
	for i in max_popups:
		popup_instance = popup_scene.instantiate()
		add_child(popup_instance)
		popup_count += 1
	global.current_task = "Close the messages"


func _on_start_writing_button_pressed() -> void:
	global.is_finished_computer_level = true
	typing_audio_stream_player_2d.play()
	Transition._transition()
	await Transition.on_transition_finished
	get_tree().change_scene_to_file("res://scenes_and_scripts/game.tscn")
	global.current_task = "Find something to eat"
