extends Node

class_name Item

@export var id:int
@export var item_amount:int = 0
@export var is_stackable:bool
#@export var max_item_amount:int

func init(new_id:int, amount:int) -> void:
	id = new_id
	item_amount = amount 
	var max_amount = ItemRegistryGlobal.get_item_by_id(id).max_amount
	if max_amount == -1:
		is_stackable = false
	else:
		is_stackable = true

func _to_string() -> String:
	return str(id) + " " + str(item_amount)
