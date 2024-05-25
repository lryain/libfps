extends CharacterComponent
class_name MultiplayerCharacterComponent
## Adds networking features to a CharacterController, allowing for online play

## The networking component will behave differently when running on a locally controller character, a remotely controlled one or on the server
enum MultiplayerRole {
	LOCAL, ## takes local inputs from the player and sends them to the server
	REMOTE, ## applies state of a remote character as provided by the server
	SERVER, ## takes in player's local control and state, processes it and distributes to otehr peers
	}

var multiplayer_role : MultiplayerRole:
	get: print_debug("multiplayer_role was read!"); return multiplayer_role;


var player_id : int :
	get: return int(str(character.name))

## Actions that are tracked and replicated by the multiplayer component
const ACTIONS : Array[StringName] = [
	&"jump",
	&"move_left",
	&"move_right",
	&"move_forward",
	&"move_backward",
	&"crouch",
	&"hold_crouch",
	&"run",
	&"look_up",
	&"look_down",
	&"look_left",
	&"look_right",
]

#var movement_character_component : MovementCharacterComponent
#var aim_look_character_component : AimLookCharacterComponent


#func _init():
	#await ready
	#var interface = Interface.get_interface(character) as Interface
#
	# find the movement component
	#for implement in interface.implements:
		#if implement is MovementCharacterComponent:
			#movement_character_component = implement
		#elif implement is AimLookCharacterComponent:
			#aim_look_character_component = implement
	#
	#

#func _enter_tree():
	## determine our multiplayer role
	#if multiplayer.is_server():
		#multiplayer_role = MultiplayerRole.SERVER
	#elif int(character.name) == multiplayer.get_unique_id():
		#multiplayer_role = MultiplayerRole.LOCAL
	#else:
		#multiplayer_role = MultiplayerRole.REMOTE

	#character.set_multiplayer_authority(player_id)


func _ready():
	if get_parent() is Character:
		character = get_parent()
	else:
		push_error("MutliplayerCharacterComponent must be a direct child of the character!")

	# Add actions for this player.

	for action in ACTIONS:
		InputMap.add_action(action + "_PID_%d" % player_id)
	if player_id == multiplayer.get_unique_id():
		# Activate the camera for the local player
		character.camera.make_current()
	else:
		# Only process local input for the local player
		set_process(player_id == multiplayer.get_unique_id())


func _exit_tree():
	# Remove actions for this player
	for action in ACTIONS:
		InputMap.erase_action(StringName(action + "_PID_%d" % player_id))


## Poll and trigger inputs foir multiplayer character
func _process(delta):
	for i in range(ACTIONS.size()):
		var action := ACTIONS[i]
		if Input.is_action_just_pressed(action):
			trigger.rpc(i, true)
		if Input.is_action_just_released(action):
			trigger.rpc(i, false)


## Trigger an action
@rpc("call_local")
func trigger(idx: int, pressed: bool, strength: float = 1.0):
	if idx >= ACTIONS.size() or idx < 0:
		return
	var action := StringName(ACTIONS[idx] + "_PID_%d" % player_id)
	if Input.is_action_pressed(action) == pressed:
		return

	if pressed:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)

