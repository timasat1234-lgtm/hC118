extends Area2D

@export var fall_speed: float = 120.0
@export var snow_amount: int = 1
@export var ground_lifetime: float = 3.0

var has_landed: bool = false

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	if not has_landed:
		position.y += fall_speed * delta

func _on_area_entered(area: Area2D) -> void:
	if area.name == "SnowStopZone" and not has_landed:
		has_landed = true
		if ground_lifetime > 0.0:
			get_tree().create_timer(ground_lifetime).timeout.connect(queue_free)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("add_snow"):
		body.add_snow(snow_amount)
		queue_free()
