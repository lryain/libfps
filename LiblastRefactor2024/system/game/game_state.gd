## Keeps complete information about the currently running game
class_name GameState extends Node
@export var is_server : bool = false
@export var game_mode : Node
@export var map : Node



@rpc("authority", "reliable", "call_remote")
func load_map(map_name : String):
	var map_scene = load("res://system/map/" + map_name + ".tscn")
	var map_instance = map_scene.instantiate()
	map_instance.name = "Map"
	add_child(map_instance)
	map = map_instance
