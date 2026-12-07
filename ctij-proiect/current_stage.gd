extends Node2D

class_name CurrentStage

const HOME = preload("res://stages/home.tscn")
const PLAYER_CHARACTER = preload("res://player/playerCharacter.tscn")

var player

func _ready():
	DungeonManager.prepare_dungeon.connect(func(stage): full_clear(); load_stage(stage))

func clear_stage():
	for child in get_children():
		if child is not Player:
			remove_child(child)

func clear_player():
	player.queue_free()

func full_clear():
	for child in get_children():
		remove_child(child)

func load_stage(stage_template): # loads stage and then adds player as child
	var stage = stage_template.instantiate()
	add_child(stage)
	player = PLAYER_CHARACTER.instantiate()
	add_child(player)
