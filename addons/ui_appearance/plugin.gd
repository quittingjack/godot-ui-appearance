@tool
extends EditorPlugin
## EditorPlugin for UI Appearance Preview.
##
## Watches the configured `UIAppearanceProfile` resource, previews global palette
## and per-panel-group opacity changes immediately in the 2D editor viewport,
## syncs unsaved edits to running game sessions via EditorDebuggerPlugin, and
## safely preserves authored Theme resources across saves unless explicitly baked.

const DebuggerScript := preload("res://addons/ui_appearance/editor/appearance_debugger.gd")
const DockScript := preload("res://addons/ui_appearance/editor/appearance_dock.gd")

const MENU_INSPECT_PROFILE := "UI Appearance: Inspect Active Profile"
const MENU_BAKE_THEME := "UI Appearance: Bake Theme from Profile"

var _debugger: EditorDebuggerPlugin
var _dock: PanelContainer
var _profile: UIAppearanceProfile
var _theme: Theme
var _authored_theme_state: Dictionary = {}
var _live_preview_enabled := true
var _poll_elapsed := 0.0
var _rebuilding_dock := false


func _enter_tree() -> void:
	_register_project_settings()
	_live_preview_enabled = bool(ProjectSettings.get_setting(
		UIAppearanceController.SETTING_LIVE_EDITOR_PREVIEW, true
	))

	_debugger = DebuggerScript.new()
	_debugger.preview_requested.connect(_on_debugger_preview_requested)
	_debugger.sessions_changed.connect(_on_sessions_changed)
	add_debugger_plugin(_debugger)

	_dock = DockScript.new()
	_dock.preset_selected.connect(_on_preset_selected)
	_dock.refresh_presets_requested.connect(_refresh_dock_presets)
	_dock.inspect_profile_requested.connect(_open_profile_inspector)
	_dock.save_profile_requested.connect(_save_active_profile)
	_dock.bake_theme_requested.connect(_bake_theme_to_disk)
	_dock.live_preview_toggled.connect(_on_live_preview_toggled)
	_dock.panel_opacity_changed.connect(_on_dock_panel_opacity_changed)
	_dock.panel_border_opacity_changed.connect(_on_dock_panel_border_opacity_changed)
	add_control_to_bottom_panel(_dock, "UI Appearance")
	_dock.set_live_preview_enabled(_live_preview_enabled)

	add_tool_menu_item(MENU_INSPECT_PROFILE, _open_profile_inspector)
	add_tool_menu_item(MENU_BAKE_THEME, _bake_theme_to_disk)
	scene_changed.connect(_on_scene_changed)

	# Defer resource loading until the editor filesystem finishes scanning.
	set_process(DisplayServer.get_name() != "headless")
	if DisplayServer.get_name() != "headless":
		_refresh_resources.call_deferred()


func _exit_tree() -> void:
	_restore_authored_theme()
	if scene_changed.is_connected(_on_scene_changed):
		scene_changed.disconnect(_on_scene_changed)
	remove_tool_menu_item(MENU_INSPECT_PROFILE)
	remove_tool_menu_item(MENU_BAKE_THEME)
	if _profile != null and _profile.changed.is_connected(_on_profile_changed):
		_profile.changed.disconnect(_on_profile_changed)
	_profile = null
	_theme = null
	_authored_theme_state.clear()
	if _dock != null:
		remove_control_from_bottom_panel(_dock)
		_dock.queue_free()
		_dock = null
	if _debugger != null:
		remove_debugger_plugin(_debugger)
		_debugger = null


func _process(delta: float) -> void:
	_poll_elapsed += delta
	if _poll_elapsed < 0.35:
		return
	_poll_elapsed = 0.0
	_refresh_resources()


func _apply_changes() -> void:
	# Godot saves edited external resources before Play or Save. Restore the
	# authored Theme temporarily so previewing never unintentionally rewrites it.
	if _live_preview_enabled:
		_restore_authored_theme()
		if _profile != null:
			_apply_preview.call_deferred()


