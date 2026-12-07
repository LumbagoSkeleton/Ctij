extends Node

enum State { IDLE, IN_MENU, MAIN_MENU }
var state:State = State.MAIN_MENU:
	set(new):
		state = new
		state_updated.emit()
signal state_updated
signal load_game
