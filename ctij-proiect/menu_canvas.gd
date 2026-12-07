extends Control

class_name MenuCanvas

const MAIN_MENU = preload("uid://dij0tmi5wlebf")


func load_main_menu():
	var main_menu = MAIN_MENU.instantiate()
	add_child(main_menu)

func focus(is_focused:bool):
	if is_focused:
		mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

func clear():
	for child in get_children():
		remove_child(child)

func _ready() -> void:
	pass
