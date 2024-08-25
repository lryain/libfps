## Provides a generalized interface to the framework's core
class_name Commands
extends CoreService

#var commands : Dictionary = {
	#"join" : 1,
	#"host" : 2,
#}


func join(addr: String = "localhost", port: int = Game.DEFAULT_PORT) -> Game:
	return Game.new(Game.Role.CLIENT, {})


func play(what: String) -> Game:
	return Game.new(Game.Role.SINGLE, {})


func host(server_name: String = "my_game_server", port: int = Game.DEFAULT_PORT) -> Game:
	var game = Game.new(Game.Role.SERVER, {
		"server_name": server_name,
		"port": port,
		})
	game.name = "Game"
	get_tree().root.add_child(game)
	return game
