class_name Server extends Node

@export var port : int = 28927 # unfa's YT subscribers at the time of writing this code
@export var server_name : String = "my Liblast server"
@export var game_config : GameConfig

@export var spatial_origin_position : Vector3

var game_state_scene_path := "res://system/game/game_state.tscn"
var game_state_scene : PackedScene
var game_state : Node
var map_ready := false


var custom_multiplayer : MultiplayerAPI
var peer : ENetMultiplayerPeer


func spawn_server_game_state() -> void:
	game_state_scene = load(game_state_scene_path)
	game_state = game_state_scene.instantiate()
	game_state.is_server = true # we're the server
	game_state.game_config = game_config
	game_state.map_ready.connect(func(): map_ready = true)
	game_state.spatial_origin_position = spatial_origin_position
	self.add_child(game_state)
	game_state.load_map()


## peers use this to request joing the game
@rpc("any_peer", "reliable", "call_remote")
func spawn_client_character() -> void:
	if not multiplayer.is_server():
		return
	game_state.spawn_character(multiplayer.get_remote_sender_id())


## Simplest possible remote function.
@rpc("any_peer", "reliable", "call_local")
func send_message(message):
	if multiplayer.get_remote_sender_id() == 1:
		print("Sending a message to peers: ", message)
	else:
		print("Recieved a message from a peer: ", message)


func on_client_connected(client_id : int):
	print("Client %d connected!" % [client_id])
	send_message.rpc_id(client_id, "Welcome! Your client ID is " + str(client_id))
	if is_instance_valid(game_config):
		update_game_config.rpc_id(client_id, inst_to_dict(game_config))
	else:
		push_warning("Server spawned with no game_config. Skipping update to clients")


## Server uses this to update clients
@rpc("authority", "reliable", "call_remote")
func update_game_config(_update : Dictionary):
	pass


func on_client_disconnected(client_id : int):
	print("Client %d disconnected!" % [client_id])
	game_state.destroy_character(client_id)


func destroy_server():
	peer.host.refuse_new_connections(true)
	for client in peer.host.get_peers():
		client.peer_disconnect_later()
	peer.poll()
	peer.host.flush()
	peer.host.destroy()


func create_server(network_peer := ENetMultiplayerPeer.new()):
	peer = network_peer
	custom_multiplayer = SceneMultiplayer.new()
	peer.create_server(port)
	get_tree().set_multiplayer(custom_multiplayer, get_path())
	multiplayer.multiplayer_peer = peer # custom high-level multiplayer
	multiplayer.peer_connected.connect(on_client_connected)
	multiplayer.peer_disconnected.connect(on_client_disconnected)
	print("Server created")
	print("Spawning GameState...")
	if is_instance_valid(game_config):
		spawn_server_game_state()
	else:
		push_warning("No valid game config provided. Cannot spawn game_state. If this is not a test, this is incorrect behavior.")
	print("OK")
