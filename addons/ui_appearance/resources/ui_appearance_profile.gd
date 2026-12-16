@tool
class_name UIAppearanceProfile
extends Resource
## Reusable UI theme palette and per-panel-group opacity profile.
##
## Edit any property in the Godot Inspector (or at runtime) to immediately emit
## `changed` and update both the 2D editor viewport and any running game session.

const SCALAR_SNAPSHOT_KEYS: Array[StringName] = [
	&"profile_name",
	&"surface_color",
	&"surface_elevated_color",
	&"surface_inset_color",
	&"border_color",
	&"shadow_color",
	&"separator_color",
	&"separator_opacity",
	&"default_panel_opacity",
	&"default_border_opacity",
	&"default_shadow_opacity",
	&"text_color",
	&"text_muted_color",
	&"header_text_color",
	&"accent_color",
	&"header_accent_color",
	&"danger_color",
	&"success_color",
	&"button_color",
	&"button_hover_color",
	&"button_pressed_color",
	&"button_border_color",
	&"button_text_color",
	&"primary_button_color",
	&"primary_button_hover_color",
	&"primary_button_pressed_color",
	&"primary_button_text_color",
	&"danger_button_color",
	&"danger_button_hover_color",
	&"danger_button_pressed_color",
	&"danger_button_text_color",
	&"button_opacity",
	&"button_hover_opacity",
	&"button_pressed_opacity",
	&"button_disabled_opacity",
	&"button_border_opacity",
	&"corner_radius",
	&"border_width",
]

@export var profile_name: String = "Default":
	set(value):
		if profile_name == value:
			return
		profile_name = value
		emit_changed()

@export_group("Palette")
## Primary surface color for standard panels and HUD containers.
@export_color_no_alpha var surface_color := Color(0.118, 0.145, 0.192):
	set(value):
		var rgb := Color(value, 1.0)
		if surface_color.is_equal_approx(rgb):
			return
		surface_color = rgb
		emit_changed()

## Elevated surface color for modals, popups, tooltips, and cards.
@export_color_no_alpha var surface_elevated_color := Color(0.157, 0.192, 0.251):
	set(value):
		var rgb := Color(value, 1.0)
		if surface_elevated_color.is_equal_approx(rgb):
			return
		surface_elevated_color = rgb
		emit_changed()

## Recessed background color for inputs, progress tracks, and sliders.
@export_color_no_alpha var surface_inset_color := Color(0.078, 0.098, 0.133):
	set(value):
		var rgb := Color(value, 1.0)
		if surface_inset_color.is_equal_approx(rgb):
			return
		surface_inset_color = rgb
		emit_changed()

## Shared outline color for panels, inputs, and cards.
@export_color_no_alpha var border_color := Color(0.322, 0.396, 0.498):
	set(value):
		var rgb := Color(value, 1.0)
		if border_color.is_equal_approx(rgb):
			return
		border_color = rgb
		emit_changed()

## Shadow color used under elevated panels and dialogs.
@export_color_no_alpha var shadow_color := Color(0.024, 0.035, 0.059):
	set(value):
		var rgb := Color(value, 1.0)
		if shadow_color.is_equal_approx(rgb):
			return
		shadow_color = rgb
		emit_changed()

## Color for horizontal and vertical separators.
@export_color_no_alpha var separator_color := Color(0.451, 0.533, 0.647):
	set(value):
		var rgb := Color(value, 1.0)
		if separator_color.is_equal_approx(rgb):
			return
		separator_color = rgb
		emit_changed()

## Separator opacity (0.0 = invisible, 1.0 = solid).
@export_range(0.0, 1.0, 0.01) var separator_opacity: float = 0.45:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(separator_opacity, clamped):
			return
		separator_opacity = clamped
		emit_changed()

## Default background opacity for untagged Panel / PanelContainer controls.
@export_range(0.0, 1.0, 0.01) var default_panel_opacity: float = 0.90:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(default_panel_opacity, clamped):
			return
		default_panel_opacity = clamped
		emit_changed()

## Default border opacity for untagged Panel / PanelContainer controls.
@export_range(0.0, 1.0, 0.01) var default_border_opacity: float = 0.90:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(default_border_opacity, clamped):
			return
		default_border_opacity = clamped
		emit_changed()

## Default shadow opacity for untagged Panel / PanelContainer controls.
@export_range(0.0, 1.0, 0.01) var default_shadow_opacity: float = 0.28:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(default_shadow_opacity, clamped):
			return
		default_shadow_opacity = clamped
		emit_changed()

