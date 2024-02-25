extends "res://tests/abstract_test_managers/test_manager.gd"


func _ready():
	on_test_completed.emit(TestResultText.new("Empty test complete."))
