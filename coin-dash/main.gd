extends Node

@export var cactus_scene : PackedScene
@export var coin_scene : PackedScene
@export var powerup_scene : PackedScene
@export var playtime = 30

var level
var score
var time_left
var screensize
var playing = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	# Initialize player and make invisible until game start
	screensize = get_viewport().get_visible_rect().size
	$Player.screensize = screensize
	$Player.hide()
	# Uncomment for unit testing
	# new_game()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# When all coin nodes have been collected, create another batch at new game level
	if playing and get_tree().get_nodes_in_group("coins").size() == 0:
		level += 1
		time_left += 5
		
		# Setup board for new game
		setup_board()

		# Add powerup at random time of new game
		$PowerupTimer.wait_time = randf_range(5, 10)
		$PowerupTimer.start()

# Function to start a new game
func new_game():
	playing = true
	level = 1
	score = 0
	time_left = playtime
	
	# Show the player
	$Player.start()
	$Player.show()
	
	# Start game timer
	# Note: powerup timer starts at next level
	$GameTimer.start()
	
	# Initialize HUD (scoreboard)
	$HUD.update_score(score)
	$HUD.update_timer(time_left)

	# Setup game board
	setup_board()
	
# Function to setup each new game
func setup_board():
	$LevelSound.play()
	
	# Remove previous obstacles, and add cactus for each game level
	if get_tree().get_nodes_in_group("obstacles").size() > 0:
		get_tree().call_group("obstacles", "queue_free")
	#for i in level:
	var cactus = cactus_scene.instantiate()
	add_child(cactus)
	cactus.screensize = screensize
	cactus.position = Vector2(randi_range(0, screensize.x), randi_range(0, screensize.y))
	
	# Add more coin instances to random location and
	# increase coin count for each game level.
	for i in level + 4:
		var coin = coin_scene.instantiate()
		add_child(coin)
		coin.screensize = screensize
		coin.position = Vector2(randi_range(0, screensize.x), randi_range(0, screensize.y))

# Main game timer callback
func _on_game_timer_timeout() -> void:
	time_left -= 1
	$HUD.update_timer(time_left)
	if time_left <= 0:
		game_over()

func game_over():
	# Stop the game
	$EndSound.play()
	playing = false
	
	# Stop game timers
	$GameTimer.stop()
	$PowerupTimer.stop()
	
	# Remove all remaining obstacles and coins
	get_tree().call_group("obstacles", "queue_free")
	get_tree().call_group("coins", "queue_free")
	$HUD.show_game_over()
	$Player.die()

func _on_player_hurt() -> void:
	game_over()

func _on_player_pickup(type) -> void:
	match type:
		"coin":
			# Player pickup coin
			$CoinSound.play()
			score += 1
			$HUD.update_score(score)
		"powerup":
			# Player pickup coin
			$PowerupSound.play()
			time_left += 8
			$HUD.update_timer(time_left)

func _on_hud_start_game() -> void:
	new_game()

# Powerup timer callback
func _on_powerup_timer_timeout() -> void:
	# Add powerup scene to random location
	var p = powerup_scene.instantiate()
	add_child(p)
	p.screensize = screensize
	p.position = Vector2(randi_range(0, screensize.x), randi_range(0, screensize.y))
