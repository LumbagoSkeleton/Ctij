extends CharacterBody2D

class_name Player

@export var speed = 80
@onready var sprite_2d: AnimatedSprite2D = $Sprite2D
@onready var ui_canvas: UICanvas = $UICanvas
@onready var station_detecter: Area2D = $StationDetecter

var movement_direction_var = ""
var inputDirection:Vector2 = Vector2.ZERO # no input
var is_idle = true
var is_left_mouse_pressed = false
var is_left_mouse_held_down = false
var player_sword : Sword
var sword_position

var closest_station:Station

func _ready() -> void:
	if speed == null:
		speed = 150
	sprite_2d.play("idle_down")
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == 1 and event.is_pressed():
			is_left_mouse_pressed= true
		elif event.button_index == 1 and not event.is_pressed():
			is_left_mouse_pressed = false
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.is_pressed():
			print_debug(get_global_mouse_position())
				
	#maybe move all the inputs here later
	
	if event is InputEventKey:
		if event.is_action_pressed("Open inventory"):
			if StateManager.state == StateManager.State.IDLE:
				ui_canvas.open_inventory()
			else:
				ui_canvas.close_inventory()
		elif event.is_action_pressed("Use station"):
			if closest_station != null:
				if closest_station is Workbench:
					if StateManager.state == StateManager.State.IDLE:
						ui_canvas.open_station_menu(ui_canvas.CRAFTING_MENU)
					else:
						ui_canvas.close_station_menu()
				elif closest_station is Chest:
					if StateManager.state == StateManager.State.IDLE:
						ui_canvas.open_station_menu(ui_canvas.CHEST_UI, closest_station)
					else:
						ui_canvas.close_station_menu()
						StateManager.state = StateManager.State.IDLE
				elif closest_station is HomeDoor:
					if StateManager.state == StateManager.State.IDLE:
						ui_canvas.open_station_menu(ui_canvas.DUNGEON_SELECT)
					else:
						ui_canvas.close_station_menu()
						StateManager.state = StateManager.State.IDLE
		elif event.is_action_pressed("pause"):
			if StateManager.state == StateManager.State.IDLE:
				ui_canvas.open_pause_menu()
			else:
				ui_canvas.close_pause_menu()

func _process(delta: float) -> void:
	if is_left_mouse_pressed:
		_is_left_mouse_held_down()
	

func _is_left_mouse_held_down():
	is_left_mouse_held_down = false
	if not is_left_mouse_pressed:
		is_left_mouse_held_down = false
		return 	
	await get_tree().create_timer(0.5).timeout
	if not is_left_mouse_pressed:
		is_left_mouse_held_down = false
		return 
		
	is_left_mouse_held_down = true


func player_movement():
	inputDirection=Input.get_vector("Move Left","Move Right","Move Up","Move Down")
	if StateManager.state == StateManager.State.IDLE:
		velocity=inputDirection*speed
	else:
		velocity=Vector2.ZERO
	
	if inputDirection:
		is_idle = false

func play_anim(anim_name:String):
	if sprite_2d.animation != anim_name:
		sprite_2d.play(anim_name)

func movement_direction():
	
	# add a default state for when no direction is pressed
	if Input.is_action_pressed("Move Right"):
		
		movement_direction_var = "right"
		play_anim("walk_side")
		sprite_2d.flip_h = false
			
	elif Input.is_action_pressed("Move Left"):
		
		movement_direction_var = "left"
		play_anim("walk_side")
		sprite_2d.flip_h = true
		
	elif Input.is_action_pressed("Move Down"):
		movement_direction_var = "down"
		play_anim("walk_down")
		sprite_2d.flip_h = false
		
	elif Input.is_action_pressed("Move Up"):
		movement_direction_var = "up"
		play_anim("walk_up")
		sprite_2d.flip_h = false

func play_idle_anim():
	if not is_idle:
		is_idle = true
		sprite_2d.stop()
		match movement_direction_var:
			"up":
				play_anim("idle_up")
				sprite_2d.flip_h = false
			"down":
				play_anim("idle_down")
				sprite_2d.flip_h = false
			"left":
				play_anim("idle_side")
				sprite_2d.flip_h = true
			"right":
				play_anim("idle_side")
				sprite_2d.flip_h = false

func move_sword():
	### make it so player moves with the sword, eg sword is facing 
	### left so is the player
	
	var mouse_position: Vector2 = get_viewport().get_mouse_position()
	var viewport_size = get_viewport().get_visible_rect().size
	var viewport_center = viewport_size / 2
	var relative_mouse_position = viewport_center - mouse_position
	
	if relative_mouse_position.y < -abs(relative_mouse_position.x):
		
		$Sword.position.x = 0
		$Sword.position.y = 24
		$Sword/SwordSprite2D.rotation_degrees = 180
		# mouse is in bottom wedge of the screen
	elif  relative_mouse_position.y > abs(relative_mouse_position.x):
		$Sword.position.x = 0
		$Sword.position.y = -18
		$Sword/SwordSprite2D.rotation_degrees = 0
		# mouse is in top wedge of the screen
	elif relative_mouse_position.x < 0:
		$Sword.position.x = 18
		$Sword.position.y = 0
		$Sword/SwordSprite2D.rotation_degrees = 90
		# mouse is in right wedge of the screen
	else:
		$Sword.position.x = -18
		$Sword.position.y = 0
		$Sword/SwordSprite2D.rotation_degrees = -90
		# mouse is in left wedge of the screen

func _physics_process(delta: float) -> void:
	player_movement()
	move_sword()
	move_and_slide()
	movement_direction()
	if inputDirection == Vector2.ZERO:
		play_idle_anim()
	z_index = round(position.y / 24)
	if position.y < 0:
		z_index += 1


func _on_station_detecter_area_entered(area: Area2D) -> void:
	var body = area.get_parent()
	print_debug(body)
	if body is Station:
		if closest_station == null:
			closest_station = body
		elif body.position.distance_to(position) < closest_station.position.distance_to(position):
			closest_station = body


func _on_station_detecter_area_exited(area: Area2D) -> void:
	var body = area.get_parent()
	if closest_station == body:
		closest_station = null # will change this later it has more than a few potential bugs
