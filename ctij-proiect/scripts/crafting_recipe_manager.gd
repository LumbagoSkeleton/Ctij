extends Node

var recipes:Array[CraftingRecipe] = []

## requires: [{"item_id": int, "item_amount": int},...]
## gives: [{"item_id": int, "item_amount": int},...]
func create_recipe(requires:Array[Dictionary], gives:Array[Dictionary]):
	var recipe = CraftingRecipe.new()
	for required_item_data in requires:
		var item = Item.new() 
		item.init(required_item_data["item_id"], required_item_data["item_amount"])
		recipe.requires.append(item)
	for given_item_data in gives:
		var item = Item.new() 
		item.init(given_item_data["item_id"], given_item_data["item_amount"])
		recipe.gives.append(item)
	return recipe

func _ready():
	recipes.append(create_recipe([{"item_id":0,"item_amount":5},{"item_id":2,"item_amount":1}],
									[{"item_id":3,"item_amount":1}]))
	recipes.append(create_recipe([{"item_id":1,"item_amount":-1}],
									[{"item_id":4,"item_amount":4}]))
	recipes.append(create_recipe([{"item_id":4,"item_amount":6}],
									[{"item_id":1,"item_amount":-1}]))
