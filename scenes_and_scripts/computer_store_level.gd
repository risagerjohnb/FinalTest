extends Node3D
@onready var door_way_2: CSGBox3D = $CSGCombiner3D/DoorWay2
@onready var background_music: AudioStreamPlayer2D = $BackgroundMusic

func _ready() -> void:
	door_way_2.operation = CSGShape3D.OPERATION_UNION
	background_music.play()

func _process(delta: float) -> void:
	if global.computer_store_score == 2:
		door_way_2.operation = CSGShape3D.OPERATION_SUBTRACTION
