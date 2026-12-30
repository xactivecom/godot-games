extends CanvasLayer

signal start_game

@onready var lives_counter = $MarginContainer/HBoxContainer/LivesCounter.get_children()
@onready var score_label = $MarginContainer/HBoxContainer/ScoreLabel
@onready var shield_bar = $MarginContainer/HBoxContainer/ShieldBar
@onready var message = $VBoxContainer/Message
@onready var start_button = $VBoxContainer/StartButton

# Preload shield bar textures
var bar_textures = {
	"green": preload("res://assets/bar_green_200.png"),
	"yellow": preload("res://assets/bar_yellow_200.png"),
	"red": preload("res://assets/bar_red_200.png")
}

# Show message for a timed interval
func show_message(text) -> void:
	message.text = text
	message.show()
	$Timer.start()
	
# Update HUD score label
func update_score(value) -> void:
	score_label.text = str(value)
	
# Update HUD lives counter
func update_lives(value) -> void:
	for item in 3:
		lives_counter[item].visible = value > item

# Update shield strength
func update_shield(value) -> void:
	shield_bar.texture_progress = bar_textures["green"]
	if value < 0.4:
		shield_bar.texture_progress = bar_textures["red"]
	elif value < 0.7:
		shield_bar.texture_progress = bar_textures["yellow"]
	shield_bar.value = value

# Update HUD for game over
func game_over() -> void:
	show_message("Game Over")
	await $Timer.timeout
	start_button.show()

# Update HUD for new game
func _on_start_button_pressed() -> void:
	start_button.hide()
	start_game.emit()

# Timer callback to clear the message
func _on_timer_timeout() -> void:
	message.hide()
	message.text = ""
