class_name UIAppearanceController
extends Node
## Lightweight runtime controller that binds a `UIAppearanceProfile` to a `Theme`
## and receives live unsaved preview snapshots from the Godot editor debugger.
##
## Use either as an Autoload singleton (e.g. `UIAppearance`) or drop directly into
## any scene with exported `profile` and `target_theme` overrides.

const SETTING_PROFILE_PATH := "ui_appearance/config/profile_path"
const SETTING_THEME_PATH := "ui_appearance/config/theme_path"
const SETTING_PRESETS_DIR := "ui_appearance/config/presets_dir"
const SETTING_LIVE_EDITOR_PREVIEW := "ui_appearance/config/live_editor_preview"

signal profile_changed(profile: UIAppearanceProfile)
signal profile_applied(profile: UIAppearanceProfile)

## Optional explicit profile override. If unset, loads from ProjectSettings.
@export var profile: UIAppearanceProfile:
	set(value):
		if profile == value:
			return
		if profile != null and profile.changed.is_connected(apply_now):
			profile.changed.disconnect(apply_now)
		profile = value
		if profile != null:
			profile.rebind_panel_rule_signals()
			if not profile.changed.is_connected(apply_now):
				profile.changed.connect(apply_now)
		profile_changed.emit(profile)

## Optional explicit Theme override. If unset, loads `ui_appearance/config/theme_path`
## or falls back to `gui/theme/custom`.
@export var target_theme: Theme

## If true, auto-resolves profile and theme from ProjectSettings on `_ready()`.
@export var auto_load_from_project_settings := true

## If true, connects to EngineDebugger when running from the editor to receive live previews.
@export var listen_to_editor_preview := true

var _preview_revision := -1
var _owns_debugger_capture := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if auto_load_from_project_settings:
		_resolve_defaults()
	if profile != null:
		apply_now()
	if listen_to_editor_preview and EngineDebugger.is_active() and not EngineDebugger.has_capture(&"ui_appearance"):
		EngineDebugger.register_message_capture(&"ui_appearance", _capture_preview)
		_owns_debugger_capture = true
		EngineDebugger.send_message("ui_appearance:ready", [])


func _resolve_defaults() -> void:
	if target_theme == null:
		var theme_path := resolve_theme_path()
		if not theme_path.is_empty() and ResourceLoader.exists(theme_path):
			target_theme = ResourceLoader.load(theme_path) as Theme
	if profile == null:
		var profile_path := resolve_profile_path()
		var loaded: UIAppearanceProfile = null
		if not profile_path.is_empty() and ResourceLoader.exists(profile_path):
			loaded = ResourceLoader.load(profile_path) as UIAppearanceProfile
		if loaded != null:
			profile = loaded.duplicate_profile()
		else:
			profile = UIAppearanceProfile.create_default()


static func resolve_profile_path() -> String:
	return String(ProjectSettings.get_setting(SETTING_PROFILE_PATH, "")).strip_edges()


static func resolve_theme_path() -> String:
	var configured := String(ProjectSettings.get_setting(SETTING_THEME_PATH, "")).strip_edges()
	if not configured.is_empty():
		return configured
	return String(ProjectSettings.get_setting("gui/theme/custom", "")).strip_edges()


static func resolve_presets_dir() -> String:
	return String(ProjectSettings.get_setting(SETTING_PRESETS_DIR, "")).strip_edges()


## Lists `.tres` UIAppearanceProfile paths inside `presets_dir` using export-safe `ResourceLoader.list_directory()`.
static func list_preset_paths(directory: String = "") -> PackedStringArray:
	var folder := directory if not directory.is_empty() else resolve_presets_dir()
	var results := PackedStringArray()
	if folder.is_empty():
		return results
	var normalized := folder.rstrip("/")
	var entries := ResourceLoader.list_directory(normalized)
	entries.sort()
	for entry in entries:
		var name := entry.trim_suffix(".remap")
		if name.ends_with(".tres"):
			var full_path := "%s/%s" % [normalized, name]
			if not results.has(full_path):
				results.append(full_path)
	return results


func get_active_profile() -> UIAppearanceProfile:
	return profile


func get_target_theme() -> Theme:
	return target_theme


## Hot-swaps the active appearance profile at runtime and repaints the Theme immediately.
## By default clones `new_profile` so runtime slider edits do not mutate cached preset assets.
func set_profile(new_profile: UIAppearanceProfile, duplicate_for_runtime: bool = true) -> void:
	if new_profile == null:
		return
	profile = new_profile.duplicate_profile() if duplicate_for_runtime else new_profile
	apply_now()


## Loads a `.tres` profile resource by path and applies it immediately.
func load_profile_from_path(path: String, duplicate_for_runtime: bool = true) -> bool:
	if path.is_empty() or not ResourceLoader.exists(path):
		return false
	var loaded := ResourceLoader.load(path) as UIAppearanceProfile
	if loaded == null:
		return false
	set_profile(loaded, duplicate_for_runtime)
	return true


## Live-updates one panel group's background opacity at runtime.
func set_panel_opacity(variation_name: StringName, opacity: float) -> bool:
	if profile == null:
		return false
	return profile.set_panel_opacity(variation_name, opacity)


## Live-updates one panel group's border opacity at runtime.
func set_panel_border_opacity(variation_name: StringName, opacity: float) -> bool:
	if profile == null:
		return false
	return profile.set_panel_border_opacity(variation_name, opacity)


## Live-updates any color property on the active profile by property name.
func set_palette_color(property_name: StringName, color: Color) -> bool:
	if profile == null:
		return false
	if not UIAppearanceProfile.SCALAR_SNAPSHOT_KEYS.has(property_name):
		return false
	var current: Variant = profile.get(property_name)
	if not (current is Color):
		return false
	profile.set(property_name, color)
	return true


func apply_now() -> void:
	if target_theme == null or profile == null:
		return
	UIAppearanceApplier.apply_profile(target_theme, profile)
	profile_applied.emit(profile)


func _capture_preview(message: String, data: Array) -> bool:
	if message != "preview" or data.size() != 2 or not (data[0] is int) or not (data[1] is Dictionary):
		return false
	if apply_preview_snapshot(data[0], data[1]):
		EngineDebugger.send_message("ui_appearance:applied", [_preview_revision, profile.to_snapshot()])
	return true


## Applies a versioned snapshot from the editor debugger.
## Monotonic revision guard ensures out-of-order debugger bursts never overwrite newer edits.
func apply_preview_snapshot(revision: int, snapshot: Dictionary) -> bool:
	if revision <= _preview_revision:
		return false
	if profile == null:
		profile = UIAppearanceProfile.create_default()
	if not profile.apply_snapshot(snapshot):
		return false
	_preview_revision = revision
	return true


func _exit_tree() -> void:
	if profile != null and profile.changed.is_connected(apply_now):
		profile.changed.disconnect(apply_now)
	if _owns_debugger_capture and EngineDebugger.has_capture(&"ui_appearance"):
		EngineDebugger.unregister_message_capture(&"ui_appearance")
	_owns_debugger_capture = false
