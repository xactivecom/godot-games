extends Area2D

var screensize = Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Start timer to randomly play powerup animation
	$Timer.start(randf_range(4, 8))
	$AnimatedSprite2D.frame = 0

# Powerup operation
func pickup():
	# Wait for collision to be processed of the current frame
	$CollisionShape2D.set_deferred("disabled", true)
	
	# Create tween object for transition of scale-up and fade-out
	# in parallel and quadratic curve shape for fraction of second.
	var tw = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD)
	tw.tween_property(self, "scale", scale * 3, 0.3)
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	await tw.finished
	
	# Remove node from the tree (make it disappear)
	queue_free()

# Powerup timer callback
func _on_lifetime_timeout() -> void:
	# Remove node from the tree (make it disappear)
	queue_free()

# Animation timer callback
func _on_timer_timeout() -> void:
	# Play powerup animation
	$AnimatedSprite2D.frame = 0
	$AnimatedSprite2D.play()

# Area entered callback
func _on_area_entered(area: Area2D) -> void:
	# Keep powerup objects away from obstacles
	if area.is_in_group("obstacles"):
		position = Vector2(randi_range(0, screensize.x), randi_range(0, screensize.y))
