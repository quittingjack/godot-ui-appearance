@tool
extends EditorDebuggerPlugin
## Pushes unsaved Inspector appearance snapshots to active running game sessions
## without writing temporary preview changes to disk.

signal preview_requested
signal preview_applied(snapshot: Dictionary)
signal sessions_changed(active_count: int)

var snapshot: Dictionary = {}
var _revision := 0
var _ready_sessions: Array[int] = []


func _has_capture(capture: String) -> bool:
	return capture == "ui_appearance"


func _setup_session(session_id: int) -> void:
	var session := get_session(session_id)
	if session != null:
		session.stopped.connect(_on_session_stopped.bind(session_id))


func _on_session_stopped(session_id: int) -> void:
	if _ready_sessions.has(session_id):
		_ready_sessions.erase(session_id)
		sessions_changed.emit(_ready_sessions.size())


func _capture(message: String, data: Array, session_id: int) -> bool:
	if message == "ui_appearance:applied" and data.size() == 2 \
			and data[0] is int and data[1] is Dictionary:
		if data[0] == _revision:
			preview_applied.emit(data[1])
		return true
	if message != "ui_appearance:ready":
		return false
	if not _ready_sessions.has(session_id):
		_ready_sessions.append(session_id)
		sessions_changed.emit(_ready_sessions.size())
	preview_requested.emit()
	_send_snapshot(session_id)
	return true


func get_active_session_count() -> int:
	return _ready_sessions.size()


func publish(value: Dictionary) -> void:
	if value.is_empty():
		return
	snapshot = value.duplicate(true)
	_revision += 1
	for session_id in _ready_sessions:
		_send_snapshot(session_id)


func _send_snapshot(session_id: int) -> void:
	var session := get_session(session_id)
	if session != null and session.is_active() and not snapshot.is_empty():
		session.send_message("ui_appearance:preview", [_revision, snapshot])
