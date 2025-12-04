extends Control

var title_labels: Array = ["Steam Message: Waddap bro lets play!", "Blizzard Message: WoW Classic released today", "Discord Message: Hey bro, wtf are u doing? lets play", "Discord Message: Join vc, raid is coming up in 1hr"]

@onready var title_label: Label = $DiscordNotification/TitleLabel

signal closed
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize()
	await get_tree().process_frame
	_set_random_position()
	_set_random_title()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _set_random_title():
	var random_title_selector = randi() % title_labels.size()
	title_label.text = title_labels[random_title_selector]

func _set_random_position():
	var viewport_size = get_viewport_rect().size
	var popup_size = get_rect().size
	
	var max_x = (viewport_size.x - popup_size.x) / 2
	var max_y = (viewport_size.y - popup_size.y) / 2
	
	global_position = Vector2(
		randf_range(100, max_x),
		randf_range(100, max_y)
	)

func _on_close_button_pressed() -> void:
	closed.emit()
	queue_free()
