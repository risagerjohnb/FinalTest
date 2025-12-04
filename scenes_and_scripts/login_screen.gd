extends Control
@onready var username_line_edit: LineEdit = $VBoxContainer/UsernameLineEdit
@onready var password_line_edit: LineEdit = $VBoxContainer/PasswordLineEdit

var report_writing_scene = preload("res://scenes_and_scripts/report_writing_screen.tscn")
var report_writing_instance = null


func _on_login_button_pressed() -> void:
	if username_line_edit.text == "finaltest" && password_line_edit.text == "password":
		report_writing_instance = report_writing_scene.instantiate()
		add_child(report_writing_instance)
