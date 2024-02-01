extends "res://tests/abstract_test_managers/test_manager.gd"

# Test timeout in seconds
var timeout = 1.0

func add_test_scene(packed_scene):
	var scene = packed_scene.instantiate()
	add_child(scene)
	return scene
