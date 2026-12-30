extends Area2D

@export var speed = 1000

# Bullet velocity
var velocity = Vector2.ZERO

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += velocity * delta

# Set bullet mussle position and velocity
func start(_transform) -> void:
	transform = _transform
	velocity = transform.x * speed

# Callback for on-screen exit
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	# Delete bullet from scene
	queue_free()

# Callback for collision detection of body
func _on_body_entered(body: Node2D) -> void:
	# Explode when hitting a rock, then remove bullet rom scene
	if body.is_in_group("rocks"):
		body.explode()
		queue_free()

# Callback for collision detection of area
func _on_area_entered(area: Area2D) -> void:
	# Take damage when hit, then remove bullet rom scene
	if area.is_in_group("enemies"):
		area.take_damage(1)
		queue_free()
