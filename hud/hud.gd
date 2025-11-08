extends CanvasLayer
signal start_game
@onready var score_label = $MarginContainer/HBoxContainer/ScoreLabel
@onready var score_texture = $MarginContainer/HBoxContainer/ScoreTexture
@onready var message = $VBoxContainer/Message
@onready var start_button = $VBoxContainer/StartButton
func show_message(text):
	message.text = text
	message.show()
	$Timer.start()
func update_score(value):
	score_label.text = str(value)

func game_over():
	show_message("Game Over")
	await $Timer.timeout
	start_button.show()

func _on_start_button_pressed() -> void:
	start_button.hide()
	start_game.emit()
	message.hide()
	message.text = ""

func _on_timer_timeout() -> void:
	message.hide()
	message.text = ""

func _on_player_end() -> void:
	await get_tree().create_timer(2).timeout
	show_message("You won!")
	await $Timer.timeout
	start_button.show()
