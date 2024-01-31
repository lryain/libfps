class_name Server extends Node

#@export var address : String = "*"
@export var port : int = 28927 # unfa's YT subscribers at the time of writing this code
@export var game_state : Node

var peer : ENetMultiplayerPeer

#var client_interfaces : Dictionary = {}
#
#var client_interface_scene : PackedScene = preload("res://system/networking/client/client_interface.tscn")


func _physics_process(_delta) -> void:
	if peer:
		peer.poll()
		while peer.get_available_packet_count() > 0:
			var client_id = peer.get_packet_peer()
			var packet = peer.get_packet()
			print("Server recieved packet: ", packet, " from ", client_id)
			#var status = peer.get_connection_status()
			#print("Connection status: ", status)


@rpc("any_peer", "reliable", "call_local")
func server_message(message):
	if multiplayer.is_server():
		print("Sending a message to peers: ", message)
	else:
		print("Message from the server: ", message)


func on_client_connected(client_id : int):
	print("Client %d connected!" % [client_id])
	#var client_interface = client_interface_scene.instantiate()
	#client_interface.client_id = client_id
	#client_interface.peer = peer
	#add_child(client_interface)
	#client_interfaces[client_id] = client_interface

	#game_state.load_map.rpc("map")
	server_message.rpc("Welcome! Your client ID is " + str(client_id))


func on_client_disconnected(client_id : int):
	print("Client %d disconnected!" % [client_id])


func create_server():
	# creating network client
	peer = ENetMultiplayerPeer.new()
	peer.peer_connected.connect(on_client_connected)
	peer.peer_disconnected.connect(on_client_disconnected)
	var err = peer.create_server(port)
	get_tree().get_multiplayer().multiplayer_peer = peer
	if err != OK:
		print("Failed to create network server: ", error_string(err))
		return
	print("Server created")
