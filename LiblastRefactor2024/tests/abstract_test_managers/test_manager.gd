extends Node

signal test_complete(test_result)
var test_finished := false

func _ready():
	test_complete.connect(_on_test_finished)

func _on_test_finished(_test_result):
	test_finished = true

func run_test():
	# This is an abstract scene, throw error
	assert(false)
