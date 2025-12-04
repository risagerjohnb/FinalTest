extends Control

var typing_scene = preload("res://minigames/typing_minigame.tscn")
var typing_instance = null

var popup_scene = preload("res://minigames/popup_minigame.tscn")
var popup_instance = null

var max_popups: int = 5
var popup_count: int = 0

var is_finished: bool = false

@onready var wurd_document: TextureRect = $WurdDocument

func _ready() -> void:
	typing_instance = typing_scene.instantiate()
	add_child(typing_instance)

func _on_wurd_button_pressed() -> void:
	wurd_document.show()
	for i in max_popups:
		popup_instance = popup_scene.instantiate()
		add_child(popup_instance)
		popup_count += 1

func _on_line_edit_text_submitted(new_text: String) -> void:
	if new_text == "report":
		print("report text")
		global.is_finished_computer_level = true
		get_tree().change_scene_to_file("res://scenes_and_scripts/game.tscn")
