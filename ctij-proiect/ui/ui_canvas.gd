extends Control

class_name UICanvas

var current_station_menu
var current_inventory_menu
var pause_menu

const PLAYER_INVENTORY = preload("res://ui/player_inventory.tscn")
const CHEST_UI = preload("res://ui/chest_ui.tscn")
const CRAFTING_MENU = preload("res://ui/crafting_menu.tscn")
const DUNGEON_SELECT = preload("res://ui/dungeon_select.tscn")
const PAUSE_MENU = preload("uid://cwk57tswjddf6")

func open_station_menu(menu_template, station:Station = null):
	if current_station_menu == null and current_inventory_menu == null: # dont overlap menus
		if StateManager.state != StateManager.State.IN_MENU:
			current_station_menu = menu_template.instantiate()
			add_child(current_station_menu)
			if station is Chest: # assign opened chest to menu
				current_station_menu.set_chest(station)
				current_station_menu.init_slots()
			StateManager.state = StateManager.State.IN_MENU

func close_station_menu():
	if current_station_menu != null:
		current_station_menu.queue_free()
		StateManager.state = StateManager.State.IDLE

func open_inventory():
	if current_station_menu == null and current_inventory_menu == null: # dont overlap menus
		if StateManager.state != StateManager.State.IN_MENU:
			current_inventory_menu = PLAYER_INVENTORY.instantiate()
			add_child(current_inventory_menu)
			StateManager.state = StateManager.State.IN_MENU

func close_inventory():
	if current_inventory_menu != null:
		current_inventory_menu.queue_free()
		StateManager.state = StateManager.State.IDLE

func open_pause_menu():
	if pause_menu == null:
		pause_menu = PAUSE_MENU.instantiate()
		add_child(pause_menu)
		StateManager.state = StateManager.State.IN_MENU

func close_pause_menu():
	if pause_menu != null:
		pause_menu.queue_free()
		StateManager.state = StateManager.State.IDLE
