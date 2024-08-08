@tool
extends CharacterController

# TODO Find a more elegant and modular way to expose the character camera
# On the other hand this is an FPS game, can't we assume every character has a first-person camera?
@export var camera : Camera3D
#
#func _ready() -> void:
	#if is_instance_valid(multiplayer_character_component):
		## ensure multiplayercomponent is ready
		#if not multiplayer_character_component.is_node_ready():
			#await multiplayer_character_component.ready
#
	#var color = Color.from_ok_hsl(randf(), 0.96,0.6,1)
	#if multiplayer_character_component:
		#Logger.log("Setting color!")
		#if multiplayer_character_component.multiplayer_role == MultiplayerCharacterComponent.MultiplayerRole.LOCAL:
			#set_accent_color.rpc(color) # Random accent color
			#Logger.log("Sending request to change character model color")
#
	#set_accent_color(color)


#@rpc("any_peer", "reliable", "call_local")
#func set_accent_color(color: Color) -> void:
	## FIXME This is bad but temporary. I hope.
	#$ModelCharacterComponent.set_accent_color(color)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return

	move()
