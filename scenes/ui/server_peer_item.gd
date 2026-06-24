extends HBoxContainer

@onready var lbl_peer_id: Label = %LblPeerId
@onready var btn_server_peer_disconnect: Button = %BtnServerPeerDisconnect
@onready var btn_server_peer_disconnect_force: Button = %BtnServerPeerDisconnectForce

var peer_id: int

func init(p_peer_id: int) -> void:
	peer_id = p_peer_id

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	btn_server_peer_disconnect.connect("pressed", server_peer_disconnect)
	btn_server_peer_disconnect_force.connect("pressed", server_peer_disconnect_force)
	lbl_peer_id.text = "Peer: %d" % peer_id
	add_to_group("server_item", false)

func server_peer_disconnect() -> void:
	Network.server_disconnect_client_polite(peer_id)

func server_peer_disconnect_force() -> void:
	Network.server_disconnect_client_impolite(peer_id)
