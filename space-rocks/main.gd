extends Node2D

@export var rock_scene : PackedScene
@export var enemy_scene: PackedScene

var screensize = Vector2.ZERO

# Game properties
var level = 0
var score = 0
var playing = false
var spawning = false

# Called when the node enters the scene for the first time.
func _ready() -> void:
	# Get dimensions for screen wrap
	screensize = get_viewport().get_visible_rect().size
	
	# Spawn initial rocks
	for i in 3:
		spawn_rock(3)

# Accept pause input
func _input(event):
	if event.is_action_pressed("pause"):
		# Do nothing if not playing
		if not playing:
			return

		# Toggle game pause
		get_tree().paused = not get_tree().paused
		var message = $HUD/VBoxContainer/Message
		if get_tree().paused:
			message.text = "Paused"
			message.show()
		else:
			message.text = ""
			message.hide()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Do nothing if not playing
	if not playing:
		return

	# If no rocks remain, increment game level
	if get_tree().get_nodes_in_group("rocks").is_empty():
		new_level()

# Setup new game appearance
func new_game():
	# Clear previous rocks from scene
	get_tree().call_group("rocks", "queue_free")

	# Initialize game properties
	level = 0
	score = 0
	
	# Show new game in HUD
	$HUD.update_score(score)
	$HUD.show_message("Get Ready!")
	await $HUD/Timer.timeout

	# Reset player
	$Player.reset()

	# Set game state
	playing = true
	$Music.play()

# Set new game level appearance
func new_level():
	$LevelupSound.play()
	
	# Randomly spawn enemy duration
	$EnemyTimer.start(randf_range(4, 8))

	# Announce next level and spawn rocks
	level += 1
	$HUD.show_message("Wave %s" % level)
	for i in level:
		spawn_rock(3)

# End game play
func game_over():
	playing = false
	$HUD.game_over()
	$EnemyTimer.stop()
	$Music.stop()

# Spawn a new rock
func spawn_rock(size, pos=null, vel=null):
	# New rocks have random position and velocity
	if pos == null:
		$RockPath/RockSpawn.progress = randi()
		pos = $RockPath/RockSpawn.position
	if vel == null:
		vel = Vector2.RIGHT.rotated(randf_range(0, TAU)) * randf_range(50, 125)

	# Add rock to the scene
	var rock = rock_scene.instantiate()
	rock.screensize = screensize
	rock.start(pos, vel, size)
	call_deferred("add_child", rock)
	
	# Subscribe to rock explosion
	rock.exploded.connect(self._on_rock_exploded)

# Handle rock explosion event
func _on_rock_exploded(size, radius, pos, vel):
	$ExplosionSound.play()
	score += 10 * size
	$HUD.update_score(score)

	# Ignore small rocks
	if size <= 1:
		return
	
	# Create two smalleer rocks, travelling in opposite directions
	for offset in [-1, 1]:
		var dir = $Player.position.direction_to(pos).orthogonal() * offset
		var newpos = pos + dir * radius
		var newvel = dir * vel.length() * 1.1
		spawn_rock(size - 1, newpos, newvel)

# Timer callback to add new enemy after current one expires
func _on_enemy_timer_timeout() -> void:
	# Add new enemy to the scene
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	enemy.target = $Player
	
	# Start timer for next enemy to appear
	$EnemyTimer.start(randf_range(8, 20))
