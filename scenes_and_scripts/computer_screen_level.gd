extends Control

var login_scene = preload("res://scenes_and_scripts/login_screen.tscn")
var login_instance = null

var report_writing_scene = preload("res://scenes_and_scripts/report_writing_screen.tscn")
var report_writing_instance = null

func _ready() -> void:
	report_writing_instance = report_writing_scene.instantiate()
	add_child(report_writing_instance)
