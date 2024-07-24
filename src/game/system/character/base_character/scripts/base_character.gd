@tool
extends CharacterController

# TODO Find a more elegant and modular way to expose the character camera
# On the other hand this is an FPS game, can't we assume every character has a first-person camera?
@export var camera : Camera3D


func _ready() -> void:
	var color = Color.from_ok_hsl(randf(), 0.96,0.6,1)
	if is_multiplayer_authority():
		set_accent_color.rpc(color) # Random accent color


@rpc("any_peer", "reliable", "call_local")
func set_accent_color(color: Color) -> void:
	# FIXME This is bad but temporary. I hope.
	$ModelCharacterComponent.set_accent_color(color)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return

	move()