func _register_project_settings() -> void:
	_ensure_setting(UIAppearanceController.SETTING_PROFILE_PATH, "", TYPE_STRING, PROPERTY_HINT_FILE, "*.tres,*.res")
	_ensure_setting(UIAppearanceController.SETTING_THEME_PATH, "", TYPE_STRING, PROPERTY_HINT_FILE, "*.tres,*.res")
	_ensure_setting(UIAppearanceController.SETTING_PRESETS_DIR, "", TYPE_STRING, PROPERTY_HINT_DIR, "")
	_ensure_setting(UIAppearanceController.SETTING_LIVE_EDITOR_PREVIEW, true, TYPE_BOOL, PROPERTY_HINT_NONE, "")


func _ensure_setting(key: String, default_value: Variant, value_type: int, hint: int, hint_string: String) -> void:
	if not ProjectSettings.has_setting(key):
		ProjectSettings.set_setting(key, default_value)
	ProjectSettings.set_initial_value(key, default_value)
	ProjectSettings.add_property_info({
		"name": key,
		"type": value_type,
		"hint": hint,
		"hint_string": hint_string,
	})


func _on_scene_changed(_scene: Node) -> void:
	if DisplayServer.get_name() != "headless":
		_refresh_resources.call_deferred()


func _on_debugger_preview_requested() -> void:
	_refresh_resources()
	if _profile != null and _debugger != null:
		_debugger.publish(_profile.to_snapshot())


func _on_sessions_changed(active_count: int) -> void:
	if _dock != null:
		_dock.set_sync_status(active_count)


func _refresh_resources() -> void:
	if EditorInterface.get_resource_filesystem().is_scanning():
		return

	var theme_path := UIAppearanceController.resolve_theme_path()
	var next_theme: Theme = null
	if not theme_path.is_empty() and ResourceLoader.exists(theme_path):
		next_theme = ResourceLoader.load(theme_path) as Theme
	if next_theme != _theme:
		_restore_authored_theme()
		_theme = next_theme
		_authored_theme_state = UIAppearanceApplier.capture_theme_state(_theme) if _theme != null else {}

	var profile_path := UIAppearanceController.resolve_profile_path()
	var next_profile: UIAppearanceProfile = null
	if not profile_path.is_empty() and ResourceLoader.exists(profile_path):
		next_profile = ResourceLoader.load(profile_path) as UIAppearanceProfile

	if next_profile != _profile:
		if _profile != null and _profile.changed.is_connected(_on_profile_changed):
			_profile.changed.disconnect(_on_profile_changed)
		_profile = next_profile
		if _profile != null:
			_profile.rebind_panel_rule_signals()
			_profile.changed.connect(_on_profile_changed)
		_refresh_dock_presets()
		_refresh_dock_profile()
		if _profile != null:
			_apply_preview()


func _on_profile_changed() -> void:
	_apply_preview()
	if not _rebuilding_dock:
		_refresh_dock_profile()


func _apply_preview() -> void:
	if _profile == null:
		return
	if _live_preview_enabled and _theme != null:
		if _authored_theme_state.is_empty():
			_authored_theme_state = UIAppearanceApplier.capture_theme_state(_theme)
		UIAppearanceApplier.apply_profile(_theme, _profile)
	if _live_preview_enabled and _debugger != null:
		_debugger.publish(_profile.to_snapshot())


func _restore_authored_theme() -> void:
	if _theme != null and not _authored_theme_state.is_empty():
		UIAppearanceApplier.restore_theme_state(_theme, _authored_theme_state)


func _refresh_dock_presets() -> void:
	if _dock == null:
		return
	var presets := UIAppearanceController.list_preset_paths()
	_dock.set_presets(presets, UIAppearanceController.resolve_profile_path())


