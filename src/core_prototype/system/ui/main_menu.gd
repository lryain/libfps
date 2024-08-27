extends CanvasLayer

var services : Dictionary
var game : Game


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	assert(services.size() > 1, "No core services available")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_game_index_pressed(index):
	if index == 0:
		game = services.Commands.play("res://data/maps/test_map.tscn")
