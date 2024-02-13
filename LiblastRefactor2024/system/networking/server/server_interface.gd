class_name ServerInterface extends Node

@export var address : String = "localhost"
@export var port : int = 28927 # unfa's YT subscribers at the time of writing this code


var custom_multiplayer : MultiplayerAPI
var peer : ENetMultiplayerPeer


func on_connected():
	print("Connected to server!")


func on_connection_failed():
	print("Connection to server failed")


func on_server_disconnected():
	print("Disconnected from server!")


@rpc("any_peer", "reliable", "call_local")
func send_message(message):
	if multiplayer.get_remote_sender_id() == multiplayer.get_unique_id():
		print("Sending a message to peers: ", message)
	else:
		print("Message from the server: ", message)
		#create_tween().tween_interval(1)\
		#.finished.connect(func(): send_message.rpc("I got your message, what's up"))


func connect_to_server(network_peer := ENetMultiplayerPeer.new()):
	# creating network client
	self.peer = network_peer
	custom_multiplayer = SceneMultiplayer.new()
	get_tree().set_multiplayer(custom_multiplayer, get_path())
	multiplayer.connected_to_server.connect(on_connected)
	multiplayer.connection_failed.connect(on_connection_failed)
	multiplayer.server_disconnected.connect(on_server_disconnected)
	var err = peer.create_client(address, port)
	multiplayer.multiplayer_peer = peer # custom high-level multiplayer
	if err != OK:
		print("Failed to create network client: ", error_string(err))
		return
	print("Created client!")
