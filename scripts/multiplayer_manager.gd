extends Node
class_name MultiplayerManager

signal connected(player_id: String)
signal disconnected
signal room_joined(room: String, players: Array)
signal remote_player_joined(player_id: String)
signal remote_player_left(player_id: String)
signal remote_state_received(player_id: String, position: Dictionary)
signal connection_error(message: String)

@export var server_url := "ws://localhost:10000"
var socket := WebSocketPeer.new()
var player_id := ""
var joined_room := ""
var _poll_timer := 0.0
var _send_timer := 0.0
var local_bus: Node3D

func connect_to_server(url: String = "") -> void:
	if url != "":
		server_url = url
	socket = WebSocketPeer.new()
	var err := socket.connect_to_url(server_url)
	if err != OK:
		connection_error.emit("Could not start multiplayer connection: " + str(err))

func join_room(room: String) -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text(JSON.stringify({"type":"join","room":room}))

func _process(delta: float) -> void:
	socket.poll()
	var state := socket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		_poll_messages()
		_send_timer += delta
		if _send_timer >= 0.10:
			_send_timer = 0.0
			_send_local_state()
	elif state == WebSocketPeer.STATE_CLOSED:
		pass

func _poll_messages() -> void:
	while socket.get_available_packet_count() > 0:
		var parsed = JSON.parse_string(socket.get_packet().get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY:
			continue
		match str(parsed.get("type", "")):
			"welcome":
				player_id = str(parsed.get("playerId", ""))
				connected.emit(player_id)
			"joined":
				joined_room = str(parsed.get("room", ""))
				room_joined.emit(joined_room, parsed.get("players", []))
			"player_joined":
				remote_player_joined.emit(str(parsed.get("playerId", "")))
			"player_left":
				remote_player_left.emit(str(parsed.get("playerId", "")))
			"state":
				remote_state_received.emit(str(parsed.get("playerId", "")), parsed.get("position", {}))
			"error":
				connection_error.emit(str(parsed.get("message", "Server error")))

func _send_local_state() -> void:
	if joined_room == "" or local_bus == null or socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	var p := local_bus.global_position
	socket.send_text(JSON.stringify({
		"type":"state",
		"position":{"x":p.x,"y":p.y,"z":p.z,"yaw":local_bus.rotation.y,"speed":0.0}
	}))
