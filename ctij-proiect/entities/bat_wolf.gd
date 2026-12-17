extends CharacterBody2D

class_name BatWolf


#region MOVEMENT LOGIC
@onready var direction_change_timer: Timer = $Timers/DirectionChangeTimer

var base_move_direction:Vector2 = Vector2.RIGHT
var movement_rotation_current = 0
var movement_rotation_target = randf_range(0,360)
var move_speed = 100

func _physics_process(delta: float) -> void:
	var movement_rotation_timer = (3 - direction_change_timer.time_left)
	movement_rotation_current += (movement_rotation_target - movement_rotation_current) * delta
	var current_direction = base_move_direction.rotated(deg_to_rad(movement_rotation_current))
	position += current_direction * move_speed * delta
	set_anim_direction(calc_vector_for_anim_direction(movement_rotation_current))
	move_and_slide()

func _on_direction_change_timer_timeout() -> void:
	movement_rotation_target = randf_range(0,360)

#endregion
#region ANIMATION LOGIC

@onready var head_sprite: AnimatedSprite2D = $HeadSprite
@onready var body_sprite: AnimatedSprite2D = $BodySprite

const idle_speed_multiplier = 1
const aggro_speed_multiplier = 1.5

var current_anim_speed = idle_speed_multiplier

## Calculates the vector for the animation players based on the move rotation
## divided into 4 quadrants each split along the center by one of the two axes.
## Note: the direction vector for up-down movement returns reversed results to match with Godot's y-axis pointing downwards.
func calc_vector_for_anim_direction(given_rotation:float):
	if (given_rotation > 315) or (given_rotation < 45):
		return Vector2.RIGHT
	elif (given_rotation >= 45) and (given_rotation < 135):
		return Vector2.UP
	elif (given_rotation >= 135) and (given_rotation < 225):
		return Vector2.LEFT
	elif (given_rotation >= 225) and (given_rotation < 315):
		return Vector2.DOWN
	return Vector2.ZERO

func set_anim_direction(direction:Vector2i):
	if direction.y == -1: # down
		head_sprite.play("idle_down", current_anim_speed)
		body_sprite.play("idle_down", current_anim_speed)
		body_sprite.z_index = 0
		head_sprite.flip_h = false
		body_sprite.flip_h = false
	elif direction.y == 1:
		head_sprite.play("idle_up", current_anim_speed)
		body_sprite.play("idle_up", current_anim_speed)
		body_sprite.z_index = 2
		head_sprite.flip_h = false
		body_sprite.flip_h = false
	else:
		if direction.x == -1:
			head_sprite.play("idle_side", current_anim_speed)
			body_sprite.play("idle_side", current_anim_speed)
			body_sprite.z_index = 2
			head_sprite.flip_h = false
			body_sprite.flip_h = false
		elif direction.x == 1:
			head_sprite.play("idle_side", current_anim_speed)
			body_sprite.play("idle_side", current_anim_speed)
			body_sprite.z_index = 2
			head_sprite.flip_h = true
			body_sprite.flip_h = true
#endregion
