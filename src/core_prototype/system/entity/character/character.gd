class_name Character
extends CharacterBody3D

@export var camera := Camera3D

@export var height = 2.0 #m

@export var movement_speed = 8.0
@export var sprint_factor = 2.0
@export var jump_force = 10.0
@export var mouse_sensitivity = 0.5
@export var gravity_factor = 2.0



var seated = false # if the character is using something

#var operating_interface = false # if the character is using a 3D-GUI
#var operating_machinery = false # if the character is using a mounted weapon / device

signal use_pressed
signal fire_pressed

func _input(event):
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			%Head.rotation_degrees.x = clamp(%Head.rotation_degrees.x - event.relative.y * mouse_sensitivity, -89, 89)
			rotation_degrees.y -= event.relative.x * mouse_sensitivity
	
	if Input.is_action_just_pressed("use"):
		use_pressed.emit()
		
		
	if Input.is_action_just_pressed("fire"):
		fire_pressed.emit()


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * gravity_factor * delta

	# Handle jump.
	if Input.is_action_pressed("move_jump") and is_on_floor():
		velocity.y = jump_force
	
	if Input.is_action_pressed("move_sprint"):
		movement_speed * sprint_factor
	if Input.is_action_just_released("move_sprint"):
		movement_speed = movement_speed
		
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * movement_speed
			velocity.z = direction.z * movement_speed
		else:
			velocity.x = move_toward(velocity.x, 0, movement_speed)
			velocity.z = move_toward(velocity.z, 0, movement_speed)
	
	# if the character is operating a vehicle then we freeze it in place
	if not seated:
		move_and_slide()
	
	
	
	#elif not is_passenger:
		#move_and_slide()
