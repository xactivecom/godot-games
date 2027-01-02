extends CharacterBody2D

signal life_changed
signal died

@export var gravity = 750
@export var run_speed = 150
@export var jump_speed = -300

enum { IDLE, RUN, JUMP, HURT, DEAD, CLIMB }
var state = IDLE
var jump_count = 0
var last_floor = false
var is_on_ladder = false

# Set default health
var life = 3: set = set_life
	
func _ready():
	change_state(IDLE)

# Set spawn location
func reset(_position):
	position = _position
	show()
	change_state(IDLE)
	life = 3

# Change state
func change_state(new_state) -> void:
	state = new_state
	print_debug("change to state: ", state)
	match state:
		IDLE:
			$AnimationPlayer.play("idle")
		RUN:
			$AnimationPlayer.play("run")
		HURT:
			$AnimationPlayer.play("hurt")
			
			# Move away from damaging object
			velocity.y = -200
			velocity.x = -100 * sign(velocity.x)
			
			# Lose a life
			life -= 1
			await get_tree().create_timer(0.5).timeout
			change_state(IDLE)
			if life <= 0:
				change_state(DEAD)
		JUMP:
			$AnimationPlayer.play("jump_up")
			#jump_count = 1
		DEAD:
			#died.emit()
			hide()
		#CLIMB:
		#	$AnimationPlayer.play("climb")

func get_input():
	# Don't allow movement when hurt
	if state == HURT:
		return

	# Get input controls
	var right = Input.is_action_pressed("right")
	var left = Input.is_action_pressed("left")
	
	# Player must press jump key for individual jumps
	var jump = Input.is_action_just_pressed("jump")
	#var up = Input.is_action_pressed("up")
	#var down = Input.is_action_pressed("down")
	
	velocity.x = 0
	
	if right:
		#velocity.x += run_speed if state != CLIMB else run_speed / 3
		velocity.x += run_speed
		$Sprite2D.flip_h = false
	if left:
		#velocity.x -= run_speed if state != CLIMB else run_speed / 3
		velocity.x -= run_speed
		$Sprite2D.flip_h = true
	# double jumping
	#if jump and state == JUMP and jump_count < max_jumps and jump_count > 0:
		#$JumpSound.play()
		#$AnimationPlayer.play("jump_up")
		#velocity.y = jump_speed / double_jump_factor
		#jump_count += 1
		
	# Only allow jumping when on the ground
	if jump and is_on_floor():
		#$JumpSound.play()
		change_state(JUMP)
		velocity.y = jump_speed
	# IDLE transitions to RUN when moving
	if state == IDLE and velocity.x != 0:
		change_state(RUN)
	# RUN transitions to IDLE when standing still
	if state == RUN and velocity.x == 0:
		change_state(IDLE)
	# Transition to JUMP when in the air
	if state in [IDLE, RUN] and !is_on_floor():
		change_state(JUMP)

# Callback for physics engine
func _physics_process(delta):
	# Add pull of gravity
	velocity.y += gravity * delta
	
	# Get input controls
	get_input()

	# Move character
	move_and_slide()
	
	# Detect when jump ends
	if state == JUMP and is_on_floor():
		change_state(IDLE)

	# Switch to jump down animation when falling
	if state == JUMP and velocity.y > 0:
		$AnimationPlayer.play("jump_down")

# Set being hurt
func hurt():
	if state != HURT:
		#$HurtSound.play()
		change_state(HURT)

# Set health status
func set_life(value):
	life = value
	life_changed.emit(life)
	if life <= 0:
		change_state(DEAD)
