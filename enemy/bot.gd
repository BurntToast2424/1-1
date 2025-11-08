extends CharacterBody2D
@export var speed = 175
@export var gravity = 900
var cutscene = "no"
func _physics_process(delta):
	if cutscene == "end":
		velocity.y += gravity * delta
	move_and_slide()

func start(pos, _cutscene):
	global_position = pos
	cutscene = "no"
	if _cutscene == "start":
		velocity.x = speed


func _on_player_end() -> void:
	await get_tree().create_timer(1).timeout
	cutscene = "end"
