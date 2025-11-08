extends CharacterBody2D
signal died
signal end
@export var gravity = 750
@export var run_speed = 150
@export var jump_speed = -300
enum {IDLE, RUN, JUMP, HURT, DEAD, WAIT}
var state = IDLE
func _ready():
	change_state(IDLE)

func change_state(new_state):
	state = new_state
	match state:
		IDLE:
			$AnimationPlayer.stop()
			$Sprite2D.frame = 0
		WAIT:
			$AnimationPlayer.stop()
			$Sprite2D.frame = 0
		RUN:
			$AnimationPlayer.play("run")
		JUMP:
			$AnimationPlayer.stop()
			$Sprite2D.frame = 2
		DEAD:
			died.emit()
			$Sprite2D.frame = 3
			$CollisionShape2D.disabled = true
			velocity.y = -200
			velocity.x = -100 * sign(velocity.x)
func get_input():
	if state == DEAD or state == WAIT:
		return 
	var right = Input.is_action_pressed("right")
	var left = Input.is_action_pressed("left")
	var jump = Input.is_action_just_pressed("jump")
	# movement occurs in all states
	velocity.x = 0
	if right:
		velocity.x += run_speed
		$Sprite2D.flip_h = false
	if left:
		velocity.x -= run_speed
		$Sprite2D.flip_h = true
	# only allow jumping when on the ground
	if jump and is_on_floor():
		change_state(JUMP)
		velocity.y = jump_speed
	# IDLE transitions to RUN when moving
	if state == IDLE and velocity.x != 0:
		change_state(RUN)
	# RUN transitions to IDLE when standing still
	if state == RUN and velocity.x == 0:
		change_state(IDLE)
	# transition to JUMP when in the air
	if state in [IDLE, RUN] and !is_on_floor():
		change_state(JUMP)

func _physics_process(delta):
	velocity.y += gravity * delta
	get_input()
	move_and_slide()
	if state == DEAD:
		return
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_collider().is_in_group("danger"):
			hurt()
		if collision.get_collider().is_in_group("enemies"):
			if position.y < collision.get_collider().position.y:
				collision.get_collider().take_damage()
				velocity.y = -200
			else:
				hurt()
	if state == JUMP and is_on_floor():
		change_state(IDLE)
	if global_position.y > 100:
		hurt()
	if global_position.x > 2860 and state != WAIT:
		end.emit()
		end_scene()

func reset(_position, cutscene):
	position = _position
	velocity.x = 0
	show()
	if !cutscene:
		change_state(IDLE)
	else:
		change_state(WAIT)
	$CollisionShape2D.disabled = false

func hurt():
	if state != DEAD:
		change_state(DEAD)

func end_scene():
	change_state(WAIT)
	$AnimationPlayer.stop()
	$Sprite2D.frame = 2
	velocity.y = jump_speed
	velocity.x = run_speed
	$Sprite2D.flip_h = false
	await get_tree().create_timer(0.4).timeout
	velocity.x = 0
	await get_tree().create_timer(1).timeout
	$Sprite2D.frame = 0
