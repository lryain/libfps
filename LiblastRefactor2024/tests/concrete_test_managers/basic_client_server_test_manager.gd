extends "res://tests/abstract_test_managers/prolongued_test_manager.gd"


func _ready():
	super()
	run_test()


func run_test():
	add_test_scene(load("res://tests/concrete_test_managers/basic_client_server_test.tscn"))
