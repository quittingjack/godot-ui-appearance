extends Control
## Interactive showcase for Godot UI Appearance Preview.
##
## Demonstrates live preset switching, per-panel-group opacity overrides, and
## palette color tweaking at runtime, while staying synchronized with unsaved
## Godot Inspector edits received via EditorDebuggerPlugin.

const PRESET_PATHS := [
	"res://demo/profiles/warm_slate.tres",
	"res://demo/profiles/parchment_workshop.tres",
	"res://demo/profiles/cyber_neon.tres",
]

@onready var _preset_option: OptionButton = %PresetOption
@onready var _active_badge: Label = %ActiveProfileBadge
@onready var _sliders_box: VBoxContainer = %OpacitySlidersBox
@onready var _surface_picker: ColorPickerButton = %SurfaceColorPicker
@onready var _accent_picker: ColorPickerButton = %AccentColorPicker
@onready var _primary_btn_picker: ColorPickerButton = %PrimaryBtnColorPicker
@onready var _danger_btn_picker: ColorPickerButton = %DangerBtnColorPicker
@onready var _header_text_picker: ColorPickerButton = %HeaderTextColorPicker
@onready var _button_opacity_slider: HSlider = %ButtonOpacitySlider
@onready var _button_opacity_value: Label = %ButtonOpacityValue
@onready var _corner_radius_slider: HSlider = %CornerRadiusSlider
@onready var _corner_radius_value: Label = %CornerRadiusValue
@onready var _reset_button: Button = %ResetPresetButton
@onready var _action_feedback: Label = %ActionFeedbackLabel
@onready var _live_summary: Label = %LiveSummaryLabel
@onready var _glass_hud_check: CheckBox = %SampleCheck
@onready var _demo_tabs: TabBar = %DemoTabBar

var _preset_paths: PackedStringArray = PackedStringArray()
var _current_preset_path := ""
var _syncing_controls := false
var _panel_sliders: Dictionary = {} # StringName -> [HSlider, Label]


func _ready() -> void:
	_populate_presets()
	_connect_controls()
	if UIAppearance != null:
		UIAppearance.profile_applied.connect(_on_profile_applied)
		_sync_controls_from_profile(UIAppearance.get_active_profile())


func _populate_presets() -> void:
	_preset_paths = UIAppearanceController.list_preset_paths()
	if _preset_paths.is_empty():
		for fallback_path in PRESET_PATHS:
			if ResourceLoader.exists(fallback_path):
				_preset_paths.append(fallback_path)

	_preset_option.clear()
	var active_path := UIAppearanceController.resolve_profile_path()
	var selected_idx := 0
	for i in _preset_paths.size():
		var path := _preset_paths[i]
		var res := ResourceLoader.load(path) as UIAppearanceProfile
		var label := res.profile_name if res != null and not res.profile_name.is_empty() else path.get_file().get_basename().capitalize()
		_preset_option.add_item(label, i)
		if path == active_path:
			selected_idx = i
	if _preset_paths.size() > 0:
		_current_preset_path = _preset_paths[selected_idx]
		_preset_option.select(selected_idx)


func _connect_controls() -> void:
	_preset_option.item_selected.connect(_on_preset_selected)
	_surface_picker.color_changed.connect(func(c: Color): _apply_color(&"surface_color", c))
	_accent_picker.color_changed.connect(func(c: Color): _apply_color(&"accent_color", c))
	_primary_btn_picker.color_changed.connect(func(c: Color): _apply_color(&"primary_button_color", c))
	_danger_btn_picker.color_changed.connect(func(c: Color): _apply_color(&"danger_button_color", c))
	_header_text_picker.color_changed.connect(func(c: Color): _apply_color(&"header_text_color", c))
	_button_opacity_slider.value_changed.connect(_on_button_opacity_changed)
	_corner_radius_slider.value_changed.connect(_on_corner_radius_changed)
	_reset_button.pressed.connect(_on_reset_pressed)

	var confirm_btn := get_node_or_null("%ConfirmActionButton") as Button
	if confirm_btn != null:
		confirm_btn.pressed.connect(func(): _action_feedback.text = "Primary action confirmed with live theme.")
	var secondary_btn := get_node_or_null("%SecondaryActionButton") as Button
	if secondary_btn != null:
		secondary_btn.pressed.connect(func(): _action_feedback.text = "Standard action triggered.")
	var danger_btn := get_node_or_null("%DangerActionButton") as Button
	if danger_btn != null:
		danger_btn.pressed.connect(func(): _action_feedback.text = "Danger action previewed (no destructive effect).")
	if _glass_hud_check != null:
		_glass_hud_check.toggled.connect(_on_glass_hud_toggled)
	if _demo_tabs != null:
		_demo_tabs.tab_changed.connect(_on_tab_changed)


func _on_preset_selected(index: int) -> void:
	if _syncing_controls or index < 0 or index >= _preset_paths.size():
		return
	select_preset_by_path(_preset_paths[index])


func select_preset_by_path(path: String) -> bool:
	if UIAppearance == null or not UIAppearance.load_profile_from_path(path, true):
		return false
	_current_preset_path = path
	_action_feedback.text = "Loaded preset: %s" % UIAppearance.get_active_profile().profile_name
	return true


