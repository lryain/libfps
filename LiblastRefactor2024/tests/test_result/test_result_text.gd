extends "res://tests/test_result/test_result.gd"
class_name TestResultText


var text = ""


func _init(arg):
	text = arg


func _to_string():
	return text
