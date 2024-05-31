@tool
extends CharacterController

# TODO Find a more elegant and modular way to expose the character camera
# On the other hand this is an FPS game, can't we assume every character has a first-person camera?
@export var camera : Camera3D

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return

	move()

