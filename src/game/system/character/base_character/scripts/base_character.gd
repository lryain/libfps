@tool
extends CharacterController

@export var camera : Camera3D

func _physics_process(_delta):
	if Engine.is_editor_hint():
		return

	move()
