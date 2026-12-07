extends Control


func _on_resume_pressed() -> void:
	StateManager.state = StateManager.State.IDLE
	queue_free()




func _on_back_to_main_pressed() -> void:
	StateManager.state = StateManager.State.MAIN_MENU
	queue_free()
