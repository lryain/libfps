extends "res://tests/abstract_test_managers/instant_test_manager.gd"

@export var packed_scene : PackedScene
@export var function_name : String

var expected_output = null

var scene = null

func run_test():
	scene = packed_scene.instantiate()
	add_child(scene)
