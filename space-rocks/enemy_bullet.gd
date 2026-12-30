extends Area2D

@export var speed = 800
@export var damage = 15

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += transform.x * speed * delta

# Set enemy bullet position and rotation
func start(_pos, _dir):
	position = _pos
	rotation = _dir.angle()

# Callback for on-screen exit
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	# Remove bullet from scene
	queue_free()

# Callback for collision detection
func _on_body_entered(body: Node2D) -> void:
	# Damage the player when hit
	if body.name == "Player":
		body.shield -= damage

	# Remove bullet from scene
	queue_free()
