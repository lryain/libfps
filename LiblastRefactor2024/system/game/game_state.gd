## Keeps complete information about the currently running game
class_name GameState extends Node

signal map_ready()

@export var is_server : bool = false
@export var game_config : GameConfig

var map : Node3D

@rpc("authority", "reliable", "call_remote")
func load_map():
	print("Loading map packed scene from ", game_config.map_scene_path)
	if is_instance_valid(map):
		return
	var map_scene = load(game_config.map_scene_path)
	var map_instance = map_scene.instantiate()
	map_instance.name = "Map"
	add_child(map_instance)
	map = map_instance
	print("Map spawned")
	map_ready.emit()
