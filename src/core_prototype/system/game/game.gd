## Handles map, game state, network
class_name Game
extends Node

enum Role {SINGLE, CLIENT, SERVER, DEDICATED_SERVER}

const DEFAULT_PORT = 30012 # unfa subs on YT at 2024-08-25 19:07 CET

var multiplayer_peer : MultiplayerPeer # default should be OfflineMultiplayerPeer
var role : Role

var game_state : Dictionary
var players : Dictionary


func _init(role: Role, params: Dictionary):
	pass
