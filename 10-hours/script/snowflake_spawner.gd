extends Node2D

@export var snowflake_scene: PackedScene
@export var spawn_interval: float = 1.5
@export var fall_height: float = 350.0
@export var spawn_area_min: Vector2 = Vector2(50, 50)
@export var spawn_area_max: Vector2 = Vector2(1100, 600)

func _ready() -> void:
	randomize()
	var timer := Timer.new()
	timer.wait_time = spawn_interval
	timer.autostart = true
	timer.timeout.connect(_spawn_snowflake)
	add_child(timer)

func _spawn_snowflake() -> void:
	if snowflake_scene == null:
		return

	var flake := snowflake_scene.instantiate() as Area2D
	if flake == null:
		return

	var land_pos := Vector2(
		randf_range(spawn_area_min.x, spawn_area_max.x),
		randf_range(spawn_area_min.y, spawn_area_max.y)
	)

	flake.global_position = Vector2(land_pos.x, land_pos.y - fall_height)
	flake.set("target_y", land_pos.y)
	get_tree().current_scene.add_child(flake)
