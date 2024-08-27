## Provides a generalized interface to the framework's core
extends CoreService
class_name Commands

class Command:
	var function : Callable
	var arguments : PackedStringArray
	var required : int
	var description : String
	func _init(in_function : Callable, in_arguments : PackedStringArray, in_required : int = 0, in_description : String = ""):
		function = in_function
		arguments = in_arguments
		required = in_required
		description = in_description

class Cvar:
	##
	pass



func add_base_commands():
	add_command("quit", quit, 0)
	add_command("exit", quit, 0)
	add_command("clear", clear, 0)
	add_command("play", play, 1, 1, "Start a local single-player server and join a map")
	add_command("join", join, 2, 1, "Start a client and join a remote game under a given IP address (and port)")
	add_command("host", host, 2, 1, "Start a server on a specified map")
	
	#add_command("delete_history", delete_history, 0)
	#add_command("help", help, 0)
	#add_command("commands_list", commands_list, 0)
	#add_command("commands", commands, 0)
	#add_command("calc", calculate, 1)




var console_commands := {}

func add_command(command_name : String, function : Callable, arguments = [], required: int = 0, description : String = "") -> void:
	if arguments is int:
		# Legacy call using an argument number
		var param_array : PackedStringArray
		for i in range(arguments):
			param_array.append("arg_" + str(i + 1))
		console_commands[command_name] = Command.new(function, param_array, required, description)

	elif arguments is Array:
		# New array argument system
		var str_args : PackedStringArray
		for argument in arguments:
			str_args.append(str(argument))
		console_commands[command_name] = Command.new(function, str_args, required, description)


func remove_command(command_name : String) -> void:
	console_commands.erase(command_name)


func quit():
	pass

func clear():
	pass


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
