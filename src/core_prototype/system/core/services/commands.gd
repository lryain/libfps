## Provides a generalized interface to the framework's core
extends CoreService
class_name Commands


func _ready():
	for method in self.get_method_list():
		print(method["name"])




#func say(message : String = ""):

#func kill(what : Entity):
	

func join(addr: String = "localhost", port: int = Game.DEFAULT_PORT) -> Game:
	var game = Game.new(Game.Role.CLIENT, {
		"server_addr": addr,
		"port": port,
		})
	game.name = "RemoteGame"
	get_tree().root.add_child(game)
	return game


func play(what: String) -> Game:
	var game = Game.new(Game.Role.SINGLE, {
		"map" : what
		})
	game.name = "SinglePlayerGame"
	get_tree().root.add_child(game)
	return game

func host(server_name: String = "my_game_server", port: int = Game.DEFAULT_PORT) -> Game:
	var game = Game.new(Game.Role.SERVER, {
		"server_name": server_name,
		"port": port,
		})
	game.name = "LocalGame"
	get_tree().root.add_child(game)
	return game
