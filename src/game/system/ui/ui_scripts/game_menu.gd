extends CanvasLayer

@export var client : Node
@export var server : Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var username
	if OS.has_environment("USER"):
		username = OS.get_environment("USER")
	elif OS.has_environment("USERNAME"):
		username = OS.get_environment("USERNAME")
	else:
		username = "Player"
	%PlayerName.text = username


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_create_server_pressed() -> void:
	hide()
	server.server_name = %ServerName.text
	var game_config = GameConfig.new()
	game_config.map_scene_path = $ServerMenu/VBoxContainer/ServerMapPath.text
	server.game_config = game_config
	server.create_server()

	if not $ServerMenu/HBoxContainer/DedicatedServer.button_pressed:
		client.address = "localhost"
		client.connect_to_server()

	DisplayServer.window_set_title("SERVER")


func _on_create_client_pressed() -> void:
	hide()
	client.address = %ServerAddress.text
	client.client_name = %PlayerName.text
	client.connect_to_server()
	DisplayServer.window_set_title("CLIENT")
