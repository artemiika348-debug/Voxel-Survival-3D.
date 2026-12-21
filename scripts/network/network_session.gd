extends Node
class_name NetworkSession

# Transport seam: local play works without a backend. Production servers should
# authenticate clients and authoritatively validate inventory, damage and building.
signal connection_changed(connected: bool, detail: String)
var peer: ENetMultiplayerPeer
var server_address := "127.0.0.1"
var server_port := 2456

func host_local(port: int = 2456, max_clients: int = 16) -> Error:
    peer = ENetMultiplayerPeer.new()
    var err := peer.create_server(port, max_clients)
    if err == OK:
        multiplayer.multiplayer_peer = peer
        connection_changed.emit(true, "Local host started")
    return err

func join_server(address: String, port: int = 2456) -> Error:
    peer = ENetMultiplayerPeer.new()
    var err := peer.create_client(address, port)
    if err == OK:
        multiplayer.multiplayer_peer = peer
        multiplayer.connected_to_server.connect(func(): connection_changed.emit(true, "Connected"))
        multiplayer.connection_failed.connect(func(): connection_changed.emit(false, "Connection failed"))
    return err

func disconnect_session() -> void:
    multiplayer.multiplayer_peer = null
    connection_changed.emit(false, "Disconnected")
