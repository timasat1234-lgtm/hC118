extends Control

func _ready() -> void:
	get_tree().paused = false

	var play_btn := _find_button(["PlayButton", "ИГРАТЬ", "играть"])
	if play_btn != null and not play_btn.pressed.is_connected(_on_play_pressed):
		play_btn.pressed.connect(_on_play_pressed)
	else:
		push_warning("Кнопка играть не найдена!")

	var quit_btn := _find_button(["QuitButton", "ВЫЙТИ", "выход"])
	if quit_btn != null and not quit_btn.pressed.is_connected(_on_quit_pressed):
		quit_btn.pressed.connect(_on_quit_pressed)
	else:
		push_warning("Кнопка выход не найдена!")

func _find_button(names: Array[String]) -> BaseButton:
	for n in names:
		var found := find_child(n, true, false) as BaseButton
		if found != null:
			return found
	return null

func _on_play_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scene/world.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
