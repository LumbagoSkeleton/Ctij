# Global script with generally useful player data

extends Node

const ITEM_REGISTRY = preload("res://resources/registries/item_registry.tres")

@onready var inventory:Inventory = Inventory.new()

### TO MOVE THESE TO NEW STATE MANAGER
enum State { IDLE, IN_MENU, MAIN_MENU }
var state:State = State.MAIN_MENU:
	set(new):
		state = new
		state_updated.emit()
signal state_updated
signal load_game

func _ready():
	populate_inventory()

func populate_inventory(): # temp function to test inventory mechanics
	inventory.set_size(4,6)
	#print_debug(ITEM_REGISTRY.get_indexed_properties())
	# Crafting testing
	var pos_1 = Vector2(0,0)
	var nettle = Item.new()
	nettle.init(0,4)
	var pos_2 = Vector2(0,1)
	var water = Item.new()
	water.init(2,1)
	var pos_3 = Vector2(1,0)
	var scrap = Item.new()
	scrap.init(4,14)
	inventory.add_item(pos_1,nettle)
	inventory.add_item(pos_2,water)
	inventory.add_item(pos_3,scrap)
	for i in range(0, randi_range(1,5)):
		var item = Item.new()
		var id = randi_range(0,4)
		var entries= ITEM_REGISTRY.filter(&"id", id)
		var entry:ItemEntry = ITEM_REGISTRY.load_entry(entries[0])
		#print_debug("entry: " + str(entry.id) + " " + str(entry.max_amount) + " " + str(entry.sprite.resource_path))
		var max_amount = entry.max_amount
		var amount
		if max_amount == -1:
			amount = -1
		else:
			amount = randi_range(1, max_amount)
		item.init(id, amount)
		var grid_pos = Vector2(randi_range(0,inventory.COLUMNS-1),randi_range(0,inventory.ROWS-1))
		inventory.add_item(grid_pos,item)
