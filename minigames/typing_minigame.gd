extends Control

var words = [
	"no time right now",
	"busy writing a report",
	"cant play atm",
	"later i promise",
	"bro im literally working",
	"stop spamming me",
	"not today man",
	"i have a deadline",
	"ask someone else",
    "im not joining"
]
var messages = [
	"dude we need a healer NOW",
	"bro the party is literally dying",
	"where are you?? we're starting",
	"pls log on, the boss is bugged again",
	"come on man one quick dungeon",
	"everyone left except me dude pls",
	"if you don't come im uninstalling",
	"bro wake up we found rare loot",
	"we queued without you by accident",
    "it's only like a 10 hour raid, join"
]
var word_count: int = 0
var max_word_count: int = 1
var is_typing_minigame_finished = false
var previous_word: String = ""
var previous_message: String = ""

@onready var userinput_line_edit: LineEdit = $UserinputLineEdit
@onready var message_label: Label = $MessageLabel
@onready var word_label: Label = $WordLabel

signal typing_finished

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize()
	generate_new_message()
	generate_new_word()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func generate_new_word() -> void:
	var selected = words.pick_random()
	while selected == previous_word:
		selected = words.pick_random()
	
	previous_word = selected
	word_label.text = selected
	word_count += 1

func generate_new_message() -> void:
	var selected = messages.pick_random()
	while selected == previous_message:
		selected = messages.pick_random()
	
	previous_message = selected
	message_label.text = "Message: " + selected

func complete_minigame() -> void:
	typing_finished.emit()
	queue_free()


func _on_userinput_line_edit_text_submitted(new_text: String) -> void:
	var target = word_label.text
	var typed = userinput_line_edit.text
	
	if typed == target:
		if word_count >= max_word_count:
			complete_minigame()
			return
		
		userinput_line_edit.text = ""
		generate_new_message()
		generate_new_word()
		return
	global.current_task = "Open Microsoft Wurd"
