extends HBoxContainer

@onready var lbl_peer_id: Label = %LblPeerId

var peer_id: int = 1234567890
var is_you: bool = false

func init(p_peer_id: int, p_is_you: bool = false) -> void:
	peer_id = p_peer_id
	is_you = p_is_you

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (is_you):
		lbl_peer_id.text = "You: %d" % peer_id
	else:
		lbl_peer_id.text = "Peer: %d" % peer_id
	add_to_group("client_item", false)
