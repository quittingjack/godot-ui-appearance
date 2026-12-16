@tool
extends PanelContainer
## Bottom editor panel for UI Appearance Preview.
##
## Offers one-click preset switching, live preview toggling, per-panel-group
## opacity sliders (wired to Godot's native UndoRedo), profile inspection,
## saving, theme baking, and live running-session sync status.

signal preset_selected(path: String)
signal refresh_presets_requested
signal inspect_profile_requested
signal save_profile_requested
signal bake_theme_requested
signal live_preview_toggled(enabled: bool)
signal panel_opacity_changed(variation_name: StringName, opacity: float)
signal panel_border_opacity_changed(variation_name: StringName, opacity: float)

var _preset_option: OptionButton
var _live_toggle: CheckButton
var _status_label: Label
var _profile_path_label: Label
var _rules_list: VBoxContainer
var _preset_paths: PackedStringArray = PackedStringArray()
var _suppress_signals := false


func _init() -> void:
	name = "UIAppearanceDock"
	custom_minimum_size = Vector2(0.0, 175.0)
	_build_ui()


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	# Toolbar row
	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 8)
	root.add_child(toolbar)

	var preset_caption := Label.new()
	preset_caption.text = "Preset:"
	toolbar.add_child(preset_caption)

	_preset_option = OptionButton.new()
	_preset_option.custom_minimum_size = Vector2(180.0, 0.0)
	_preset_option.item_selected.connect(_on_preset_item_selected)
	toolbar.add_child(_preset_option)

	var refresh_btn := Button.new()
	refresh_btn.text = "Refresh"
	refresh_btn.tooltip_text = "Rescan presets directory for .tres UIAppearanceProfile resources"
	refresh_btn.pressed.connect(func(): refresh_presets_requested.emit())
	toolbar.add_child(refresh_btn)

	toolbar.add_child(VSeparator.new())

	var inspect_btn := Button.new()
	inspect_btn.text = "Inspect Profile"
	inspect_btn.tooltip_text = "Open the active UIAppearanceProfile in the Godot Inspector"
	inspect_btn.pressed.connect(func(): inspect_profile_requested.emit())
	toolbar.add_child(inspect_btn)

	var save_btn := Button.new()
	save_btn.text = "Save Profile"
	save_btn.tooltip_text = "Save the active UIAppearanceProfile .tres file to disk"
	save_btn.pressed.connect(func(): save_profile_requested.emit())
	toolbar.add_child(save_btn)

	var bake_btn := Button.new()
	bake_btn.text = "Bake Theme"
	bake_btn.tooltip_text = "Write the current profile styling directly into the target Theme .tres file"
	bake_btn.pressed.connect(func(): bake_theme_requested.emit())
	toolbar.add_child(bake_btn)

	toolbar.add_child(VSeparator.new())

	_live_toggle = CheckButton.new()
	_live_toggle.text = "Live Preview"
	_live_toggle.button_pressed = true
	_live_toggle.tooltip_text = "Toggle live 2D editor and running-game preview on or off"
	_live_toggle.toggled.connect(_on_live_toggled)
	toolbar.add_child(_live_toggle)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toolbar.add_child(spacer)

	_status_label = Label.new()
	_status_label.text = "Live Sync: idle"
	toolbar.add_child(_status_label)

	# Subtitle / active paths
	_profile_path_label = Label.new()
	_profile_path_label.text = "Active Profile: (none)"
	_profile_path_label.add_theme_font_size_override("font_size", 12)
	root.add_child(_profile_path_label)

	root.add_child(HSeparator.new())

	# Scrollable per-panel-group opacity controls
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_rules_list = VBoxContainer.new()
	_rules_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rules_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_rules_list)


func set_presets(paths: PackedStringArray, active_path: String) -> void:
	_suppress_signals = true
	_preset_paths = paths
	_preset_option.clear()
	if paths.is_empty():
		_preset_option.add_item("(No presets found)")
		_preset_option.disabled = true
	else:
		_preset_option.disabled = false
		var selected_index := 0
		for i in paths.size():
			var p := paths[i]
			var label := p.get_file().get_basename().replace("_", " ").capitalize()
			_preset_option.add_item(label, i)
			_preset_option.set_item_tooltip(i, p)
			if p == active_path:
				selected_index = i
		_preset_option.select(selected_index)
	_suppress_signals = false


