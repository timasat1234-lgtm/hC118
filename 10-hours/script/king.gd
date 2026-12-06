extends CharacterBody2D

const RatScript = preload("res://script/Rat.gd")

@export var speed: float = 70.0
@export var max_hp: int = 1000
@export var damage_to_tree: int = 10
@export var attack_cooldown: float = 1.5
@export var stop_distance: float = 55.0

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var collision_shape: CollisionShape2D = get_node_or_null("CollisionShape2D")
@onready var hit_sound: AudioStreamPlayer2D = get_node_or_null("HitSound") as AudioStreamPlayer2D
@onready var death_sound: AudioStreamPlayer2D = get_node_or_null("DeathSound") as AudioStreamPlayer2D

var hp: int = 100
var is_active: bool = false
var attack_timer: float = 0.0
var target: Node2D = null
var _is_dying: bool = false

func _ready() -> void:
	RatScript.rat_kills = 0
	RatScript.king_spawned = false

	hp = max_hp
	if get_tree().current_scene != null:
		target = get_tree().current_scene.find_child("Tree", true, false) as Node2D
	set_active(false)

func set_active(active: bool) -> void:
	is_active = active
	visible = active
	set_physics_process(active)
	if collision_shape != null:
		collision_shape.set_deferred("disabled", not active)

func spawn_boss(spawn_pos: Vector2) -> void:
	_is_dying = false
	global_position = spawn_pos
	hp = max_hp
	set_active(true)

func _physics_process(delta: float) -> void:
	if _is_dying or not visible:
		return

	if not is_active:
		set_active(true)

	if attack_timer > 0.0:
		attack_timer -= delta

	if target != null and is_instance_valid(target):
		var to_target: Vector2 = target.global_position - global_position
		if to_target.length() > stop_distance:
			velocity = to_target.normalized() * speed
			move_and_slide()
			_play_move_anim(velocity)
		else:
			velocity = Vector2.ZERO
			move_and_slide()
			_play_idle_anim()
			if attack_timer <= 0.0 and target.has_method("take_damage"):
				target.take_damage(damage_to_tree)
				attack_timer = attack_cooldown

func take_damage(amount: int) -> void:
	if _is_dying or not visible or hp <= 0:
		return

	if hp <= 0:
		_die()
	elif hit_sound != null and hit_sound.stream != null:
		hit_sound.pitch_scale = randf_range(0.95, 1.05)
		hit_sound.play()

func _die() -> void:
	_is_dying = true
	is_active = false
	velocity = Vector2.ZERO
	set_physics_process(false)

	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)

	print("Король мышей побеждён!")
	var host := _find_host_with_method("show_win")
	if host != null:
		host.call("show_win")

	if death_sound != null and death_sound.stream != null:
		death_sound.play()
		await death_sound.finished

	if anim != null:
		anim.visible = false
	visible = false
	queue_free()

func _play_move_anim(vel: Vector2) -> void:
	if anim == null:
		return
	if abs(vel.y) > abs(vel.x):
		anim.flip_h = false
		if vel.y > 0:
			_play_anim("Down king")
		else:
			_play_anim("Up king")
	else:
		anim.flip_h = vel.x < 0
		_play_anim("Front king")

func _play_idle_anim() -> void:
	if anim == null:
		return
	anim.flip_h = false
	_play_anim("Front king")

func _play_anim(anim_name: String) -> void:
	if anim != null and anim.sprite_frames and anim.sprite_frames.has_animation(anim_name):
		if anim.animation != anim_name or not anim.is_playing():
			anim.play(anim_name)

func _find_host_with_method(method_name: String) -> Node:
	var root := get_tree().current_scene
	if root == null:
		return null
	if root.has_method(method_name):
		return root
	for node in root.find_children("*", "", true, false):
		if node.has_method(method_name):
			return node
	return null
