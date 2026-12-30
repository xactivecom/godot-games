extends RigidBody2D

signal exploded

var screensize = Vector2.ZERO

# Rock properties
var size
var radius
var scale_factor = 0.2

# Called when the node enters the scene for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

# Set rock start position, velocity and size
func start(_position, _velocity, _size):
	position = _position
	size = _size
	mass = 1.5 * size
	
	# Set collision vector dimensions
	$Sprite2D.scale = Vector2.ONE * scale_factor * size
	radius = int($Sprite2D.texture.get_size().x / 2 * scale_factor * size)
	var shape = CircleShape2D.new()
	shape.radius = radius
	$CollisionShape2D.shape = shape
	linear_velocity = _velocity
	angular_velocity = randf_range(-PI, PI)
	
	# Set explosion dimensions
	$Explosion.scale = Vector2.ONE * 0.75 * size

# Physics engine influence callback
func _integrate_forces(physics_state):
	# Constrain transform to screen bounds
	var xform = physics_state.transform
	xform.origin.x = wrapf(xform.origin.x, 0 - radius, screensize.x + radius)
	xform.origin.y = wrapf(xform.origin.y, 0 - radius, screensize.y + radius)
	physics_state.transform = xform

# Animate rock explosion
func explode():
	# Prevent conflict with physics engine
	$CollisionShape2D.set_deferred("disabled", true)
	
	# Hide rock, show explosion
	$Sprite2D.hide()
	$Explosion/AnimationPlayer.play("explosion")
	$Explosion.show()
	exploded.emit(size, radius, position, linear_velocity)
	linear_velocity = Vector2.ZERO
	angular_velocity = 0
	
	# Wait for explosion to render, then delete from scene
	await $Explosion/AnimationPlayer.animation_finished
	queue_free()
