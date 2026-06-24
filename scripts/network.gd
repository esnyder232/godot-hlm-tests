extends Node

var enet_peer := ENetMultiplayerPeer.new()
var PORT = 5000
var IP_ADDRESS = '127.0.0.1'

signal network_server_started()
signal network_server_peer_connected(peer_id: int)
signal network_server_peer_disconnected(peer_id: int)
signal network_server_stopped()

signal network_client_connecting_to_server()
signal network_client_connected_to_server(peer_id: int)
signal network_client_connection_failed(peer_id: int)
signal network_client_peer_connected(peer_id: int)
signal network_client_peer_disconnected(peer_id: int)
signal network_client_server_disconnected(peer_id: int)

######################
# Server Functions
######################
func start_server() -> void:
	if (!multiplayer.has_multiplayer_peer() || multiplayer.multiplayer_peer.get_class() == "OfflineMultiplayerPeer" || 
	(multiplayer.multiplayer_peer.get_class() == "ENetMultiplayerPeer" && multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED)):
		if enet_peer.create_server(PORT) == 0:
			multiplayer.multiplayer_peer = enet_peer
			Util.log("Server Created.")
			multiplayer.connect("connected_to_server", server_connected_to_server)
			multiplayer.connect("connection_failed", server_connected_failed)
			multiplayer.connect("peer_connected", server_peer_connected)
			multiplayer.connect("peer_disconnected", server_peer_disconnected)
			multiplayer.connect("server_disconnected", server_server_disconnected)
			emit_signal("network_server_started")

func server_shutdown_server() -> void:
	if (multiplayer.has_multiplayer_peer() && 
	multiplayer.multiplayer_peer.get_class() == "ENetMultiplayerPeer" &&
	multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED):
		multiplayer.multiplayer_peer.close()
		Util.log("Server shutdown")
		server_clean_up_signals()
		emit_signal("network_server_stopped")

# never fires
func server_connected_to_server():
	Util.log("server - connected_to_server")

# never fires
func server_connected_failed():
	Util.log("server - connection_failed")

func server_peer_connected(peer_id: int):
	var remote_port = multiplayer.multiplayer_peer.get_peer(peer_id).get_remote_port()
	Util.log("server - peer_connected: %d. Remote port: %d" % [peer_id, remote_port])
	emit_signal("network_server_peer_connected", peer_id)

func server_peer_disconnected(peer_id: int):
	Util.log("server - peer_disconnected: %d" % [peer_id])
	emit_signal("network_server_peer_disconnected", peer_id)

# Putting the server clean up in here for redundency.
# The documentation says the "server_disconnected" only emits on clients, but the actually behavior
# seems to be different. Godot seems to emit "server_disconnected" on the server when server.close() 
# is called anyway (as of 4.6.3.stable). I've also read that this is emitted sometimes when enet 
# has a connection problem with the host underneath 
# (https://github.com/godotengine/godot/issues/115890).
func server_server_disconnected():
	Util.log("server - server_disconnected")
	call_deferred("server_clean_up_signals")
	emit_signal("network_server_stopped")

func server_clean_up_signals():
	multiplayer.disconnect("connected_to_server", server_connected_to_server)
	multiplayer.disconnect("connection_failed", server_connected_failed)
	multiplayer.disconnect("peer_connected", server_peer_connected)
	multiplayer.disconnect("peer_disconnected", server_peer_disconnected)
	multiplayer.disconnect("server_disconnected", server_server_disconnected)

func server_disconnect_client_polite(peer_id: int):
	if (multiplayer.has_multiplayer_peer() && 
	multiplayer.multiplayer_peer.get_class() == "ENetMultiplayerPeer" &&
	multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED):
		Util.log("Server disconnect peer politely disconnect_peer(peer_id)")
		multiplayer.multiplayer_peer.disconnect_peer(peer_id)

func server_disconnect_client_impolite(peer_id: int):
	if (multiplayer.has_multiplayer_peer() && 
	multiplayer.multiplayer_peer.get_class() == "ENetMultiplayerPeer" &&
	multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED):
		Util.log("Server disconnect peer impolitely disconnect_peer(peer_id, true)")
		multiplayer.multiplayer_peer.disconnect_peer(peer_id, true)

######################
# Client Functions
######################
func join_server():
	if (!multiplayer.has_multiplayer_peer() || multiplayer.multiplayer_peer.get_class() == "OfflineMultiplayerPeer" || 
	(multiplayer.multiplayer_peer.get_class() == "ENetMultiplayerPeer" && multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED)):
		if enet_peer.create_client(IP_ADDRESS, PORT) == 0:
			multiplayer.multiplayer_peer = enet_peer
			Util.log("Client Created.")
			multiplayer.connect("connected_to_server", client_connected_to_server)
			multiplayer.connect("connection_failed", client_connected_failed)
			multiplayer.connect("peer_connected", client_peer_connected)
			multiplayer.connect("peer_disconnected", client_peer_disconnected)
			multiplayer.connect("server_disconnected", client_server_disconnected)
			emit_signal("network_client_connecting_to_server")
			

func leave_server_polite():
	#if (multiplayer.has_multiplayer_peer() && 
	#multiplayer.multiplayer_peer.get_class() == "ENetMultiplayerPeer" &&
	#multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED):
	Util.log("Leaving server politely disconnect_peer(1)")
	multiplayer.multiplayer_peer.disconnect_peer(1)

func leave_server_impolite():
	#if (multiplayer.has_multiplayer_peer() && 
	#multiplayer.multiplayer_peer.get_class() == "ENetMultiplayerPeer" &&
	#multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED):
	Util.log("Leaving server impolitely disconnect_peer(1, true)")
	multiplayer.multiplayer_peer.disconnect_peer(1, true)

func leave_server_close():
	#if (multiplayer.has_multiplayer_peer() && 
	#multiplayer.multiplayer_peer.get_class() == "ENetMultiplayerPeer" &&
	#multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED):
	Util.log("Leaving server by closing close()")
	multiplayer.multiplayer_peer.close()

func client_connected_to_server():
	var peer_id = multiplayer.get_unique_id()
	var local_port = multiplayer.multiplayer_peer.host.get_local_port()
	
	Util.log("client - connected_to_server. Client port used: %d" % [local_port])
	emit_signal("network_client_connected_to_server", peer_id)

func client_connected_failed():
	Util.log("client - connected_failed")
	emit_signal("network_client_connection_failed")
	call_deferred("client_clean_up_signals")

func client_peer_connected(peer_id: int):
	Util.log("client - peer_connected: %d" % [peer_id])
	emit_signal("network_client_peer_connected", peer_id)

func client_peer_disconnected(peer_id: int):
	Util.log("client - peer_disconnected: %d" % [peer_id])
	emit_signal("network_client_peer_disconnected", peer_id)

func client_server_disconnected():
	Util.log("client - server_disconnected")
	emit_signal("network_client_server_disconnected")
	call_deferred("client_clean_up_signals")

func client_clean_up_signals():
	multiplayer.disconnect("connected_to_server", client_connected_to_server)
	multiplayer.disconnect("connection_failed", client_connected_failed)
	multiplayer.disconnect("peer_connected", client_peer_connected)
	multiplayer.disconnect("peer_disconnected", client_peer_disconnected)
	multiplayer.disconnect("server_disconnected", client_server_disconnected)
