extends Node3D


@export var projectile : PackedScene
@export var shoot_from_node : Node3D
@export var shoot_from_position : Node3D

func _process(delta):
	if Input.is_action_just_pressed("fire"):
		var scene = projectile.instantiate()
		#scene.shooter = 
		scene.global_position = shoot_from_position.global_position
		shoot_from_node.add_child(scene)
