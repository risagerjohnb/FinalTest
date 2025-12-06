extends Control

@onready var label: Label = $VBoxContainer/Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if global.is_player_dead == true:
		label.text = "You failed. Wanna try again?"
	else:
		label.text = "You got back home safe, repaired your pc and passed the final test!"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_retry_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes_and_scripts/game.tscn")


func _on_main_menu_button_pressed() -> void:
	pass # Replace with function body.


func _on_exit_game_button_pressed() -> void:
	get_tree().quit()
