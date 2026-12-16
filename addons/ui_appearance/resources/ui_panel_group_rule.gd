@tool
class_name UIPanelGroupRule
extends Resource
## Reusable per-panel-group styling rule inside a UIAppearanceProfile.
##
## Assign `variation_name` as the `theme_type_variation` on any PanelContainer,
## Panel, or PopupPanel to control its fill color role, opacity, border opacity,
## shadow opacity, margins, and optional header text contrast independently.

enum ColorRole {
	SURFACE = 0,
	ELEVATED = 1,
	INSET = 2,
	HEADER_ACCENT = 3,
	CUSTOM = 4,
}

## Theme type or variation name targeted by this rule (e.g. "HudPanel", "ModalPanel", "TooltipPanel").
@export var variation_name: StringName = &"HudPanel":
	set(value):
		if variation_name == value:
			return
		variation_name = value
		emit_changed()

## Base Godot Control type for the variation (ignored if equal to variation_name).
@export var base_type: StringName = &"PanelContainer":
	set(value):
		if base_type == value:
			return
		base_type = value
		emit_changed()

## Which palette color feeds this panel group's background fill.
@export_enum("Surface", "Elevated", "Inset", "Header Accent", "Custom") var color_role: int = ColorRole.SURFACE:
	set(value):
		var clamped := clampi(value, ColorRole.SURFACE, ColorRole.CUSTOM)
		if color_role == clamped:
			return
		color_role = clamped
		emit_changed()

## Custom RGB background color used when `color_role` is set to Custom.
@export_color_no_alpha var custom_background_color := Color(0.16, 0.22, 0.29):
	set(value):
		var rgb := Color(value, 1.0)
		if custom_background_color.is_equal_approx(rgb):
			return
		custom_background_color = rgb
		emit_changed()

## Panel background opacity (0.0 = fully transparent, 1.0 = fully opaque).
@export_range(0.0, 1.0, 0.01) var background_opacity: float = 0.90:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(background_opacity, clamped):
			return
		background_opacity = clamped
		emit_changed()

## Panel border opacity (0.0 = hidden border, 1.0 = full border color).
@export_range(0.0, 1.0, 0.01) var border_opacity: float = 0.95:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(border_opacity, clamped):
			return
		border_opacity = clamped
		emit_changed()

## Drop shadow opacity multiplier for this panel group.
@export_range(0.0, 1.0, 0.01) var shadow_opacity: float = 0.30:
	set(value):
		var clamped := clampf(value, 0.0, 1.0)
		if is_equal_approx(shadow_opacity, clamped):
			return
		shadow_opacity = clamped
		emit_changed()

## Optional override for `<variation_name>HeaderTitle` Label foreground color.
@export var override_header_text_color := false:
	set(value):
		if override_header_text_color == value:
			return
		override_header_text_color = value
		emit_changed()

@export_color_no_alpha var header_text_color := Color(0.98, 0.97, 0.94):
	set(value):
		var rgb := Color(value, 1.0)
		if header_text_color.is_equal_approx(rgb):
			return
		header_text_color = rgb
		emit_changed()

## Inner content padding (x = left/right, y = top/bottom) in pixels.
@export var content_margin := Vector2(14.0, 12.0):
	set(value):
		var clamped := Vector2(maxf(0.0, value.x), maxf(0.0, value.y))
		if content_margin.is_equal_approx(clamped):
			return
		content_margin = clamped
		emit_changed()

## Corner radius override in pixels (-1 inherits the profile's global `corner_radius`).
@export_range(-1, 32, 1) var corner_radius_override: int = -1:
	set(value):
		var clamped := maxi(-1, value)
		if corner_radius_override == clamped:
			return
		corner_radius_override = clamped
		emit_changed()


static func create(
		p_variation_name: StringName,
		p_role: int = ColorRole.SURFACE,
		p_bg_opacity: float = 0.90,
		p_border_opacity: float = 0.95,
		p_shadow_opacity: float = 0.30,
		p_margin := Vector2(14.0, 12.0),
		p_base_type: StringName = &"PanelContainer",
		p_custom_color := Color(0.16, 0.22, 0.29)
) -> UIPanelGroupRule:
	var rule := UIPanelGroupRule.new()
	rule.variation_name = p_variation_name
	rule.base_type = p_base_type
	rule.color_role = p_role
	rule.custom_background_color = p_custom_color
	rule.background_opacity = p_bg_opacity
	rule.border_opacity = p_border_opacity
	rule.shadow_opacity = p_shadow_opacity
	rule.content_margin = p_margin
	return rule


func resolve_background_rgb(profile: Resource) -> Color:
	match color_role:
		ColorRole.ELEVATED:
			return Color(profile.get("surface_elevated_color"), 1.0)
		ColorRole.INSET:
			return Color(profile.get("surface_inset_color"), 1.0)
		ColorRole.HEADER_ACCENT:
			return Color(profile.get("header_accent_color"), 1.0)
		ColorRole.CUSTOM:
			return Color(custom_background_color, 1.0)
		_:
			return Color(profile.get("surface_color"), 1.0)


func to_snapshot() -> Dictionary:
	return {
		"variation_name": String(variation_name),
		"base_type": String(base_type),
		"color_role": color_role,
		"custom_background_color": custom_background_color,
		"background_opacity": background_opacity,
		"border_opacity": border_opacity,
		"shadow_opacity": shadow_opacity,
		"override_header_text_color": override_header_text_color,
		"header_text_color": header_text_color,
		"content_margin": content_margin,
		"corner_radius_override": corner_radius_override,
	}


func apply_snapshot(data: Dictionary) -> bool:
	var expected := to_snapshot()
	for key: String in expected:
		if not data.has(key) or typeof(data[key]) != typeof(expected[key]):
			return false
	set_block_signals(true)
	variation_name = StringName(String(data["variation_name"]))
	base_type = StringName(String(data["base_type"]))
	color_role = int(data["color_role"])
	custom_background_color = data["custom_background_color"]
	background_opacity = float(data["background_opacity"])
	border_opacity = float(data["border_opacity"])
	shadow_opacity = float(data["shadow_opacity"])
	override_header_text_color = bool(data["override_header_text_color"])
	header_text_color = data["header_text_color"]
	content_margin = data["content_margin"]
	corner_radius_override = int(data["corner_radius_override"])
	set_block_signals(false)
	emit_changed()
	return true


static func from_snapshot(data: Dictionary) -> UIPanelGroupRule:
	var rule := UIPanelGroupRule.new()
	if not rule.apply_snapshot(data):
		return null
	return rule