func _on_reset_pressed() -> void:
	if not _current_preset_path.is_empty():
		select_preset_by_path(_current_preset_path)
		_action_feedback.text = "Reset preset to saved defaults."


func _apply_color(property_name: StringName, color: Color) -> void:
	if _syncing_controls or UIAppearance == null:
		return
	UIAppearance.set_palette_color(property_name, color)


func _on_button_opacity_changed(value: float) -> void:
	_button_opacity_value.text = "%d%%" % int(round(value * 100.0))
	if _syncing_controls or UIAppearance == null:
		return
	var active := UIAppearance.get_active_profile()
	if active != null:
		active.button_opacity = value


func _on_corner_radius_changed(value: float) -> void:
	var radius := int(round(value))
	_corner_radius_value.text = "%d px" % radius
	if _syncing_controls or UIAppearance == null:
		return
	var active := UIAppearance.get_active_profile()
	if active != null:
		active.corner_radius = radius


func _on_glass_hud_toggled(enabled: bool) -> void:
	if _syncing_controls or UIAppearance == null:
		return
	UIAppearance.set_panel_opacity(&"HudPanel", 0.38 if enabled else 0.96)
	_action_feedback.text = "Glass HUD %s (HudPanel opacity %d%%)." % [
		"enabled" if enabled else "disabled",
		38 if enabled else 96,
	]


func _on_tab_changed(tab: int) -> void:
	var labels := ["Overview", "Button States", "Panel Alpha Summary"]
	if tab >= 0 and tab < labels.size():
		_action_feedback.text = "Active tab: %s (styled via TabBar theme)." % labels[tab]


func _on_profile_applied(profile: UIAppearanceProfile) -> void:
	_sync_controls_from_profile(profile)


func _sync_controls_from_profile(profile: UIAppearanceProfile) -> void:
	if profile == null:
		return
	_syncing_controls = true
	_active_badge.text = "Profile: %s" % profile.profile_name
	_surface_picker.color = profile.surface_color
	_accent_picker.color = profile.accent_color
	_primary_btn_picker.color = profile.primary_button_color
	_danger_btn_picker.color = profile.danger_button_color
	_header_text_picker.color = profile.header_text_color
	_button_opacity_slider.value = profile.button_opacity
	_button_opacity_value.text = "%d%%" % int(round(profile.button_opacity * 100.0))
	_corner_radius_slider.value = float(profile.corner_radius)
	_corner_radius_value.text = "%d px" % profile.corner_radius
	_sync_panel_opacity_sliders(profile)
	var hud_rule := profile.get_panel_rule(&"HudPanel")
	if _glass_hud_check != null and hud_rule != null:
		_glass_hud_check.button_pressed = hud_rule.background_opacity < 0.85
	_update_live_summary(profile)
	_syncing_controls = false


func _update_live_summary(profile: UIAppearanceProfile) -> void:
	if _live_summary == null or profile == null:
		return
	var parts := PackedStringArray()
	for rule in profile.panel_groups:
		if rule == null:
			continue
		var short_name := String(rule.variation_name).trim_suffix("Panel")
		parts.append("%s: %d%%" % [short_name, int(round(rule.background_opacity * 100.0))])
	_live_summary.text = "Live Panel Opacity — " + "  |  ".join(parts)


func _sync_panel_opacity_sliders(profile: UIAppearanceProfile) -> void:
	var needs_rebuild := _panel_sliders.size() != profile.panel_groups.size()
	if not needs_rebuild:
		for rule in profile.panel_groups:
			if rule == null or not _panel_sliders.has(rule.variation_name):
				needs_rebuild = true
				break

	if needs_rebuild:
		_panel_sliders.clear()
		for child in _sliders_box.get_children():
			child.queue_free()
		for rule in profile.panel_groups:
			if rule == null:
				continue
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			_sliders_box.add_child(row)

			var name_label := Label.new()
			name_label.text = String(rule.variation_name).trim_suffix("Panel")
			name_label.custom_minimum_size = Vector2(74.0, 0.0)
			row.add_child(name_label)

			var slider := HSlider.new()
			slider.min_value = 0.0
			slider.max_value = 1.0
			slider.step = 0.01
			slider.value = rule.background_opacity
			slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(slider)

			var pct := Label.new()
			pct.text = "%3d%%" % int(round(rule.background_opacity * 100.0))
			pct.custom_minimum_size = Vector2(44.0, 0.0)
			pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			row.add_child(pct)

			var variation := rule.variation_name
			slider.value_changed.connect(func(v: float):
				pct.text = "%3d%%" % int(round(v * 100.0))
				if not _syncing_controls and UIAppearance != null:
					UIAppearance.set_panel_opacity(variation, v)
			)
			_panel_sliders[variation] = [slider, pct]
	else:
		for rule in profile.panel_groups:
			if rule == null:
				continue
			var pair: Array = _panel_sliders[rule.variation_name]
			var slider := pair[0] as HSlider
			var pct := pair[1] as Label
			slider.value = rule.background_opacity
			pct.text = "%3d%%" % int(round(rule.background_opacity * 100.0))
