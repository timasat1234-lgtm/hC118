extends CharacterBody2D

enum {
	DOWN,
	UP,
	LEFT,
	RIGHT
}

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var shoot_sound: AudioStreamPlayer2D = $ShootSound

@export var snowball_scene: PackedScene
@export var snowball_offset: Vector2 = Vector2(30, 90)
@export var start_snow: int = 5

var speed: float = 100.0
var idle_dir: int = DOWN
var snow_count: int = 0
var snow_label: Label = null

func _ready() -> void:
	snow_count = start_snow
	if get_tree().current_scene != null:
		snow_label = get_tree().current_scene.find_child("SnowLabel", true, false) as Label
	_update_snow_ui()

func _physics_process(_delta: float) -> void:
	run()
	
	if Input.is_action_pressed("up"):
		up_move()
	elif Input.is_action_pressed("down"):
		down_move()
	elif Input.is_action_pressed("left"):
		left_move()
	elif Input.is_action_pressed("right"):
		right_move()
	else:
		idle()
		
	move_and_slide()

func run() -> void:
	if Input.is_action_pressed("run"):
		speed = 200.0
	else:
		speed = 100.0

func up_move() -> void:
	anim.flip_h = false
	anim.play("Up")
	velocity.x = 0.0
	velocity.y = -speed
	idle_dir = UP

func down_move() -> void:
	anim.flip_h = false
	anim.play("Down")
	velocity.x = 0.0
	velocity.y = speed
	idle_dir = DOWN

func left_move() -> void:
	anim.flip_h = true
	anim.play("Front")
	velocity.x = -speed
	velocity.y = 0.0
	idle_dir = LEFT

func right_move() -> void:
	anim.flip_h = false
	anim.play("Front")
	velocity.x = speed
	velocity.y = 0.0
	idle_dir = RIGHT

func idle() -> void:
	velocity.x = 0.0
	velocity.y = 0.0
	match idle_dir:
		DOWN:
			anim.flip_h = false
			anim.play("Idle_Down")
		UP:
			anim.flip_h = false
			anim.play("Idle_Up")
		LEFT:
			anim.flip_h = true
			anim.play("Idle_Front")
		RIGHT:
			anim.flip_h = false
			anim.play("Idle_Front")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		shoot_snowball()

func _play_shoot_sound() -> void:
	if shoot_sound != null and shoot_sound.stream != null:
		shoot_sound.pitch_scale = randf_range(0.95, 1.05)
		shoot_sound.play()

func shoot_snowball() -> void:
	if snow_count <= 0:
		return
	if snowball_scene == null:
		push_warning("Не назначен snowball_scene в Inspector у Player!")
		return

	snow_count -= 1
	_update_snow_ui()
	_play_shoot_sound()

	var snowball = snowball_scene.instantiate()
	var spawn_pos: Vector2 = global_position + snowball_offset
	snowball.global_position = spawn_pos
	snowball.set_direction(get_global_mouse_position() - spawn_pos)
	get_parent().add_child(snowball)

func add_snow(amount: int) -> void:
	snow_count += amount
	_update_snow_ui()

func _update_snow_ui() -> void:
	if snow_label != null:
		snow_label.text = "Снежки: " + str(snow_count)
