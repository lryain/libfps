extends Node

signal test_complete(test_result)

func _ready():
	# This is an abstract scene, throw error
	assert(false)

func run_test():
	# This is an abstract scene, throw error
	assert(false)
