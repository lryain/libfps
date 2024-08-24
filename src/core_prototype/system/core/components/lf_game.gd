## Handles map, game state, network
class_name lfGame
extends lfCoreComponent

enum MultiplayerRole {SINGLE, CLIENT, SERVER, DEDICATED_SERVER}

var multiplayer_peer : MultiplayerPeer # default should be OfflineMultiplayerPeer
var multiplayer_role : MultiplayerRole

var game_state : Dictionary
var players : Dictionary
