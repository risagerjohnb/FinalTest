# ProtoController v1.0 by Brackeys
# CC0 License
# Intended for rapid prototyping of first-person games.
# Happy prototyping!

extends CharacterBody3D

## Can we move around?
@export var can_move : bool = true
## Are we affected by gravity?
@export var has_gravity : bool = true
## Can we press to jump?
@export var can_jump : bool = true
## Can we hold to run?
@export var can_sprint : bool = false
## Can we press to enter freefly mode (noclip)?
@export var can_freefly : bool = false

@export_group("Speeds")
## Look around rotation speed.
@export var look_speed : float = 0.002
## Normal speed.
@export var base_speed : float = 7.0
## Speed of jump.
@export var jump_velocity : float = 4.5
## How fast do we run?
@export var sprint_speed : float = 10.0
## How fast do we freefly?
@export var freefly_speed : float = 25.0

@export_group("Input Actions")
## Name of Input Action to move Left.
@export var input_left : String = "ui_left"
## Name of Input Action to move Right.
@export var input_right : String = "ui_right"
## Name of Input Action to move Forward.
@export var input_forward : String = "ui_up"
## Name of Input Action to move Backward.
@export var input_back : String = "ui_down"
## Name of Input Action to Jump.
@export var input_jump : String = "ui_accept"
## Name of Input Action to Sprint.
@export var input_sprint : String = "sprint"
## Name of Input Action to toggle freefly mode.
@export var input_freefly : String = "freefly"

var mouse_captured : bool = false
var look_rotation : Vector2
var move_speed : float = 0.0
var freeflying : bool = false

## IMPORTANT REFERENCES
@onready var head: Node3D = $Head
@onready var collider: CollisionShape3D = $Collider
@onready var interact_label: Label = $CanvasLayer/InteractLabel

@onready var apartment_level: Node3D = $"../ApartmentLevel"
@onready var computer_store_level: Node3D = $".."

@onready var crt_monitor: Node3D = $"../CrtMonitor"
@onready var keyboard: Node3D = $"../keyboard"
@onready var computer: Node3D = $"../computer"

var computer_screen_scene = preload("res://scenes_and_scripts/computer_screen_level.tscn")
var computer_screen_instance = null
@onready var task_label: Label = %TaskLabel
@onready var time_label: Label = $CanvasLayer/TimeLabel
@onready var timer: Timer = $Timer
@onready var greyrat_2: Node3D = $"../ApartmentLevel/Room/greyrat2"
@onready var eat_audio_stream_player_2d: AudioStreamPlayer2D = $EatAudioStreamPlayer2D
@onready var door_open_audio_stream_player_2d_2: AudioStreamPlayer2D = $DoorOpenAudioStreamPlayer2D2
@onready var door_close_audio_stream_player_2d_3: AudioStreamPlayer2D = $DoorCloseAudioStreamPlayer2D3
@onready var windows_startup_audio_stream_player_2d: AudioStreamPlayer2D = $WindowsStartupAudioStreamPlayer2D
@onready var pick_up_sound: AudioStreamPlayer2D = $PickUpSound
@onready var computer_broken_sound: AudioStreamPlayer2D = $ComputerBrokenSound

var can_go_to_computer_store: bool = false
var ate_rat: bool = false

func _ready() -> void:
	check_input_mappings()
	look_rotation.y = rotation.y
	look_rotation.x = head.rotation.x
	time_label.hide()
	if global.entered_computer_store == true:
		time_label.show()
		timer.start()

func _process(delta: float) -> void:
	if global.entered_computer_store == true:
		_update_timer_label()
		global.current_task = "Collect the computer parts: %s" % global.computer_store_score
	task_label.text = global.current_task

func _update_timer_label():
	if timer.time_left > 0.0:
		time_label.text = "%0.1f" % timer.time_left
	else:
		global.is_player_dead = true
		get_tree().change_scene_to_file("res://scenes_and_scripts/win_lose_screen.tscn")
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _unhandled_input(event: InputEvent) -> void:
	# Mouse capturing
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		capture_mouse()
	if Input.is_key_pressed(KEY_ESCAPE):
		release_mouse()
	
	# Look around
	if mouse_captured and event is InputEventMouseMotion:
		rotate_look(event.relative)
	
	# Toggle freefly mode
	if can_freefly and Input.is_action_just_pressed(input_freefly):
		if not freeflying:
			enable_freefly()
		else:
			disable_freefly()


