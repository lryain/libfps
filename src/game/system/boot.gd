extends Node

func _ready() -> void:
	print("Booting Liblast")

	var args : PackedStringArray = []
	args = OS.get_cmdline_args()

	print("Found commandline arguments: ",args)

	if args.has("--dedicated"):
		get_tree().call_deferred(&"change_scene_to_file", "res://system/dedicated.tscn")
	else:
		get_tree().call_deferred(&"change_scene_to_file", "res://system/main.tscn")
