class_name Server extends Node

@export var port : int = 28927 # unfa's YT subscribers at the time of writing this code
@export var game_config : GameConfig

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
	self.add_child(game_state)
	game_state.load_map()


## Simplest possible remote function.
@rpc("any_peer", "reliable", "call_local")
func send_message(message):
	if multiplayer.get_remote_sender_id() == 1:
		print("Sending a message to peers: ", message)
	else:
		print("Recieved a message from a peer: ", message)
		#create_tween().tween_interval(1)\
		#.finished.connect(func(): send_message.rpc("Hi client, you ok?"))


func on_client_connected(client_id : int):
	print("Client %d connected!" % [client_id])
	send_message.rpc_id(client_id, "Welcome! Your client ID is " + str(client_id))
	update_game_config.rpc_id(client_id, inst_to_dict(game_config))


@rpc("authority", "reliable", "call_remote")
func update_game_config(update : Dictionary):
	pass


func on_client_disconnected(client_id : int):
	print("Client %d disconnected!" % [client_id])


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
	spawn_server_game_state()
	print("OK")
