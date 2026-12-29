extends Node
class_name HelperSession

signal memory_cleared
signal session_resumed

const RESUME_WINDOW_SECONDS := 300.0
var session_data: Dictionary = {}
var paused_at_unix := -1
var session_active := false

func begin_new_game() -> void:
    session_data.clear()
    paused_at_unix = -1
    session_active = true

func remember(key: String, value: Variant) -> void:
    if session_active:
        session_data[key] = value

func recall(key: String, fallback: Variant = null) -> Variant:
    return session_data.get(key, fallback)

func pause_session() -> void:
    if session_active:
        paused_at_unix = int(Time.get_unix_time_from_system())

func resume_session() -> bool:
    if not session_active or paused_at_unix < 0:
        return false
    var away_seconds := int(Time.get_unix_time_from_system()) - paused_at_unix
    if away_seconds <= RESUME_WINDOW_SECONDS:
        paused_at_unix = -1
        session_resumed.emit()
        return true
    clear_session()
    return false

func clear_session() -> void:
    session_data.clear()
    paused_at_unix = -1
    session_active = false
    memory_cleared.emit()

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_PAUSED:
        pause_session()
    elif what == NOTIFICATION_APPLICATION_RESUMED:
        resume_session()
