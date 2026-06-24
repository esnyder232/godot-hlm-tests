extends CanvasLayer

@onready var button_create: Button = %ButtonCreate
@onready var button_join: Button = %ButtonJoin
@onready var button_quit: Button = %ButtonQuit
@onready var button_shutdown: Button = %ButtonShutdown
@onready var server_peer_list: VBoxContainer = %ServerPeerList
@onready var server_menu: PanelContainer = %ServerMenu
@onready var client_menu: PanelContainer = %ClientMenu
@onready var button_leave: Button = %ButtonLeave
@onready var button_leave_impolite: Button = %ButtonLeaveImpolite
@onready var button_leave_close: Button = %ButtonLeaveClose
@onready var client_peer_list: VBoxContainer = %ClientPeerList
@onready var label_state: Label = %LabelState

const SERVER_PEER_ITEM = preload("uid://bu3ogkbpmhwc5")
const CLIENT_PEER_ITEM = preload("uid://cy7p7wskvnqyl")

func _ready() -> void:
	button_create.connect("pressed", Network.start_server)
	button_join.connect("pressed", Network.join_server)
	button_quit.connect("pressed", func(): get_tree().quit())
	button_shutdown.connect("pressed", Network.server_shutdown_server)
	button_leave.connect("pressed", Network.leave_server_polite)
	button_leave_impolite.connect("pressed", Network.leave_server_impolite)
	button_leave_close.connect("pressed", Network.leave_server_close)
	
	server_menu.hide()
	client_menu.hide()
	
	Network.connect("network_server_started", on_network_server_started)
	Network.connect("network_server_peer_connected", on_network_server_peer_connected)
	Network.connect("network_server_peer_disconnected", on_network_server_peer_disconnected)
	Network.connect("network_server_stopped", on_network_server_stopped)
	
	Network.connect("network_client_connecting_to_server", on_network_client_connecting_to_server)
	Network.connect("network_client_connected_to_server", on_network_client_connected_to_server)	
	Network.connect("network_client_connection_failed", on_network_client_connection_failed)
	Network.connect("network_client_peer_connected", on_network_client_peer_connected)
	Network.connect("network_client_peer_disconnected", on_network_client_peer_disconnected)
	Network.connect("network_client_server_disconnected", on_network_client_server_disconnected)
	
	if OS.has_feature('server'):
		Network.start_server()

###################
# Server Functions
###################
func on_network_server_started() -> void:
	server_menu.show()
	
func on_network_server_stopped() -> void:
	# remove all entries in server peer list
	for i in server_peer_list.get_children():
		i.queue_free()
	server_menu.hide()

func on_network_server_peer_connected(peer_id: int = 123) -> void:
	var n = SERVER_PEER_ITEM.instantiate()
	n.init(peer_id)	
	server_peer_list.add_child(n)

func on_network_server_peer_disconnected(peer_id: int = 123) -> void:
	var items = get_tree().get_nodes_in_group("server_item")
	for i in items:
		if i.peer_id == peer_id:
			i.queue_free()
			break

###################
# Client Functions
###################

func on_network_client_connecting_to_server() -> void:
	client_menu.show()
	label_state.text = "Connecting..."

func on_network_client_connected_to_server(peer_id: int) -> void:
	client_menu.show()
	var n = CLIENT_PEER_ITEM.instantiate()
	n.init(peer_id, true)
	client_peer_list.add_child(n)
	
	label_state.text = "Connected."

func on_network_client_connection_failed() -> void:
	label_state.text = "Failed."
	await get_tree().create_timer(2.0).timeout #meh, its just for testing
	client_menu.hide()

func on_network_client_peer_connected(peer_id: int) -> void:
	var n = CLIENT_PEER_ITEM.instantiate()
	n.init(peer_id, false)
	client_peer_list.add_child(n)

func on_network_client_peer_disconnected(peer_id: int) -> void:
	var items = get_tree().get_nodes_in_group("client_item")
	for i in items:
		if i.peer_id == peer_id:
			i.queue_free()
			break

func on_network_client_server_disconnected() -> void:
	# remove all entries in client peer list
	for i in client_peer_list.get_children():
		i.queue_free()
	client_menu.hide()
