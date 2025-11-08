extends CharacterBody2D
@export var speed = 50
@export var gravity = 900
var facing = 1

func _physics_process(delta):
	velocity.y += gravity * delta
	velocity.x = facing * speed
	$Sprite2D.flip_h = velocity.x > 0
	move_and_slide()
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_collider().name == "Player":
			collision.get_collider().hurt()
		if collision.get_normal().x != 0:
			facing = sign(collision.get_normal().x)
	if position.y > 10000:
		queue_free()

func take_damage():
	$CollisionShape2D.set_deferred("disabled", true)
	set_physics_process(false)
	queue_free()

func start(pos):
	global_position = pos
