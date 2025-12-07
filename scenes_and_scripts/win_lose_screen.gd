extends Control

@onready var label: Label = $VBoxContainer/Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if global.is_player_dead == true:
		label.text = "You got kidnapped and failed your test."
	else:
		label.text = "You got back home safe, repaired your pc and passed the final test! Thanks for trying the demo"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_main_menu_button_pressed() -> void:
	pass # Replace with function body.


func _on_exit_game_button_pressed() -> void:
	get_tree().quit()