@export_group("Typography & Accents")
## Primary body copy color for labels, inputs, and checkboxes.
@export_color_no_alpha var text_color := Color(0.922, 0.945, 0.976):
	set(value):
		var rgb := Color(value, 1.0)
		if text_color.is_equal_approx(rgb):
			return
		text_color = rgb
		emit_changed()

## Secondary / caption / placeholder text color.
@export_color_no_alpha var text_muted_color := Color(0.620, 0.690, 0.780):
	set(value):
		var rgb := Color(value, 1.0)
		if text_muted_color.is_equal_approx(rgb):
			return
		text_muted_color = rgb
		emit_changed()

## Foreground color for HeaderTitle labels and header bands.
@export_color_no_alpha var header_text_color := Color(0.996, 0.969, 0.902):
	set(value):
		var rgb := Color(value, 1.0)
		if header_text_color.is_equal_approx(rgb):
			return
		header_text_color = rgb
		emit_changed()

## Primary brand/highlight accent used for progress fills, sliders, focus rings, and accent labels.
@export_color_no_alpha var accent_color := Color(0.941, 0.690, 0.286):
	set(value):
		var rgb := Color(value, 1.0)
		if accent_color.is_equal_approx(rgb):
			return
		accent_color = rgb
		emit_changed()

## Background fill color for HeaderBand strips.
@export_color_no_alpha var header_accent_color := Color(0.200, 0.278, 0.388):
	set(value):
		var rgb := Color(value, 1.0)
		if header_accent_color.is_equal_approx(rgb):
			return
		header_accent_color = rgb
		emit_changed()

## Semantic danger/alert accent color.
@export_color_no_alpha var danger_color := Color(0.906, 0.369, 0.349):
	set(value):
		var rgb := Color(value, 1.0)
		if danger_color.is_equal_approx(rgb):
			return
		danger_color = rgb
		emit_changed()

## Semantic success/completion accent color.
@export_color_no_alpha var success_color := Color(0.365, 0.784, 0.549):
	set(value):
		var rgb := Color(value, 1.0)
		if success_color.is_equal_approx(rgb):
			return
		success_color = rgb
		emit_changed()

@export_group("Buttons")
@export_subgroup("Standard Button", "button_")
@export_color_no_alpha var button_color := Color(0.220, 0.275, 0.353):
	set(value):
		var rgb := Color(value, 1.0)
		if button_color.is_equal_approx(rgb):
			return
		button_color = rgb
		emit_changed()

@export_color_no_alpha var button_hover_color := Color(0.282, 0.349, 0.443):
	set(value):
		var rgb := Color(value, 1.0)
		if button_hover_color.is_equal_approx(rgb):
			return
		button_hover_color = rgb
		emit_changed()

@export_color_no_alpha var button_pressed_color := Color(0.165, 0.208, 0.275):
	set(value):
		var rgb := Color(value, 1.0)
		if button_pressed_color.is_equal_approx(rgb):
			return
		button_pressed_color = rgb
		emit_changed()

@export_color_no_alpha var button_border_color := Color(0.420, 0.506, 0.620):
	set(value):
		var rgb := Color(value, 1.0)
		if button_border_color.is_equal_approx(rgb):
			return
		button_border_color = rgb
		emit_changed()

@export_color_no_alpha var button_text_color := Color(0.945, 0.961, 0.984):
	set(value):
		var rgb := Color(value, 1.0)
		if button_text_color.is_equal_approx(rgb):
			return
		button_text_color = rgb
		emit_changed()

@export_subgroup("Primary Button", "primary_button_")
@export_color_no_alpha var primary_button_color := Color(0.239, 0.635, 0.549):
	set(value):
		var rgb := Color(value, 1.0)
		if primary_button_color.is_equal_approx(rgb):
			return
		primary_button_color = rgb
		emit_changed()

@export_color_no_alpha var primary_button_hover_color := Color(0.298, 0.725, 0.631):
	set(value):
		var rgb := Color(value, 1.0)
		if primary_button_hover_color.is_equal_approx(rgb):
			return
		primary_button_hover_color = rgb
		emit_changed()

@export_color_no_alpha var primary_button_pressed_color := Color(0.184, 0.514, 0.443):
	set(value):
		var rgb := Color(value, 1.0)
		if primary_button_pressed_color.is_equal_approx(rgb):
			return
		primary_button_pressed_color = rgb
		emit_changed()

