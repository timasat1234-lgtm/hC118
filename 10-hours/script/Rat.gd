extends CharacterBody2D

@export var speed: float = 100.0
@export var hp: int = 100
@export var attack_damage: int = 50
@export var attack_interval: float = 1.0
@export var touch_radius: float = 55.0

@export var kills_to_spawn_king: int = 15
@export var king_spawn_pos: Vector2 = Vector2(576, 150)

static var rat_kills: int = 0
static var king_spawned: bool = false

var anim: AnimatedSprite2D = null
var attack_timer: Timer = null
var touch_area: Area2D = null
var hit_sound: Node = null
var death_sound: Node = null

var target_tree: Node = null
var is_attacking: bool = false
var _is_dying: bool = false

func _ready() -> void:
	anim = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	touch_area = get_node_or_null("TreeTouchArea") as Area2D
	hit_sound = get_node_or_null("HitSound")
	death_sound = get_node_or_null("DeathSound")

	if get_tree().current_scene != null:
		target_tree = get_tree().current_scene.find_child("Tree", true, false)

	attack_timer = get_node_or_null("AttackTimer") as Timer
	if attack_timer == null:
		attack_timer = Timer.new()
		attack_timer.name = "AttackTimer"
		attack_timer.one_shot = false
		add_child(attack_timer)

	attack_timer.wait_time = attack_interval
	attack_timer.autostart = false
	attack_timer.stop()

	if not attack_timer.timeout.is_connected(_on_attack_timer_timeout):
		attack_timer.timeout.connect(_on_attack_timer_timeout)

func _physics_process(_delta: float) -> void:
	if _is_dying:
		return

	if target_tree == null or not is_instance_valid(target_tree):
		velocity = Vector2.ZERO
		stop_attack()
		if anim:
			anim.stop()
		return

	var tree_pos: Vector2 = global_position
	if target_tree is Node2D:
		tree_pos = (target_tree as Node2D).global_position

	var to_tree: Vector2 = tree_pos - global_position
	var touching: bool = _is_touching_tree(tree_pos)

	if not touching:
		stop_attack()
		if to_tree.length() > 2.0:
			velocity = to_tree.normalized() * speed
		else:
			velocity = Vector2.ZERO
		move_and_slide()
		update_animation(velocity if velocity.length_squared() > 0.01 else to_tree)
	else:
		velocity = Vector2.ZERO
		move_and_slide()
		update_animation(to_tree)
		start_attack()

func _is_touching_tree(tree_pos: Vector2) -> bool:
	if target_tree == null or not is_instance_valid(target_tree):
		return false

	if touch_area != null:
		for body in touch_area.get_overlapping_bodies():
			if _matches_tree(body):
				return true
		for area in touch_area.get_overlapping_areas():
			if _matches_tree(area):
				return true

	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		if _matches_tree(col.get_collider() as Node):
			return true

	return global_position.distance_to(tree_pos) <= touch_radius

func _matches_tree(node: Node) -> bool:
	if node == null or target_tree == null:
		return false
	return node == target_tree or target_tree.is_ancestor_of(node)

func start_attack() -> void:
	if _is_dying:
		return
	if not is_attacking:
		is_attacking = true
		if attack_timer and attack_timer.is_stopped():
			attack_timer.start()

func stop_attack() -> void:
	is_attacking = false
	if attack_timer:
		attack_timer.stop()

func _on_attack_timer_timeout() -> void:
	if _is_dying:
		return

	var tree_pos: Vector2 = global_position
	if target_tree is Node2D:
		tree_pos = (target_tree as Node2D).global_position

	print("УДАР! Дист до ёлки: ", global_position.distance_to(tree_pos))

	if not _is_touching_tree(tree_pos):
		stop_attack()
		return

	if target_tree != null and is_instance_valid(target_tree):
		if target_tree.has_method("take_damage"):
			target_tree.take_damage(attack_damage)
		else:
			print("ОШИБКА: у узла Tree нет метода take_damage()!")

func take_damage(amount: int) -> void:
	if _is_dying or hp <= 0:
		return

	hp -= amount
	print("Мышь получила урон: ", amount, ", осталось HP: ", hp)

	if hp <= 0:
		_die()
	else:
		_play_sound(hit_sound)

func _die() -> void:
	_is_dying = true
	stop_attack()
	velocity = Vector2.ZERO
	set_physics_process(false)

	var col_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col_shape != null:
		col_shape.set_deferred("disabled", true)

	if touch_area != null:
		touch_area.set_deferred("monitoring", false)
		touch_area.set_deferred("monitorable", false)

	if anim != null:
		anim.visible = false

	rat_kills += 1
	print("Убито мышей: ", rat_kills, "/", kills_to_spawn_king)

	if rat_kills >= kills_to_spawn_king and not king_spawned and get_tree().current_scene != null:
		king_spawned = true
		var king := get_tree().current_scene.find_child("King", true, false)
		if king != null and king.has_method("spawn_boss"):
			king.spawn_boss(king_spawn_pos)
		elif king != null and king is Node2D:
			(king as Node2D).global_position = king_spawn_pos
			king.visible = true
			king.set_physics_process(true)

	if death_sound != null and death_sound.get("stream") != null and death_sound.has_method("play"):
		death_sound.call("play")
		if death_sound.has_signal("finished"):
			await death_sound.finished

	queue_free()

func _play_sound(player: Node) -> void:
	if player != null and player.get("stream") != null and player.has_method("play"):
		player.set("pitch_scale", randf_range(0.95, 1.05))
		player.call("play")

func update_animation(dir: Vector2) -> void:
	if anim == null:
		return
	if abs(dir.y) > abs(dir.x):
		anim.flip_h = false
		if dir.y < 0:
			play_anim("Up")
		else:
			play_anim("Down")
	else:
		anim.flip_h = dir.x < 0
		play_anim("Front")

func play_anim(anim_name: String) -> void:
	if anim.sprite_frames and anim.sprite_frames.has_animation(anim_name):
		if anim.animation != anim_name or not anim.is_playing():
			anim.play(anim_name)
