## Base class for slugger-type enemies. Most sluggers will behave the same way, with slight differences

extends Enemy

class_name Slugger

enum State {IDLE, WALKING, AGGRO}
var state:State:
	set(value):
		state = value
		match state:
			State.IDLE:
				speed_multiplier = 1
			State.WALKING:
				speed_multiplier = 1
			State.AGGRO:
				speed_multiplier = 1.5
var base_direction:Vector2 = Vector2.RIGHT
var dir_rotation:float # the rotation (degrees) to be applied to the base direction when moving

var speed_multiplier:float = 1 # idle
var sprite:AnimatedSprite2D

var idle_switch_timer:Timer

func _ready():
	sprite = $AnimatedSprite2D
	idle_switch_timer = Timer.new()
	idle_switch_timer.wait_time = 3
	idle_switch_timer.timeout.connect(func(): print_debug("BRUH"))
	add_child(idle_switch_timer)
	idle_switch_timer.start()

func _physics_process(delta: float) -> void:
	pass

func set_anim():
	var anim_name:String = ""
	match state:
		State.IDLE:
			anim_name = "idle_"
		State.WALKING:
			anim_name = "walk_"
	if (dir_rotation > 315) or (dir_rotation < 45):
		anim_name += "side"
		sprite.flip_h = false
	elif (dir_rotation >= 45) and (dir_rotation < 135):
		anim_name += "up"
		sprite.flip_h = false
	elif (dir_rotation >= 135) and (dir_rotation < 225):
		anim_name += "side"
		sprite.flip_h = true
	elif (dir_rotation >= 225) and (dir_rotation < 315):
		anim_name += "down"
		sprite.flip_h = false
	sprite.play(anim_name, speed_multiplier)
