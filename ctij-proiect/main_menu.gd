extends Control



func _on_play_button_pressed() -> void:
	StateManager.load_game.emit()


func _on_quit_button_pressed() -> void:
	get_tree().quit()
