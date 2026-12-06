extends Area2D

@export var speed: float = 1000.0
@export var damage: int = 100

var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func set_direction(new_direction: Vector2) -> void:
	if new_direction.length_squared() > 0.0:
		direction = new_direction.normalized()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body == self or body.name == "Player" or body.name == "Tree":
		return

	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