func _refresh_dock_profile() -> void:
	if _dock == null:
		return
	_rebuilding_dock = true
	_dock.refresh_profile_view(
		_profile,
		UIAppearanceController.resolve_profile_path(),
		UIAppearanceController.resolve_theme_path()
	)
	_rebuilding_dock = false


func _on_preset_selected(path: String) -> void:
	if path.is_empty() or not ResourceLoader.exists(path):
		return
	ProjectSettings.set_setting(UIAppearanceController.SETTING_PROFILE_PATH, path)
	_refresh_resources()
	if _profile != null:
		_apply_preview()


func _on_live_preview_toggled(enabled: bool) -> void:
	_live_preview_enabled = enabled
	ProjectSettings.set_setting(UIAppearanceController.SETTING_LIVE_EDITOR_PREVIEW, enabled)
	if enabled:
		_apply_preview()
	else:
		_restore_authored_theme()


func _on_dock_panel_opacity_changed(variation_name: StringName, opacity: float) -> void:
	if _profile == null:
		return
	var rule := _profile.get_panel_rule(variation_name)
	if rule == null or is_equal_approx(rule.background_opacity, opacity):
		return
	_rebuilding_dock = true
	var undo := get_undo_redo()
	undo.create_action("Change %s Opacity" % String(variation_name), UndoRedo.MERGE_ENDS, rule)
	undo.add_do_property(rule, &"background_opacity", opacity)
	undo.add_undo_property(rule, &"background_opacity", rule.background_opacity)
	undo.commit_action()
	_rebuilding_dock = false


func _on_dock_panel_border_opacity_changed(variation_name: StringName, opacity: float) -> void:
	if _profile == null:
		return
	var rule := _profile.get_panel_rule(variation_name)
	if rule == null or is_equal_approx(rule.border_opacity, opacity):
		return
	_rebuilding_dock = true
	var undo := get_undo_redo()
	undo.create_action("Change %s Border Opacity" % String(variation_name), UndoRedo.MERGE_ENDS, rule)
	undo.add_do_property(rule, &"border_opacity", opacity)
	undo.add_undo_property(rule, &"border_opacity", rule.border_opacity)
	undo.commit_action()
	_rebuilding_dock = false


func _open_profile_inspector() -> void:
	_refresh_resources()
	if _profile != null:
		EditorInterface.edit_resource(_profile)
	else:
		push_warning("UI Appearance Preview: No profile configured at %s." % UIAppearanceController.SETTING_PROFILE_PATH)


func _save_active_profile() -> void:
	if _profile == null:
		return
	var path := _profile.resource_path
	if path.is_empty():
		path = UIAppearanceController.resolve_profile_path()
	if path.is_empty():
		push_warning("UI Appearance Preview: Cannot save profile without a resource path.")
		return
	var err := ResourceSaver.save(_profile, path)
	if err == OK and _dock != null:
		_dock.set_sync_status(_debugger.get_active_session_count(), "Saved %s" % path.get_file())
	elif err != OK:
		push_error("UI Appearance Preview: Failed to save profile '%s' (error %d)." % [path, err])


func _bake_theme_to_disk() -> void:
	_refresh_resources()
	if _profile == null:
		push_warning("UI Appearance Preview: No active profile to bake.")
		return
	var theme_path := UIAppearanceController.resolve_theme_path()
	if theme_path.is_empty():
		push_warning("UI Appearance Preview: Configure ui_appearance/config/theme_path or gui/theme/custom first.")
		return
	if _theme == null:
		_theme = UIAppearanceApplier.build_theme(_profile)
	else:
		UIAppearanceApplier.apply_profile(_theme, _profile)
	var err := ResourceSaver.save(_theme, theme_path)
	if err == OK:
		_authored_theme_state = UIAppearanceApplier.capture_theme_state(_theme)
		if _dock != null:
			_dock.set_sync_status(_debugger.get_active_session_count(), "Baked %s" % theme_path.get_file())
	else:
		push_error("UI Appearance Preview: Failed to bake theme '%s' (error %d)." % [theme_path, err])
