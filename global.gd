extends Node

var mission_text : String = "missiontext"
var is_finished_computer_level: bool = false
var is_finsihed_doomscrolling: bool = false
var computer_store_score: int = 0
var is_player_dead: bool = false
var is_items_all_collected: bool = false
var entered_computer_store: bool = false
var current_task: String = "Work on your project"
var close_count: int = 0
var is_computer_broken: bool = false

func _player_outcome(outcome: bool):
	is_player_dead = outcome
	get_tree().change_scene_to_file("res://scenes_and_scripts/win_lose_screen.tscn")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
