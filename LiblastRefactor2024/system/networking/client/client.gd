class_name Client extends Node

@export var server_interface : Node

var peer : ENetMultiplayerPeer

func _ready() -> void:
	pass

func connect_to_server():
	#server_interface.address = "localhost"
	#server_interface.port =
	server_interface.connect_to_server()
