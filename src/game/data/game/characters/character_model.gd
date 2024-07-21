extends Node3D

# HACK This is very quick and dirty, redo this as aproper character component -unfa

#var material: StandardMaterial3D
@export var head: Node3D
@export var character: Node3D
@onready var movement: MovementCharacterComponent = $"../MovementCharacterComponent"
@onready var body_mesh: MeshInstance3D = $Bot01/Skeleton3D/Body
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
var locomotion: AnimationNodeStateMachinePlayback

@onready var multiplayer_component : MultiplayerCharacterComponent = $"../MultiplayerCharacterComponent"

@export var accent_color: Color:
	set(value):
		accent_color = value
		set_accent_color(accent_color)

#@rpc("any_peer", "call_local", "reliable")
func set_accent_color(color: Color) -> void:
	if not body_mesh:
		return
	var material = body_mesh.get_surface_override_material(3)
	material.albedo_color = color
	body_mesh.set_surface_override_material(3, material)


@rpc("any_peer", "unreliable_ordered", "call_local")
func aim_seek_request(value) -> void:
	if multiplayer.get_remote_sender_id() in [ 1, int(str(character.name))]:
		pass
	else:
		return

	animation_tree.set(&"parameters/AimAngle/seek_request", value);

	#if multiplayer.get_unique_id() == 1 and multiplayer.get_remote_sender_id() != 1:
		#aim_seek_request.rpc_id(- int(str(character.name)), value)


@rpc("any_peer", "unreliable_ordered", "call_local")
func locomotion_travel_to(state:StringName) -> void:
	locomotion.travel(state)
	#if multiplayer.get_unique_id() == 1:
		#locomotion_travel_to.rpc_id(- int(str(character.name)), state)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:


	#await get_tree().create_timer(1).timeout
	animation_player.current_animation = &"Stand"

	if character.camera.current:
		animation_tree.set(&"parameters/NoHead/add_amount", 1.0)
		Logger.log("No HEAD")
	else:
		animation_tree.set(&"parameters/NoHead/add_amount", 0.0)
		Logger.log("HEAD")

	locomotion = animation_tree.get("parameters/Locomotion/playback")

	locomotion.travel(&"Stand")

	animation_tree.set(&"parameters/TimeScale/scale", 0)
	animation_tree.set(&"parameters/AddAim/add_amount", 1)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#animation_tree.set(&"parameters/AimAngle/seek_request", 1)
	aim_seek_request(abs((- head.rotation_degrees.x /90.0) + 1))

	if not locomotion:
		return
	match movement.state:
		"standing":
			locomotion_travel_to(&"Stand")

		"walking":
			locomotion_travel_to(&"Walk")

		"running":
			locomotion_travel_to(&"Walk")

		"sliding":
			locomotion_travel_to(&"Stand")

		"falling":
			locomotion_travel_to(&"MidAir")

	if Input.is_action_just_pressed(character.get_action_name(&"jump")):
		locomotion_travel_to(&"Jump")

