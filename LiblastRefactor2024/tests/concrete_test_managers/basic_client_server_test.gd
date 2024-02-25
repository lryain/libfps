extends Node

# Called when the node enters the scene tree for the first time.
func _ready():
	$Server.create_server()
	$Client.connect_to_server()
