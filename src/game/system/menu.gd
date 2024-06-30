extends CanvasLayer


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
	%Menu.hide()
	%Server.server_name = %ServerName.text
	var game_config = GameConfig.new()
	game_config.map_scene_path = $ServerMenu/VBoxContainer/ServerMapPath.text
	%Server.game_config = game_config
	%Server.create_server()

	if not $ServerMenu/HBoxContainer/DedicatedServer.button_pressed:
		%Client.address = "localhost"
		%Client.connect_to_server()

	DisplayServer.window_set_title("SERVER")


func _on_create_client_pressed() -> void:
	%Menu.hide()
	%Client.address = %ServerAddress.text
	%Client.client_name = %PlayerName.text
	%Client.connect_to_server()
	DisplayServer.window_set_title("CLIENT")