func set_live_preview_enabled(enabled: bool) -> void:
	_suppress_signals = true
	_live_toggle.button_pressed = enabled
	_suppress_signals = false


func set_sync_status(session_count: int, message: String = "") -> void:
	if not message.is_empty():
		_status_label.text = message
	elif session_count > 0:
		_status_label.text = "Live Sync: %d running session%s" % [session_count, "" if session_count == 1 else "s"]
	else:
		_status_label.text = "Live Sync: waiting for game"


func refresh_profile_view(profile: UIAppearanceProfile, profile_path: String, theme_path: String) -> void:
	var p_name := profile.profile_name if profile != null else "(none)"
	_profile_path_label.text = "Profile: %s (%s)  |  Theme: %s" % [
		p_name,
		profile_path if not profile_path.is_empty() else "unsaved",
		theme_path if not theme_path.is_empty() else "(none)",
	]
	for child in _rules_list.get_children():
		child.queue_free()

	if profile == null:
		var empty := Label.new()
		empty.text = "Assign a UIAppearanceProfile in Project Settings -> ui_appearance/config/profile_path."
		_rules_list.add_child(empty)
		return

	if profile.panel_groups.is_empty():
		var none_label := Label.new()
		none_label.text = "No panel group rules yet. Click 'Inspect Profile' to add UIPanelGroupRule entries."
		_rules_list.add_child(none_label)
		return

	_suppress_signals = true
	for rule in profile.panel_groups:
		if rule == null:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		_rules_list.add_child(row)

		var swatch := ColorRect.new()
		swatch.custom_minimum_size = Vector2(20.0, 20.0)
		swatch.color = Color(rule.resolve_background_rgb(profile), rule.background_opacity)
		row.add_child(swatch)

		var name_lbl := Label.new()
		name_lbl.text = String(rule.variation_name)
		name_lbl.custom_minimum_size = Vector2(130.0, 0.0)
		row.add_child(name_lbl)

		var bg_cap := Label.new()
		bg_cap.text = "Fill Opacity"
		row.add_child(bg_cap)

		var bg_slider := HSlider.new()
		bg_slider.min_value = 0.0
		bg_slider.max_value = 1.0
		bg_slider.step = 0.01
		bg_slider.value = rule.background_opacity
		bg_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bg_slider.custom_minimum_size = Vector2(110.0, 0.0)
		row.add_child(bg_slider)

		var bg_pct := Label.new()
		bg_pct.text = "%3d%%" % int(round(rule.background_opacity * 100.0))
		bg_pct.custom_minimum_size = Vector2(44.0, 0.0)
		row.add_child(bg_pct)

		var border_cap := Label.new()
		border_cap.text = "Border"
		row.add_child(border_cap)

		var border_slider := HSlider.new()
		border_slider.min_value = 0.0
		border_slider.max_value = 1.0
		border_slider.step = 0.01
		border_slider.value = rule.border_opacity
		border_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		border_slider.custom_minimum_size = Vector2(90.0, 0.0)
		row.add_child(border_slider)

		var border_pct := Label.new()
		border_pct.text = "%3d%%" % int(round(rule.border_opacity * 100.0))
		border_pct.custom_minimum_size = Vector2(44.0, 0.0)
		row.add_child(border_pct)

		var var_name := rule.variation_name
		bg_slider.value_changed.connect(func(v: float):
			bg_pct.text = "%3d%%" % int(round(v * 100.0))
			swatch.color.a = v
			if not _suppress_signals:
				panel_opacity_changed.emit(var_name, v)
		)
		border_slider.value_changed.connect(func(v: float):
			border_pct.text = "%3d%%" % int(round(v * 100.0))
			if not _suppress_signals:
				panel_border_opacity_changed.emit(var_name, v)
		)
	_suppress_signals = false


func _on_preset_item_selected(index: int) -> void:
	if _suppress_signals or index < 0 or index >= _preset_paths.size():
		return
	preset_selected.emit(_preset_paths[index])


func _on_live_toggled(enabled: bool) -> void:
	if _suppress_signals:
		return
	live_preview_toggled.emit(enabled)
