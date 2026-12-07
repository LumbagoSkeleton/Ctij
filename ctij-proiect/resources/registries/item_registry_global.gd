# For convenience

extends Node

const ITEM_REGISTRY = preload("uid://c0feiqx4dv1fe")

func get_item_by_id(id:int):
	return ITEM_REGISTRY.load_entry(ITEM_REGISTRY.filter(&"id", id)[0])
