extends Area3D

@export var speed: float = 3.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.hide()
	self.monitoring = false


func _process(delta: float) -> void:
	if global.computer_store_score == 3:
		self.show()
		self.monitoring = true
		translate(-transform.basis.z * speed * delta)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		global._player_outcome(true)


func _on_timer_timeout() -> void:
	self.queue_free()
