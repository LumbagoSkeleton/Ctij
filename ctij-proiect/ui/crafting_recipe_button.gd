extends Button

class_name CraftingRecipeButton

const INTERFACE_ITEM = preload("uid://c383lae06vqyo")
const CRAFTING_RESULT_ARROW = preload("uid://b7x6t8x4emxf3")

var crafting_recipe:CraftingRecipe

@onready var requirement_container: HBoxContainer = $RequirementContainer
@onready var result_container: HBoxContainer = $ResultContainer

func show_visual_recipe():
	for required:Item in crafting_recipe.requires:
		var interface_item:InterfaceItem = INTERFACE_ITEM.instantiate()
		requirement_container.add_child(interface_item)
		interface_item.set_data(required.id, required.item_amount)
	add_pointing_arrow()
	for given:Item in crafting_recipe.gives:
		var interface_item:InterfaceItem = INTERFACE_ITEM.instantiate()
		result_container.add_child(interface_item)
		interface_item.set_data(given.id, given.item_amount)
	if not crafting_recipe.player_has_resources():
		disabled = true

func update_disabled():
	if not crafting_recipe.player_has_resources():
		disabled = true
	else:
		disabled = false

func add_pointing_arrow():
	var rect:TextureRect = TextureRect.new()
	rect.texture = CRAFTING_RESULT_ARROW
	rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH
	result_container.add_child(rect)
