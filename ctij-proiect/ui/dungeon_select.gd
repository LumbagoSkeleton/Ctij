extends Control

@onready var dungeon_list_container: VBoxContainer = $BG/HBoxContainer/DungeonList2/DungeonListContainer

func _ready():
	load_dungeons()

func load_dungeons():
	for dungeon in DungeonManager.dungeons:
		var button = Button.new()
		dungeon_list_container.add_child(button)
		button.text = dungeon.instantiate().name # will change to better system
		button.pressed.connect(func(): 
			DungeonManager.prepare_dungeon.emit(dungeon)
			PlayerData.state = PlayerData.State.IDLE
			queue_free())
