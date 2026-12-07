extends Node

class_name CraftingRecipe

var requires:Array[Item]
var gives:Array[Item]


func craft():
	if player_has_resources():
		for recipe_item in requires:
			var player_item_dict = get_first_required_item(recipe_item)
			if player_item_dict != null:
				if player_item_dict["inv_item"].item_amount == -1: # unstackable - remove item straight up
					PlayerData.inventory.remove_item(player_item_dict["inv_position"])
				else:
					player_item_dict["inv_item"].item_amount -= recipe_item.item_amount
					PlayerData.inventory.update_item(player_item_dict["inv_position"], player_item_dict["inv_item"])
		for given_item in gives:
			var valid_slot_search = get_first_valid_slot(given_item)
			if valid_slot_search["operation"] == 1:
				PlayerData.inventory.add_item(valid_slot_search["position"], given_item)
			if valid_slot_search["operation"] == 2:
				valid_slot_search["stacked_item"].item_amount += given_item.item_amount
				PlayerData.inventory.update_item(valid_slot_search["position"], valid_slot_search["stacked_item"])

func get_first_required_item(item):
	for player_item:Item in PlayerData.inventory.items.values():
		if player_item.id == item.id:
			var grid_pos = PlayerData.inventory.get_grid_pos_of_item(player_item)
			return {"inv_position": grid_pos, "inv_item": player_item}
	return null

func get_first_valid_slot(item:Item):
	var code
	for r in range(0, PlayerData.inventory.ROWS):
		for c in range(0,PlayerData.inventory.COLUMNS):
			# checks for first free/stackable slot in inventory 
			var grid_pos = Vector2i(c,r)
			var item_at_grid_pos:Item = PlayerData.inventory.get_item_at_grid_pos(grid_pos)
			if item_at_grid_pos == null:
				code = {"position": grid_pos, "operation":1} # code 1 - add item to empty slot
				print_debug(code)
				return code 
			elif item_at_grid_pos.id == item.id and item.item_amount != -1:
				code = {"position": grid_pos, "operation":2, "stacked_item":item_at_grid_pos} # code 2 - stack item to occupied stackable slot
				print_debug(code)
				return code
	code = {"position": null, "operation":-1} # no valid position found
	print_debug(code)
	return code

func player_has_resources() -> bool: # checks each item in inventory
	for recipe_item in requires:
		var found = false
		for player_item:Item in PlayerData.inventory.items.values():
			if (player_item.id == recipe_item.id) and (player_item.item_amount >= recipe_item.item_amount):
				found = true
		if not found:
			return false
	return true
