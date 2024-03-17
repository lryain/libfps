# Godot default (placeholder) character controller
class_name Character
extends CharacterBody3D

## A character instance can hold various character states
## CLIENT_LOCAL - player's local directly controlled character state - this is your local character
## CLIENT_REMOTE - synchronized to client's local state on the server. Used to read player's desired state - this is what server knows about your local character
## SERVER_LOCAL - network authoritative state on the server. Used as truth to folow by all peers. This is what server _decides_ is your real state
## SERVER_REMOTE - server's authoritative state on a remote peer. This is what other players see your character through

enum CharacterInstanceState {CLIENT_LOCAL, CLIENT_REMOTE, SERVER_LOCAL, SERVER_REMOTE}

# defines what character state is kept in this instance
@export var instance_is_state : int = CharacterInstanceState.CLIENT_LOCAL
var assigned_instance : Character # reference to the client state on the server (so server state can follow client state)

const SPEED = 15.0
const JUMP_VELOCITY = 8.0

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity") * 1

var remote_control_event : ControlEvent


func _enter_tree() -> void:
	if instance_is_state == CharacterInstanceState.SERVER_LOCAL:
		$MultiplayerSynchronizer.queue_free()


func _ready():
	match instance_is_state:
		CharacterInstanceState.SERVER_LOCAL: # authoritative character on the server
			$Label3D.text = name
			$Label3D.modulate = Color.BLUE
			#self.top_level = true
			$MeshInstance3D.material_override = StandardMaterial3D.new()
			$MeshInstance3D.material_override.albedo_color = Color(Color.BLUE, 0.5)

		CharacterInstanceState.CLIENT_LOCAL: # ghost on the server
			$Label3D.text = name
			$Label3D.modulate = Color.GREEN

		CharacterInstanceState.CLIENT_LOCAL:
			$Camera3D.set_current(true)

		CharacterInstanceState.SERVER_REMOTE:
			$Label3D.text = name
			$Label3D.modulate = Color.YELLOW


@rpc("any_peer", "call_remote", "unreliable_ordered")
func update_remote_control_event(data : Dictionary):
	var event = dict_to_inst(data)

	match instance_is_state:
		CharacterInstanceState.CLIENT_REMOTE:
			pass
			var real_char = get_node_or_null("Character")
			if real_char:
				real_char.remote_control_event = event
		CharacterInstanceState.SERVER_LOCAL:
			remote_control_event = event


func move_server_local(delta) -> void:
	if not is_instance_valid(assigned_instance):
		return

	self.position.lerp(assigned_instance.position, delta * 20)
	self.velocity = assigned_instance.velocity
	move_and_slide()


#func move_client_remote(delta: float):
	#if remote_control_event:
		#control_event = remote_control_event
		#

func move_client_local(delta : float):
	var control_event : ControlEvent
	var direction : Vector3

	control_event = ControlEvent.new()
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	control_event.direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		control_event.jump_active = true
	else:
		control_event.jump_active = false

	update_remote_control_event.rpc_id(1,inst_to_dict(control_event))

	#elif is_server:
		#if remote_control_event:
			#control_event = remote_control_event
		#else:
			#return

	## Act upon control event
	if control_event.jump_active:
		velocity.y = JUMP_VELOCITY

	if control_event.direction:
		velocity.x = control_event.direction.x * SPEED
		velocity.z = control_event.direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	if not is_on_floor():
		velocity.y -= gravity * delta

	move_and_slide()


func _physics_process(delta: float) -> void:
	match instance_is_state:
		CharacterInstanceState.CLIENT_REMOTE:
			pass
		CharacterInstanceState.SERVER_REMOTE:
			pass
		CharacterInstanceState.SERVER_LOCAL:
			move_server_local(delta)
		CharacterInstanceState.CLIENT_LOCAL:
			move_client_local(delta)
