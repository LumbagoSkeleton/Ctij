extends Control


func _on_resume_pressed() -> void:
	PlayerData.state = PlayerData.State.IDLE
	queue_free()




func _on_back_to_main_pressed() -> void:
	PlayerData.state = PlayerData.State.MAIN_MENU
	queue_free()
