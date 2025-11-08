extends Node2D
@export var enemy_scene : PackedScene
func _ready():
	$Items.hide()
	set_camera_limits()

func set_camera_limits():
	var map_size = $World.get_used_rect()
	var cell_size = $World.tile_set.tile_size
	$Player/Camera2D.limit_left = (map_size.position.x + 1) * cell_size.x
	$Player/Camera2D.limit_right = (map_size.end.x - 1) * cell_size.x

func start():
	get_tree().call_group("enemies", "queue_free")
	spawn_items()
	spawn_enemies()
	score = 0
	$Player.reset($SpawnPoint.position, false)
	$Bot.start($SpawnPointB2.position, "no")

signal score_changed
var item_scene = load("res://items/item.tscn")
var score = 0: set = set_score

func spawn_items():
	var item_cells = $Items.get_used_cells(0)
	for cell in item_cells:
		var data = $Items.get_cell_tile_data(0, cell)
		var type = data.get_custom_data("type")
		var item = item_scene.instantiate()
		add_child(item)
		item.init(type, $Items.map_to_local(cell))
		item.picked_up.connect(self._on_item_picked_up)

func _on_item_picked_up():
	score += 1

func set_score(value):
	score = value
	score_changed.emit(score)

func spawn_enemies():
	var enemy_spawns = $EnemySpawns.get_children()
	for child in enemy_spawns:
		var pos = child.position
		var e = enemy_scene.instantiate()
		e.start(pos)
		call_deferred("add_child", e)

func _startscene() -> void:
	$Player.reset($SpawnPointC.position, true)
	$Bot.start($SpawnPointB.position, "start")
	await get_tree().create_timer(5).timeout
	start()
