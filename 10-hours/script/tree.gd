extends StaticBody2D

@export var max_hp: int = 6500
var hp: int
var is_broken: bool = false

@onready var health_bar: ProgressBar = $ProgressBar

func _ready() -> void:
	hp = max_hp
	is_broken = false
	if health_bar:
		health_bar.max_value = max_hp
		health_bar.value = hp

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

func take_damage(amount: int) -> void:
	if is_broken:
		return

	hp -= amount
	if health_bar:
		health_bar.value = max(hp, 0)

	if hp <= 0:
		is_broken = true
		var host := _find_host_with_method("show_lose")
		if host != null:
			host.call("show_lose")
		queue_free()
