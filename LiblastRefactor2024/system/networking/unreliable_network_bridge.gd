class_name UnrealiableNetworkBridge extends Node

## Provides an network bridge that can be inserted between a client and server to simulate unreliable packet delivery.

@onready var fake_server_peer := ENetMultiplayerPeer.new() ## Peer that will pretend to be the client
@onready var fake_client_peer := ENetMultiplayerPeer.new() ## Peer that will pretend to be the server

@export var fake_server_port : int = 28928 ## What port should the real client connect to?
@export var fake_client_port : int = 28927 ## What port does the real server listen on?

@export var packet_chance_ratio : float = 0.9
@export var latency_min_msec : int = 10
@export var latency_max_msec : int = 15

func _fake_server_peer_connected(_pid):
	fake_client_peer.create_client("localhost", fake_client_port, 1)


func _fake_server_peer_disconnected(_pid):
	fake_client_peer.host.destroy()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	fake_server_peer.create_server(fake_server_port, 1) # only accept on connection
	fake_server_peer.peer_connected.connect(_fake_server_peer_connected)
	fake_server_peer.peer_disconnected.connect(_fake_server_peer_disconnected)


## Polls the networking peers and relays recieved packets
func _process(_delta: float) -> void:
	if not fake_server_peer.get_connection_status() == ENetMultiplayerPeer.CONNECTION_DISCONNECTED:
		fake_server_peer.poll()

	if not fake_client_peer.get_connection_status() == ENetMultiplayerPeer.CONNECTION_DISCONNECTED:
		fake_client_peer.poll()

	if fake_server_peer.get_connection_status() == ENetMultiplayerPeer.CONNECTION_CONNECTED:
		if fake_server_peer.get_available_packet_count() > 0:
			var buf_cl = fake_server_peer.get_packet()
			if randf() < packet_chance_ratio:
				var delay_ms = randi_range(latency_min_msec, latency_max_msec)
				create_tween().tween_interval(delay_ms * 1000).finished.connect(\
				func(): fake_client_peer.put_packet(buf_cl))
				print_rich("[i][color=406080]Relayed a packet from client to server with ", delay_ms, " ms of latency")
				#fake_client_peer.put_packet(buf_cl)
			else:
				print_rich("[i][color=806080]Dropped a packet from client to server")

	if fake_client_peer.get_connection_status() == ENetMultiplayerPeer.CONNECTION_CONNECTED:
		if fake_client_peer.get_available_packet_count() > 0:
			var buf_sv = fake_client_peer.get_packet()
			if randf() < packet_chance_ratio:
				var delay_ms = randi_range(latency_min_msec, latency_max_msec)
				create_tween().tween_interval(delay_ms * 1000).finished.connect(\
				func(): fake_client_peer.put_packet(buf_sv))
				print_rich("[i][color=408040]Relayed a packet from server to client with ", delay_ms, " ms of latency")
				fake_server_peer.put_packet(buf_sv)
			else:
				print_rich("[i][color=808040]Dropped a packet from server to client")
