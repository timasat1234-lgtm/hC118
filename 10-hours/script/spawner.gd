extends Node2D

@export var enemy_scene: PackedScene
@export var min_spawn_delay: float = 2.5
@export var max_spawn_delay: float = 7.5
@export var max_enemies: int = 8
@export var spawn_radius: float = 1000

var spawn_timer: Timer = null
var target_tree: Node2D = null
var is_game_over: bool = false

func _ready() -> void:
	randomize()
	get_tree().paused = false
	is_game_over = false

	var root := _get_scene_root()
	if root != null:
		target_tree = root.find_child("Tree", true, false) as Node2D
		var screen := root.find_child("EndScreen", true, false) as CanvasItem
		if screen != null:
			screen.visible = false

	spawn_timer = get_node_or_null("SpawnTimer") as Timer
	if spawn_timer == null:
		spawn_timer = Timer.new()
		spawn_timer.name = "SpawnTimer"
		spawn_timer.one_shot = true
		add_child(spawn_timer)

	if not spawn_timer.timeout.is_connected(_on_spawn_timer_timeout):
		spawn_timer.timeout.connect(_on_spawn_timer_timeout)

	_schedule_next_spawn()

func _get_scene_root() -> Node:
	if get_tree().current_scene != null:
		return get_tree().current_scene
	return get_tree().root

func _schedule_next_spawn() -> void:
	if spawn_timer == null or is_game_over:
		return
	spawn_timer.wait_time = randf_range(min_spawn_delay, max_spawn_delay)
	spawn_timer.start()

func _on_spawn_timer_timeout() -> void:
	_try_spawn_enemy()
	_schedule_next_spawn()

func _try_spawn_enemy() -> void:
	if is_game_over:
		return
	if enemy_scene == null:
		push_warning("Spawner: не назначен enemy_scene в Inspector!")
		return

	var current_count := get_tree().get_nodes_in_group("enemies").size()
	if current_count >= max_enemies:
		return

	var center_pos: Vector2 = global_position
	if target_tree != null and is_instance_valid(target_tree):
		center_pos = target_tree.global_position

	var angle: float = randf_range(0.0, TAU)
	var offset: Vector2 = Vector2(cos(angle), sin(angle)) * spawn_radius
	var spawn_pos: Vector2 = center_pos + offset

	var enemy := enemy_scene.instantiate()
	if enemy is Node2D:
		enemy.global_position = spawn_pos
	if enemy is Node:
		enemy.add_to_group("enemies")

	var parent_node := _get_scene_root()
	parent_node.add_child(enemy)
	print("Заспавнен враг: ", enemy.name, " в позиции ", spawn_pos)

func show_win() -> void:
	if is_game_over:
		return
	is_game_over = true
	_open_end_screen("ПОБЕДА!")

func show_lose() -> void:
	if is_game_over:
		return
	is_game_over = true
	_open_end_screen("ПРОИГРЫШ")

func _open_end_screen(text: String) -> void:
	var root := _get_scene_root()
	if root == null:
		return

	var screen := root.find_child("EndScreen", true, false) as CanvasItem
	var label := root.find_child("ResultLabel", true, false) as Label
	var btn := root.find_child("RestartButton", true, false) as BaseButton

	if label != null:
		label.text = text

	if btn != null and not btn.pressed.is_connected(_on_restart_pressed):
		btn.pressed.connect(_on_restart_pressed)

	if screen != null:
		screen.visible = true

	get_tree().paused = true

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