@export_color_no_alpha var primary_button_text_color := Color(0.055, 0.114, 0.110):
	set(value):
		var rgb := Color(value, 1.0)
		if primary_button_text_color.is_equal_approx(rgb):
			return
		primary_button_text_color = rgb
		emit_changed()

@export_subgroup("Danger Button", "danger_button_")
@export_color_no_alpha var danger_button_color := Color(0.769, 0.275, 0.275):
	set(value):
		var rgb := Color(value, 1.0)
		if danger_button_color.is_equal_approx(rgb):
			return
		danger_button_color = rgb
		emit_changed()

@export_color_no_alpha var danger_button_hover_color := Color(0.863, 0.349, 0.349):
	set(value):
		var rgb := Color(value, 1.0)
		if danger_button_hover_color.is_equal_approx(rgb):
			return
		danger_button_hover_color = rgb
		emit_changed()

@export_color_no_alpha var danger_button_pressed_color := Color(0.620, 0.208, 0.208):
	set(value):
		var rgb := Color(value, 1.0)
		if danger_button_pressed_color.is_equal_approx(rgb):
			return
		danger_button_pressed_color = rgb
		emit_changed()

@export_color_no_alpha var danger_button_text_color := Color(0.996, 0.961, 0.957):
	set(value):
		var rgb := Color(value, 1.0)
		if danger_button_text_color.is_equal_approx(rgb):
			return
		danger_button_text_color = rgb
		emit_changed()

@export_subgroup("Shared Button Opacity", "button_")
@export_range(0.0, 1.0, 0.01) var button_opacity: float = 0.96:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(button_opacity, clamped):
			return
		button_opacity = clamped
		emit_changed()

@export_range(0.0, 1.0, 0.01) var button_hover_opacity: float = 1.0:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(button_hover_opacity, clamped):
			return
		button_hover_opacity = clamped
		emit_changed()

@export_range(0.0, 1.0, 0.01) var button_pressed_opacity: float = 1.0:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(button_pressed_opacity, clamped):
			return
		button_pressed_opacity = clamped
		emit_changed()

@export_range(0.0, 1.0, 0.01) var button_disabled_opacity: float = 0.45:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(button_disabled_opacity, clamped):
			return
		button_disabled_opacity = clamped
		emit_changed()

@export_range(0.0, 1.0, 0.01) var button_border_opacity: float = 0.90:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(button_border_opacity, clamped):
			return
		button_border_opacity = clamped
		emit_changed()

@export_group("Geometry")
## Corner radius applied to flat StyleBoxes unless overridden by a panel rule.
@export_range(0, 24, 1, "suffix:px") var corner_radius: int = 8:
	set(value):
		var clamped := clampi(value, 0, 24)
		if corner_radius == clamped:
			return
		corner_radius = clamped
		emit_changed()

## Border stroke thickness for panels, buttons, and inputs.
@export_range(0, 6, 1, "suffix:px") var border_width: int = 2:
	set(value):
		var clamped := clampi(value, 0, 6)
		if border_width == clamped:
			return
		border_width = clamped
		emit_changed()

@export_group("Panel Groups")
## Independent opacity and fill rules mapped by Theme Type Variation name.
@export var panel_groups: Array[UIPanelGroupRule] = []:
	set(value):
		_disconnect_rule_signals()
		panel_groups = value
		_connect_rule_signals()
		emit_changed()

var _bound_rules: Array[UIPanelGroupRule] = []


func _disconnect_rule_signals() -> void:
	for rule in _bound_rules:
		if is_instance_valid(rule) and rule.changed.is_connected(_on_rule_changed):
			rule.changed.disconnect(_on_rule_changed)
	_bound_rules.clear()


func _connect_rule_signals() -> void:
	for rule in panel_groups:
		if rule != null and not rule.changed.is_connected(_on_rule_changed):
			rule.changed.connect(_on_rule_changed)
			_bound_rules.append(rule)


func _on_rule_changed() -> void:
	emit_changed()


## Ensures all current entries in `panel_groups` forward their `changed` signal
## to this profile. Call after directly mutating `panel_groups` via `.append()`.
func rebind_panel_rule_signals() -> void:
	_disconnect_rule_signals()
	_connect_rule_signals()


