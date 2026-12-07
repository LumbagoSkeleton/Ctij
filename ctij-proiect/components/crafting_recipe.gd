extends Node

class_name CraftingRecipe

var requires:Array[Item]
var gives:Array[Item]


func craft():
	if player_has_resources():
		for recipe_item in requires:
			fulfill_required_item(recipe_item)
		for given_item in gives:
			var valid_slot_search = get_first_valid_slot(given_item)
			if valid_slot_search["operation"] == 1: # simple add to empty slot
				PlayerData.inventory.add_item(valid_slot_search["position"], given_item)
			if valid_slot_search["operation"] == 2:
				var max_amount = ItemRegistryGlobal.get_item_by_id(valid_slot_search["stacked_item"].id).max_amount
				var overflow = valid_slot_search["stacked_item"].item_amount + given_item.item_amount - max_amount
				if overflow > 0: # more than can fit in one stack - max out ine stack and add a new item with the overflow amount
					var first_empty_slot = PlayerData.inventory.get_first_empty_slot()
					valid_slot_search["stacked_item"].item_amount = max_amount
					PlayerData.inventory.update_item(valid_slot_search["position"], valid_slot_search["stacked_item"])
					var new_item = Item.new()
					new_item.init(valid_slot_search["stacked_item"].id, overflow)
					PlayerData.inventory.add_item(first_empty_slot, new_item)
				else:
					valid_slot_search["stacked_item"].item_amount += given_item.item_amount
					PlayerData.inventory.update_item(valid_slot_search["position"], valid_slot_search["stacked_item"])

# handles the entire recipe requirement logic for one item
# including edge cases such as item amount being separated in smaller stacks
func fulfill_required_item(item:Item):
	var requirement = item.item_amount
	if not item.is_stackable:
		var player_item_dict = get_first_required_item(item)
		if player_item_dict != null: # theoretically it shouldnt be
			PlayerData.inventory.remove_item(player_item_dict["inv_position"])
	else: # whole logic train since it has to pull from multiple item stacks
		while requirement > 0:
			var player_item_dict = get_first_required_item(item)
			if player_item_dict != null: # theoretically it shouldnt be
				if player_item_dict["inv_item"].item_amount < requirement:
					requirement -= player_item_dict["inv_item"].item_amount
					PlayerData.inventory.remove_item(player_item_dict["inv_position"])
				else:
					player_item_dict["inv_item"].item_amount -= requirement
					requirement = 0
					PlayerData.inventory.update_item(player_item_dict["inv_position"], player_item_dict["inv_item"])

func get_first_required_item(item):
	for player_item:Item in PlayerData.inventory.items.values():
		if player_item.id == item.id:
			var grid_pos = PlayerData.inventory.get_grid_pos_of_item(player_item)
			return {"inv_position": grid_pos, "inv_item": player_item}
	return null

func get_first_valid_slot(item:Item):
	var code
	var first_empty_pos
	for r in range(0, PlayerData.inventory.ROWS):
		for c in range(0,PlayerData.inventory.COLUMNS):
			# checks for first free/stackable slot in inventory 
			var grid_pos = Vector2i(c,r)
			var item_at_grid_pos:Item = PlayerData.inventory.get_item_at_grid_pos(grid_pos)
			if item_at_grid_pos == null:
				if first_empty_pos == null:
					first_empty_pos = grid_pos # saves empty slot in case there are no stacking options
			elif item_at_grid_pos.id == item.id and item.is_stackable:
				code = {"position": grid_pos, "operation": 2, "stacked_item": item_at_grid_pos} # code 2 - stack item to occupied stackable slot
				print_debug(code)
				return code
	if first_empty_pos != null: # did not stack but can still place in empty slot
		code = {"position": first_empty_pos, "operation": 1} # code 1 - add item to empty slot
		print_debug(code)
		return code 
	code = {"position": null, "operation": -1} # no valid position found
	print_debug(code)
	return code

func player_has_resources() -> bool: # checks each item in inventory
	for recipe_item in requires:
		var found = false
		var required_quantity = recipe_item.item_amount
		var current_quantity = 0
		for player_item:Item in PlayerData.inventory.items.values():
			if (player_item.id == recipe_item.id):
				current_quantity += player_item.item_amount
				if current_quantity >= required_quantity:
					found = true
		if not found:
			return false
	return true
