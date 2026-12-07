extends Control

class_name CraftingMenu

const INVENTORY_SLOT = preload("res://ui/inventory_slot.tscn")
const INVENTORY_ITEM = preload("res://ui/inventory_item.tscn")

@onready var inventory = PlayerData.inventory
@onready var inventory_item_grid_container: GridContainer = $BG/HBoxContainer/InventoryListSection/Inventory/InventoryBG/InventoryItemGridContainer

func _ready():
	init_slots()
	inventory.updated.connect(update_from_inventory)
	load_crafting_recipes()

#region INVENTORY
func init_slots():
	for r in range(0,inventory.ROWS): # will change later
		for c in range(0,inventory.COLUMNS):
			var grid_pos = Vector2(c,r)
			add_slot(grid_pos)
			var item_data:Item = PlayerData.inventory.get_item_at_grid_pos(grid_pos)
			if item_data != null: # item in inventory exists at grid_pos - add to slot
				add_item(grid_pos, item_data)
				

func add_slot(grid_pos:Vector2i):
	var slot:InventorySlot = INVENTORY_SLOT.instantiate()
	inventory_item_grid_container.add_child(slot)
	slot.grid_pos = grid_pos
	print_debug("slot " + str(slot.grid_pos) + str(get_slot_position(slot)))

func get_slot_at(grid_pos:Vector2i) -> InventorySlot:
	for slot:InventorySlot in inventory_item_grid_container.get_children():
		if slot.grid_pos == grid_pos:
			return slot
	return null

func clear_item_at(grid_pos:Vector2i):
	var slot:InventorySlot = get_slot_at(grid_pos)
	if slot != null:
		slot.remove_child(slot.inv_item)
		slot.inv_item = null

## Getting the position of a slot in UI space
## the   h a r d     way >:)
func get_slot_position(slot:InventorySlot): 
	var base_position:Vector2 = global_position + Vector2(-148, -48) # harcoded value for top left corner position
	# add to base position based on slot position in inv grid
	# the 4 is for GridContainer child offset
	base_position += Vector2(slot.grid_pos.x * InventorySlot.WIDTH, slot.grid_pos.y * InventorySlot.HEIGHT)
	#print_debug("position for slot with grid_pos " + str(slot.grid_pos) + ": " + str(base_position))
	return base_position

## Gets the closest slot to a certain position in UI space
func get_closest_slot(item_position:Vector2):
	#item_position += Vector2(InventorySlot.WIDTH, InventorySlot.HEIGHT) # approx one tile worth offset
	var closest_slot:InventorySlot = null
	var closest_distance = 9999999 # outrageous num to init min
	#print_debug("position to begin: " +str(item_position))
	for slot:InventorySlot in inventory_item_grid_container.get_children():
		var ui_space_pos = get_slot_position(slot)
		if item_position.distance_to(ui_space_pos) <= closest_distance:
			closest_distance = item_position.distance_to(ui_space_pos)
			closest_slot = slot
			#print_debug("new closest slot " + str(slot.grid_pos) + " with distance " + str(closest_distance))
	return closest_slot

func update_from_inventory(): # subsequent loads - only update already existent slots
	clear() # clears items in inv
	for grid_pos in PlayerData.inventory.items.keys(): # readds every item at their slot
		var item_to_add = PlayerData.inventory.get_item_at_grid_pos(grid_pos)
		add_item(grid_pos, item_to_add)

func add_item(grid_pos:Vector2i, item:Item):
	var slot = get_slot_at(grid_pos)
	if slot != null:
		var inv_item = INVENTORY_ITEM.instantiate()
		slot.add_child(inv_item)
		slot.inv_item = inv_item
		inv_item.set_data(item.id, item.item_amount)
		inv_item.snap_to_slot.connect(func(item_pos):
			# move item in data inventory
			# no need for visual changes those already come from inventory.updated_items
			var slot_to_snap = get_closest_slot(item_pos)
			inventory_move_item(item, slot_to_snap.grid_pos)
			#print_debug(slot_to_snap.grid_pos)
		)

func clear():
	for slot:InventorySlot in inventory_item_grid_container.get_children():
		slot.remove_child(slot.inv_item)
		slot.inv_item = null

func inventory_move_item(item:Item, grid_pos:Vector2i):
	var source_grid_pos = PlayerData.inventory.get_grid_pos_of_item(item)
	if source_grid_pos == null:
		return
	PlayerData.inventory.move_item(grid_pos, item)
#endregion

#region CRAFTING
const CRAFTING_RECIPE_BUTTON = preload("res://ui/crafting_recipe_button.tscn")
@onready var crafting_list_container: VBoxContainer = $BG/HBoxContainer/CraftingListSection/Crafting/CraftingListContainer

func load_crafting_recipes():
	for recipe:CraftingRecipe in CraftingRecipeManager.recipes:
		print_debug("RECIPE: [requires]: " + str(recipe.requires) + "; [gives]: " + str(recipe.gives))
		var recipe_button:CraftingRecipeButton = CRAFTING_RECIPE_BUTTON.instantiate()
		crafting_list_container.add_child(recipe_button)
		recipe_button.crafting_recipe = recipe
		# remove any prior garbage connections
		for connection in recipe_button.pressed.get_connections():
			recipe_button.pressed.disconnect(connection["callable"])
		recipe_button.show_visual_recipe()
		recipe_button.pressed.connect(func(): recipe.craft(); refresh_availability())

func refresh_availability():
	for recipe_button:CraftingRecipeButton in crafting_list_container.get_children():
		recipe_button.update_disabled()
#endregion
