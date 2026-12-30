extends Area2D

@export var bullet_scene : PackedScene
@export var speed = 150
@export var rotation_speed = 120
@export var health = 3
@export var bullet_spread = 0.15

# Enemy properties
var follow  # path being followed
var target = null

# Called when the node enters the scene for the first time
func _ready() -> void:
	# Randomly follow one of the enemy paths and don't loop
	$Sprite2D.frame = randi() % 3
	var path = $EnemyPaths.get_children()[randi() % $EnemyPaths.get_child_count()]
	follow = PathFollow2D.new()
	path.add_child(follow)
	follow.loop = false
	
	# Start gun cooldown timer
	var gun_timeout = randf_range(2, 4)
	$GunCooldown.start(gun_timeout)

# Physics engine callback
func _physics_process(delta):
	rotation += deg_to_rad(rotation_speed) * delta
	follow.progress += speed * delta
	position = follow.global_position
	
	# Remove enemy from scene at path end
	if follow.progress_ratio >= 1:
		queue_free()
	
# Handle enemy bullet creation
func shoot() -> void:
	# Get direction of the Player and add directional randomness
	var dir = global_position.direction_to(target.global_position)
	dir = dir.rotated(randf_range(-bullet_spread, bullet_spread))
	
	# Add bullet to scene and set position
	var bullet = bullet_scene.instantiate()
	get_tree().root.add_child(bullet)
	bullet.start(global_position, dir)
	$LaserSound.play()

# Handle pulsed of enemy fire with delays
func shoot_pulses(pulses, delay):
	for pulse in pulses:
		shoot()
		await get_tree().create_timer(delay).timeout

# Timer callback for gun cooldown and rearm
func _on_gun_cooldown_timeout() -> void:
	# shoot()  # single shot
	var pulses = randi_range(1, 3)
	shoot_pulses(pulses, 0.20)  # pulsed shots

# Accumulate damage
func take_damage(amount):
	$AnimationPlayer.play("flash")

	# Show explosion when health exhausted
	health -= amount
	if health <= 0:
		explode()

# Animate an explosion
func explode():
	# Full stop
	speed = 0
	$GunCooldown.stop()
	$CollisionShape2D.set_deferred("disabled", true)
	
	# Show explosion
	$ExplosionSound.play()
	$Explosion.show()
	$Explosion/AnimationPlayer.play("explosion")
	await $Explosion/AnimationPlayer.animation_finished
	
	# Remove enemy from scene
	queue_free()

# Callback for collision detection
func _on_body_entered(body: Node2D) -> void:
	# Ignore rock collsion
	if body.is_in_group("rocks"):
		return
	
	# Show explosion and affect player's shield
	explode()
	body.shield -= 50
