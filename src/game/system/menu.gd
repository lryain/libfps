extends CanvasLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_create_server_pressed() -> void:
	%Menu.hide()
	%Server.server_name = %ServerName.text
	%Server.create_server()


func _on_create_client_pressed() -> void:
	%Menu.hide()
	%Client.address = %ServerAddress.text
	%Client.connect_to_server()
