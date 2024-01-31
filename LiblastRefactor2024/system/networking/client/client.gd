class_name Client extends Node

@export var server_interface : Node

var peer : ENetMultiplayerPeer

func _ready() -> void:
	pass

func connect_to_server():
	peer = ENetMultiplayerPeer.new()
	server_interface.connect_to_server(peer)
	#server_interface.register_player()
	#server_interface.fetch_game_state()
