extends RigidBody2D

signal lives_changed
signal shield_changed
signal dead

@export var bullet_scene : PackedScene
@export var engine_power = 500
@export var spin_power = 8000
@export var fire_rate = 0.25
@export var max_shield = 100.0
@export var shield_regen = 5.0

var screensize = Vector2.ZERO

# Player movement
var thrust = Vector2.ZERO
var rotation_dir = 0

# Player properties
var can_shoot = true
var reset_pos = false
var lives = 0: set = set_lives
var shield = 0: set = set_shield

# Player states
enum {INIT, ALIVE, INVULNERABLE, DEAD}
var state = INIT

# Called when the node enters the scene for the first time.
func _ready() -> void:
	change_state(ALIVE)

	# Get dimensions for screen wrap
	screensize = get_viewport_rect().size
	
	# Limit gun firing rate
	$GunCooldown.wait_time = fire_rate

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	get_input()
	
	# Eventual shield regeneration
	shield += shield_regen * delta

# Physics engine callback
# Note: do not set position directly. Instead, use integrate_forces callback.
func _physics_process(_delta) -> void:
	constant_force = thrust
	constant_torque = rotation_dir * spin_power
	
	# Alternate thrust behaviour
	#var more_thrust = Input.is_action_pressed("thrust")
	#if more_thrust != Vector2.ZERO:
	#	apply_central_force(more_thrust * thrust)
	#var more_spin = Input.get_axis("rotate_left", "rotate_right")
	#if more_spin != 0.0:
	#	apply_torque(more_spin * spin_power)

# Physics engine influence callback
func _integrate_forces(physics_state):
	# Reset player to screen center
	if reset_pos:
		physics_state.transform.origin = screensize / 2
		reset_pos = false
	
	# Constrain transform to screen bounds
	var xform = physics_state.transform
	xform.origin.x = wrapf(xform.origin.x, 0, screensize.x)
	xform.origin.y = wrapf(xform.origin.y, 0, screensize.y)
	physics_state.transform = xform
	
# Change the player state
func change_state(new_state) -> void:
	# Disable the collider in INIT and INVULNERABLE states to prevent
	# glitching the physics engine.
	match new_state:
		INIT:
			$CollisionShape2D.set_deferred("disabled", true)
			$Sprite2D.modulate.a = 0.5  # semi-transparent
		ALIVE:
			$CollisionShape2D.set_deferred("disabled", false)
			$Sprite2D.modulate.a = 1.0  # solid
		INVULNERABLE:
			$CollisionShape2D.set_deferred("disabled", true)
			$Sprite2D.modulate.a = 0.5  # semi-transparent
			$InvulnerabilityTimer.start()
		DEAD:
			$CollisionShape2D.set_deferred("disabled", true)
			$Sprite2D.hide()
			$EngineSound.stop()
			linear_velocity = Vector2.ZERO
			dead.emit()

	# Set new state
	state = new_state

# Detect input controls
func get_input():
	thrust = Vector2.ZERO
	$Exhaust.emitting = false
	if state in [DEAD, INIT]:
		return
	
	# Get thrust and direction
	if Input.is_action_pressed("thrust"):
		thrust = transform.x * engine_power
		$Exhaust.emitting = true
		if not $EngineSound.playing:
			$EngineSound.play()
	else:
		$EngineSound.stop()
	rotation_dir = Input.get_axis("rotate_left", "rotate_right")
	
	# Get firing input
	if Input.is_action_pressed("shoot") and can_shoot:
		shoot()

# Handle bullet creation
func shoot() -> void:
	if state == INVULNERABLE:
		return
	
	# Limit firing rate by disabling gun after each shot
	can_shoot = false
	$GunCooldown.start()
	
	# Add bullet to scene and set appearance
	var bullet = bullet_scene.instantiate()
	get_tree().root.add_child(bullet)
	bullet.start($Muzzle.global_transform)
	$LaserSound.play()

# Update lives property
func set_lives(value) -> void:
	lives = value
	shield = max_shield
	lives_changed.emit(lives)
	if lives <= 0:
		change_state(DEAD)
	else:
		change_state(INVULNERABLE)

# Update shield property
func set_shield(value) -> void:
	value = min(value, max_shield)
	shield = value
	shield_changed.emit(shield / max_shield)
	
	# Explose when shields fail 
	if shield <= 0:
		lives -= 1
		explode()
	
# Reset player state and appearance
func reset() -> void:
	reset_pos = true
	$Sprite2D.show()
	lives = 3
	change_state(ALIVE)
	shield = max_shield

# Timer callback for gun cooldown
func _on_gun_cooldown_timeout() -> void:
	# Re-enable gun
	can_shoot = true

# Timer callback for invulnerability
func _on_invulnerability_timer_timeout() -> void:
	change_state(ALIVE)

# Callback for player collision
func _on_body_entered(body: Node) -> void:
	# Reduce shield due to rock collision
	if body.is_in_group("rocks"):
		shield -= body.size * 25
		body.explode()

# Render an explosion
func explode():
	$ExplosionSound.play()
	$Explosion.show()
	$Explosion/AnimationPlayer.play("explosion")
	await $Explosion/AnimationPlayer.animation_finished
	$Explosion.hide()
