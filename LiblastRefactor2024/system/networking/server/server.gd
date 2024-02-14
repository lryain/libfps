class_name Server extends Node

@export var port : int = 28927 # unfa's YT subscribers at the time of writing this code

var game_state_scene_path := "res://system/game/game_state.tscn"
var game_state_scene : PackedScene
var game_state : Node

var custom_multiplayer : MultiplayerAPI
var peer : ENetMultiplayerPeer


func spawn_server_game_state() -> void:
	game_state_scene = load(game_state_scene_path)
	game_state = game_state_scene.instantiate()
	game_state.is_server = false # we're the client
	self.add_child(game_state)


## Simplest possible remote function.
@rpc("any_peer", "reliable", "call_local")
func send_message(message):
	if multiplayer.get_remote_sender_id() == 1:
		print("Sending a message to peers: ", message)
	else:
		print("Message from the client: ", message)
		#create_tween().tween_interval(1)\
		#.finished.connect(func(): send_message.rpc("Hi client, you ok?"))


func on_client_connected(client_id : int):
	print("Client %d connected!" % [client_id])
	send_message.rpc("Welcome! Your client ID is " + str(client_id))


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
