# Canvas for menu screens separated from gamepay menus


extends Node2D

@onready var current_stage: CurrentStage = $CurrentStage
@onready var menu_canvas: MenuCanvas = $MenuCanvas

var player

func _ready() -> void:
	StateManager.state_updated.connect(func():
		match StateManager.state:
			StateManager.State.MAIN_MENU:
				current_stage.full_clear()
				menu_canvas.load_main_menu()
				menu_canvas.focus(true)
			_:
				pass
		)
	StateManager.load_game.connect(func():
		current_stage.load_stage(current_stage.HOME)
		menu_canvas.focus(false)
		menu_canvas.clear()
		player = current_stage.player
		StateManager.state = StateManager.State.IDLE)
	
	menu_canvas.load_main_menu()
	#player.toggle_inventory.connect(menu_canvas.toggle_inventory)