func add_panel_rule(rule: UIPanelGroupRule) -> void:
	if rule == null:
		return
	var next := panel_groups.duplicate()
	next.append(rule)
	panel_groups = next


func get_panel_rule(variation_name: StringName) -> UIPanelGroupRule:
	for rule in panel_groups:
		if rule != null and rule.variation_name == variation_name:
			return rule
	return null


func set_panel_opacity(variation_name: StringName, opacity: float) -> bool:
	var rule := get_panel_rule(variation_name)
	if rule == null:
		return false
	rule.background_opacity = opacity
	return true


func set_panel_border_opacity(variation_name: StringName, opacity: float) -> bool:
	var rule := get_panel_rule(variation_name)
	if rule == null:
		return false
	rule.border_opacity = opacity
	return true


## Produces a plain-data Dictionary safe to send over EngineDebugger / EditorDebuggerPlugin IPC.
func to_snapshot() -> Dictionary:
	var result := {}
	for key in SCALAR_SNAPSHOT_KEYS:
		result[String(key)] = get(key)
	var serialized_rules: Array = []
	for rule in panel_groups:
		if rule != null:
			serialized_rules.append(rule.to_snapshot())
	result["panel_groups"] = serialized_rules
	return result


## Applies a snapshot dictionary in memory without touching disk resources.
## Returns false without modifying this profile if the payload is invalid.
func apply_snapshot(snapshot: Dictionary) -> bool:
	if snapshot.is_empty():
		return false
	var current := to_snapshot()
	for key: String in current:
		if key == "panel_groups":
			continue
		if not snapshot.has(key) or typeof(snapshot[key]) != typeof(current[key]):
			return false
	if not snapshot.has("panel_groups") or not (snapshot["panel_groups"] is Array):
		return false
	var incoming_rules: Array = snapshot["panel_groups"]
	var parsed_rules: Array[UIPanelGroupRule] = []
	for entry in incoming_rules:
		if not (entry is Dictionary):
			return false
		var parsed := UIPanelGroupRule.from_snapshot(entry)
		if parsed == null:
			return false
		parsed_rules.append(parsed)

	set_block_signals(true)
	for key in SCALAR_SNAPSHOT_KEYS:
		set(key, snapshot[String(key)])

	var can_update_in_place := parsed_rules.size() == panel_groups.size()
	if can_update_in_place:
		for i in parsed_rules.size():
			if panel_groups[i] == null or panel_groups[i].variation_name != parsed_rules[i].variation_name:
				can_update_in_place = false
				break
	if can_update_in_place:
		for i in parsed_rules.size():
			panel_groups[i].set_block_signals(true)
			panel_groups[i].apply_snapshot(incoming_rules[i])
			panel_groups[i].set_block_signals(false)
		rebind_panel_rule_signals()
	else:
		panel_groups = parsed_rules

	set_block_signals(false)
	emit_changed()
	return true


## Returns a deep independent copy of this profile (including duplicated panel rules).
func duplicate_profile() -> UIAppearanceProfile:
	var copy := UIAppearanceProfile.new()
	copy.apply_snapshot(to_snapshot())
	return copy


## Creates a ready-to-use profile pre-populated with common panel groups.
static func create_default() -> UIAppearanceProfile:
	var profile := UIAppearanceProfile.new()
	profile.profile_name = "Warm Slate"
	profile.panel_groups = [
		UIPanelGroupRule.create(&"HudPanel", UIPanelGroupRule.ColorRole.SURFACE, 0.78, 0.85, 0.25, Vector2(14.0, 10.0)),
		UIPanelGroupRule.create(&"SidebarPanel", UIPanelGroupRule.ColorRole.SURFACE, 0.90, 0.90, 0.30, Vector2(16.0, 14.0)),
		UIPanelGroupRule.create(&"ModalPanel", UIPanelGroupRule.ColorRole.ELEVATED, 0.96, 1.00, 0.45, Vector2(20.0, 16.0)),
		UIPanelGroupRule.create(&"TooltipPanel", UIPanelGroupRule.ColorRole.ELEVATED, 0.98, 1.00, 0.40, Vector2(12.0, 10.0), &"TooltipPanel"),
		UIPanelGroupRule.create(&"AlertPanel", UIPanelGroupRule.ColorRole.CUSTOM, 0.92, 1.00, 0.35, Vector2(16.0, 12.0), &"PanelContainer", Color(0.247, 0.196, 0.114)),
	]
	return profile
