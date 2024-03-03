## Keeps complete information about the currently running game
class_name GameState extends Node

signal map_ready

@export var is_server : bool = false
@export var game_config : GameConfig

@export var spatial_origin_position : Vector3

var map : Node3D


func _ready() -> void:
	# only the server is allowed so spawn or despawn characters
	%CharacterSpawner.set_multiplayer_authority(1)
	%CharacterSpawner.spawn_function = _spawn_function
	%Characters.set_multiplayer_authority(1)
	%Characters.position = spatial_origin_position

	%CharacterSpawner.clear_spawnable_scenes()
	%CharacterSpawner.add_spawnable_scene("res://system/character/character.tscn")
	if is_server:
		%CharacterSpawner.add_spawnable_scene("res://system/character/character_server.tscn")
		%CharacterSpawner.add_spawnable_scene("res://system/character/character_client.tscn")
		#%CharacterSpawner.add_spawnable_scene("res://system/character/character_real.tscn")



@rpc("authority", "reliable", "call_remote")
func load_map():
	print("Loading map packed scene from ", game_config.map_scene_path)
	if is_instance_valid(map):
		return
	var map_scene = load(game_config.map_scene_path)
	var map_instance = map_scene.instantiate()
	map_instance.name = "Map"
	add_child(map_instance)
	map_instance.global_position = spatial_origin_position
	map = map_instance
	print("Map spawned")
	map_ready.emit()


@rpc("authority", "reliable", "call_local")
func spawn_character(client_id) -> void:
	# TEST using fixed spawn position for now
	var position = Vector3(0,6,0)
	# TODO Replace with asking the map for a spawnpoint matching constraints
	#var position = get_tree().get_nodes_in_group(&"character_spawners").pick_random().get_global_position()
	%CharacterSpawner.spawn({
		"client_id" = client_id,
		"position" = position,
		})
	print("Spawned character %d on peer %d." % [client_id, multiplayer.get_unique_id()])


@rpc("authority", "reliable", "call_local")
func destroy_character(client_id : int) -> void:
	var character = %Characters.get_node_or_null(str(client_id))
	if is_instance_valid(character):
		character.queue_free()
		print("Destroyed character %d on peer %d." % [client_id, multiplayer.get_unique_id()])
	else:
		var data = [client_id, str(character)]
		push_error("Attempted to destroy character %d, but the character is %s" % data)


func _spawn_function(data : Dictionary) -> Node:
	if not is_server:
		var character : Node = load(%CharacterSpawner.get_spawnable_scene(0)).instantiate()
		if data.client_id == multiplayer.get_unique_id():
			character.instance_is_state = Character.CharacterInstanceState.CLIENT_LOCAL
			character.name = str(data.client_id).left(3) + "-client_local"
			character.set_multiplayer_authority(data.client_id)
		else:
			character.name = str(data.client_id).left(3) + "-server_remote"
			character.set_multiplayer_authority(1)
			character.instance_is_state = Character.CharacterInstanceState.SERVER_REMOTE

		character.position = data.position
		return character
	else:
		var server_local : Node = load(%CharacterSpawner.get_spawnable_scene(1)).instantiate()
		var client_remote : Node = load(%CharacterSpawner.get_spawnable_scene(2)).instantiate()
		server_local.instance_is_state = Character.CharacterInstanceState.SERVER_LOCAL
		server_local.name = str(data.client_id).left(3) + "-server_local"
		client_remote.instance_is_state = Character.CharacterInstanceState.CLIENT_REMOTE
		%Characters.add_child(server_local)
		client_remote.name = str(data.client_id).left(3) + "-client_remote"
		client_remote.set_multiplayer_authority(data.client_id)
		server_local.set_multiplayer_authority(1)
		server_local.assigned_instance = client_remote
		client_remote.assigned_instance = server_local
		client_remote.position = data.position
		server_local.position = data.position
		return client_remote
