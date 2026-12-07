extends Node

const TEST = preload("res://stages/test.tscn")

var dungeons = [{"dungeon_name": "Test stage", "dungeon_prefab": TEST, "Dungeon_desc": "Short dungeon strictly for testing"}]

signal prepare_dungeon(dungeon)