func _physics_process(delta: float) -> void:
	if is_instance_valid(interact_label):
		interact_label.hide()
		if %SeeCast3D.is_colliding():
			var target = %SeeCast3D.get_collider()
			if target != null:
				if target.has_method("_interact"):
					interact_label.text = "Press E to interact"
					if !is_instance_valid(computer_screen_instance):
						interact_label.show()
					if Input.is_action_just_pressed("interact") && !is_instance_valid(computer_screen_instance) && global.is_finished_computer_level == false:
						windows_startup_audio_stream_player_2d.play()
						Transition._transition()
						await Transition.on_transition_finished
						computer_screen_instance = computer_screen_scene.instantiate()
						add_child(computer_screen_instance)
						interact_label.hide()
						%ProtoController.can_move = false
						Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
						return
					elif Input.is_action_just_pressed("interact") && global.is_computer_broken == true:
						computer_broken_sound.play()
						global.current_task = "Computer broke down! Go to the computer store"
						can_go_to_computer_store = true
						interact_label.hide()
				if target.has_method("_interact_with_apartment_door") && can_go_to_computer_store == true:
					interact_label.text = "Press E to go to the computer store"
					interact_label.show()
					if Input.is_action_just_pressed("interact"):
						door_open_audio_stream_player_2d_2.play()
						Transition._transition()
						await Transition.on_transition_finished
						get_tree().change_scene_to_file("res://scenes_and_scripts/computer_store_level.tscn")
						door_close_audio_stream_player_2d_3.play()
						time_label.show()
						global.current_task = "Collect the computer parts: %s / 3" % global.computer_store_score
						global.entered_computer_store = true
				if target.is_in_group("Collect"):
					interact_label.text = "Press E to collect"
					interact_label.show()
					if Input.is_action_just_pressed("interact"):
						target.queue_free()
						pick_up_sound.play()
						global.computer_store_score += 1
						task_label.text = "You collected: %s / 3" % global.computer_store_score
						if global.computer_store_score == 3:
							$"../EnemyArea3D/Timer".start()
				if target.is_in_group("Pushable"):
					interact_label.text = "Press E to break wall down"
					interact_label.show()
					if Input.is_action_just_pressed("interact"):
						$"../CSGCombiner3D/Wall8".queue_free()
				if target.is_in_group("ChangeScene") && global.computer_store_score == 3:
					interact_label.text = "Press E to escape"
					interact_label.show()
					if Input.is_action_just_pressed("interact"):
						timer.stop()
						get_tree().change_scene_to_file("res://scenes_and_scripts/win_lose_screen.tscn")
						Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
				if target.is_in_group("Consume") && global.is_finished_computer_level == true:
					interact_label.text = "Press E to consume pizza"
					interact_label.show()
					if Input.is_action_just_pressed("interact") && is_instance_valid(greyrat_2):
						interact_label.hide()
						greyrat_2.queue_free()
						eat_audio_stream_player_2d.play()
						global.current_task = "Doomscroll on bed"
						ate_rat = true
				if target.is_in_group("Bed") && ate_rat == true:
					interact_label.text = "Press E to doomscroll"
					interact_label.show()
					if Input.is_action_just_pressed("interact"):
						global.is_computer_broken = true
						interact_label.hide()
						Transition._transition()
						await Transition.on_transition_finished
						$"../ApartmentLevel/Room/mattress/StaticBody3D".queue_free()
						global.current_task = "Start programming"

	
	# If freeflying, handle freefly and nothing else
	if can_freefly and freeflying:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var motion := (head.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		motion *= freefly_speed * delta
		move_and_collide(motion)
		return
	
	# Apply gravity to velocity
	if has_gravity:
		if not is_on_floor():
			velocity += get_gravity() * delta

	# Apply jumping
	if can_jump:
		if Input.is_action_just_pressed(input_jump) and is_on_floor():
			velocity.y = jump_velocity

	# Modify speed based on sprinting
	if can_sprint and Input.is_action_pressed(input_sprint):
			move_speed = sprint_speed
	else:
		move_speed = base_speed

	# Apply desired movement to velocity
	if can_move:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if move_dir:
			velocity.x = move_dir.x * move_speed
			velocity.z = move_dir.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			velocity.z = move_toward(velocity.z, 0, move_speed)
	else:
		velocity.x = 0
		velocity.y = 0
	
	# Use velocity to actually move
	move_and_slide()


## Rotate us to look around.
## Base of controller rotates around y (left/right). Head rotates around x (up/down).
## Modifies look_rotation based on rot_input, then resets basis and rotates by look_rotation.
func rotate_look(rot_input : Vector2):
	look_rotation.x -= rot_input.y * look_speed
	look_rotation.x = clamp(look_rotation.x, deg_to_rad(-85), deg_to_rad(85))
	look_rotation.y -= rot_input.x * look_speed
	transform.basis = Basis()
	rotate_y(look_rotation.y)
	head.transform.basis = Basis()
	head.rotate_x(look_rotation.x)


func enable_freefly():
	collider.disabled = true
	freeflying = true
	velocity = Vector3.ZERO

func disable_freefly():
	collider.disabled = false
	freeflying = false


func capture_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mouse_captured = true


func release_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	mouse_captured = false


## Checks if some Input Actions haven't been created.
## Disables functionality accordingly.
func check_input_mappings():
	if can_move and not InputMap.has_action(input_left):
		push_error("Movement disabled. No InputAction found for input_left: " + input_left)
		can_move = false
	if can_move and not InputMap.has_action(input_right):
		push_error("Movement disabled. No InputAction found for input_right: " + input_right)
		can_move = false
	if can_move and not InputMap.has_action(input_forward):
		push_error("Movement disabled. No InputAction found for input_forward: " + input_forward)
		can_move = false
	if can_move and not InputMap.has_action(input_back):
		push_error("Movement disabled. No InputAction found for input_back: " + input_back)
		can_move = false
	if can_jump and not InputMap.has_action(input_jump):
		push_error("Jumping disabled. No InputAction found for input_jump: " + input_jump)
		can_jump = false
	if can_sprint and not InputMap.has_action(input_sprint):
		push_error("Sprinting disabled. No InputAction found for input_sprint: " + input_sprint)
		can_sprint = false
	if can_freefly and not InputMap.has_action(input_freefly):
		push_error("Freefly disabled. No InputAction found for input_freefly: " + input_freefly)
		can_freefly = false
