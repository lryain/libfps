@tool
extends CharacterController

func _physics_process(_delta):
	if Engine.is_editor_hint():
		return
		
	move()
