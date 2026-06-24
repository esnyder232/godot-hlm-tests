extends Node

# Logger that logs the time + peer_id
func log(msg: String):
	var ts = Time.get_datetime_string_from_system()
	var id = 0
	if is_connected_to_server():
		id = multiplayer.get_unique_id()
		
	print("%s [%10d] - %s" % [ts, id, msg])


##########################
# Client helper funcs
##########################
func is_connected_to_server() -> bool:
	return multiplayer.has_multiplayer_peer() && multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

func is_connecting_to_server() -> bool:
	return multiplayer.has_multiplayer_peer() && multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING

func is_disconnected_to_server() -> bool:
	return multiplayer.has_multiplayer_peer() && multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED
