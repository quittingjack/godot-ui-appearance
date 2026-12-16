@tool
class_name UIAppearanceApplier
extends RefCounted
## Builds and live-updates Godot `Theme` resources in-place from a `UIAppearanceProfile`.
##
## Updating styleboxes and theme colors in-place means every Control using the Theme
## in the 2D editor viewport and the running game repaints immediately without
## reloading scenes or replacing Theme object references.

const BUTTON_STATES: Array[StringName] = [&"normal", &"hover", &"pressed", &"disabled", &"focus"]
const BUTTON_FONT_COLORS: Array[StringName] = [
	&"font_color",
	&"font_hover_color",
	&"font_pressed_color",
	&"font_focus_color",
	&"font_hover_pressed_color",
	&"font_disabled_color",
]


static func build_theme(profile: UIAppearanceProfile) -> Theme:
	var effective := profile if profile != null else UIAppearanceProfile.create_default()
	var theme := Theme.new()
	theme.default_font_size = 15
	apply_profile(theme, effective)
	return theme


static func apply_profile(theme: Theme, profile: UIAppearanceProfile) -> void:
	if theme == null or profile == null:
		return
	_apply_typography(theme, profile)
	_apply_base_panels(theme, profile)
	_apply_header_band(theme, profile)
	_apply_buttons(theme, profile)
	_apply_inputs_and_bars(theme, profile)
	_apply_separators(theme, profile)
	_apply_panel_groups(theme, profile)


static func _apply_typography(theme: Theme, profile: UIAppearanceProfile) -> void:
	_set_color(theme, &"font_color", &"Label", profile.text_color)
	_set_color(theme, &"default_color", &"RichTextLabel", profile.text_color)

	_ensure_variation(theme, &"HeaderTitle", &"Label")
	_set_color(theme, &"font_color", &"HeaderTitle", profile.header_text_color)
	_set_font_size(theme, &"font_size", &"HeaderTitle", 19)

	_ensure_variation(theme, &"HeaderMutedLabel", &"Label")
	_set_color(theme, &"font_color", &"HeaderMutedLabel", Color(profile.header_text_color, 0.78))
	_set_font_size(theme, &"font_size", &"HeaderMutedLabel", 13)

	_ensure_variation(theme, &"SectionTitle", &"Label")
	_set_color(theme, &"font_color", &"SectionTitle", profile.text_color)
	_set_font_size(theme, &"font_size", &"SectionTitle", 16)

	_ensure_variation(theme, &"MutedLabel", &"Label")
	_set_color(theme, &"font_color", &"MutedLabel", profile.text_muted_color)
	_set_font_size(theme, &"font_size", &"MutedLabel", 13)

	_ensure_variation(theme, &"AccentLabel", &"Label")
	_set_color(theme, &"font_color", &"AccentLabel", profile.accent_color)
	_set_font_size(theme, &"font_size", &"AccentLabel", 14)

	_ensure_variation(theme, &"DangerLabel", &"Label")
	_set_color(theme, &"font_color", &"DangerLabel", profile.danger_color)
	_set_font_size(theme, &"font_size", &"DangerLabel", 14)

	_ensure_variation(theme, &"SuccessLabel", &"Label")
	_set_color(theme, &"font_color", &"SuccessLabel", profile.success_color)
	_set_font_size(theme, &"font_size", &"SuccessLabel", 14)

	_set_color(theme, &"font_color", &"TooltipLabel", profile.text_color)
	_set_font_size(theme, &"font_size", &"TooltipLabel", 13)


static func _apply_base_panels(theme: Theme, profile: UIAppearanceProfile) -> void:
	var surface_bg := Color(profile.surface_color, profile.default_panel_opacity)
	var border := Color(profile.border_color, profile.default_border_opacity)
	var shadow := Color(profile.shadow_color, profile.default_shadow_opacity)
	for panel_type: StringName in [&"Panel", &"PanelContainer"]:
		var style := _ensure_flat_stylebox(theme, &"panel", panel_type)
		_configure_flat(
			style,
			surface_bg,
			border,
			profile.border_width,
			profile.corner_radius,
			Vector2(14.0, 12.0),
			shadow,
			6 if profile.default_shadow_opacity > 0.0 else 0,
			Vector2(0.0, 3.0)
		)

	var elevated_bg := Color(profile.surface_elevated_color, 0.96)
	var elevated_shadow := Color(profile.shadow_color, 0.40)
	for popup_type: StringName in [&"PopupPanel", &"AcceptDialog", &"PopupMenu"]:
		var popup_style := _ensure_flat_stylebox(theme, &"panel", popup_type)
		_configure_flat(
			popup_style,
			elevated_bg,
			Color(profile.border_color, 1.0),
			profile.border_width,
			profile.corner_radius,
			Vector2(12.0, 10.0),
			elevated_shadow,
			8,
			Vector2(0.0, 4.0)
		)

	# Default TooltipPanel (may be refined further if a TooltipPanel rule exists in panel_groups).
	var tooltip_style := _ensure_flat_stylebox(theme, &"panel", &"TooltipPanel")
	_configure_flat(
		tooltip_style,
		Color(profile.surface_elevated_color, 0.98),
		Color(profile.border_color, 1.0),
		profile.border_width,
		maxi(4, profile.corner_radius - 2),
		Vector2(12.0, 10.0),
		elevated_shadow,
		6,
		Vector2(0.0, 3.0)
	)

	var menu_hover := _ensure_flat_stylebox(theme, &"hover", &"PopupMenu")
	_configure_flat(menu_hover, Color(profile.accent_color, 0.25), Color.TRANSPARENT, 0, maxi(2, profile.corner_radius - 3), Vector2(8.0, 4.0), Color.TRANSPARENT, 0, Vector2.ZERO)
	_set_color(theme, &"font_color", &"PopupMenu", profile.text_color)
	_set_color(theme, &"font_hover_color", &"PopupMenu", profile.text_color)
	_set_color(theme, &"font_disabled_color", &"PopupMenu", profile.text_muted_color)


static func _apply_header_band(theme: Theme, profile: UIAppearanceProfile) -> void:
	_ensure_variation(theme, &"HeaderBand", &"PanelContainer")
	var style := _ensure_flat_stylebox(theme, &"panel", &"HeaderBand")
	var radius := maxi(0, profile.corner_radius - 1)
	_configure_flat(
		style,
		Color(profile.header_accent_color, 1.0),
		Color(profile.border_color, 0.85),
		mini(profile.border_width, 2),
		radius,
		Vector2(14.0, 9.0),
		Color.TRANSPARENT,
		0,
		Vector2.ZERO
	)


static func _apply_buttons(theme: Theme, profile: UIAppearanceProfile) -> void:
	_ensure_variation(theme, &"PrimaryButton", &"Button")
	_ensure_variation(theme, &"DangerButton", &"Button")

	var button_specs := {
		&"Button": [profile.button_color, profile.button_hover_color, profile.button_pressed_color, profile.button_border_color, profile.button_text_color],
		&"OptionButton": [profile.button_color, profile.button_hover_color, profile.button_pressed_color, profile.button_border_color, profile.button_text_color],
		&"PrimaryButton": [profile.primary_button_color, profile.primary_button_hover_color, profile.primary_button_pressed_color, profile.primary_button_color.darkened(0.28), profile.primary_button_text_color],
		&"DangerButton": [profile.danger_button_color, profile.danger_button_hover_color, profile.danger_button_pressed_color, profile.danger_button_color.darkened(0.28), profile.danger_button_text_color],
	}

	var btn_radius := maxi(0, profile.corner_radius - 2)
	for variation: StringName in button_specs:
		var spec: Array = button_specs[variation]
		var normal_rgb: Color = spec[0]
		var hover_rgb: Color = spec[1]
		var pressed_rgb: Color = spec[2]
		var border_rgb: Color = spec[3]
		var text_rgb: Color = spec[4]

		for state in BUTTON_STATES:
			var fill_rgb := normal_rgb
			var fill_alpha := profile.button_opacity
			var border_alpha := profile.button_border_opacity
			var draw_border_rgb := border_rgb
			var width := profile.border_width
			if state == &"hover":
				fill_rgb = hover_rgb
				fill_alpha = profile.button_hover_opacity
			elif state == &"pressed":
				fill_rgb = pressed_rgb
				fill_alpha = profile.button_pressed_opacity
			elif state == &"disabled":
				fill_alpha = profile.button_disabled_opacity
				border_alpha = profile.button_border_opacity * 0.45
			elif state == &"focus":
				fill_alpha = 0.0
				draw_border_rgb = profile.accent_color
				border_alpha = 1.0
				width = maxi(2, profile.border_width)

			var existing := theme.get_stylebox(state, variation) if theme.has_stylebox(state, variation) else null
			if existing is StyleBoxTexture:
				var tex_box := existing as StyleBoxTexture
				var target_mod := Color(1.0, 1.0, 1.0, fill_alpha)
				if not tex_box.modulate_color.is_equal_approx(target_mod):
					tex_box.modulate_color = target_mod
			else:
				var flat := _ensure_flat_stylebox(theme, state, variation)
				_configure_flat(
					flat,
					Color(fill_rgb, fill_alpha),
					Color(draw_border_rgb, border_alpha),
					width,
					btn_radius,
					Vector2(14.0, 8.0),
					Color.TRANSPARENT,
					0,
					Vector2.ZERO
				)
				if state == &"focus":
					flat.draw_center = false
					flat.expand_margin_left = 2.0
					flat.expand_margin_top = 2.0
					flat.expand_margin_right = 2.0
					flat.expand_margin_bottom = 2.0
				else:
					flat.draw_center = true
					flat.expand_margin_left = 0.0
					flat.expand_margin_top = 0.0
					flat.expand_margin_right = 0.0
					flat.expand_margin_bottom = 0.0

		for font_key in BUTTON_FONT_COLORS:
			var alpha := 0.48 if font_key == &"font_disabled_color" else 1.0
			_set_color(theme, font_key, variation, Color(text_rgb, alpha))


static func _apply_inputs_and_bars(theme: Theme, profile: UIAppearanceProfile) -> void:
	var ctrl_radius := maxi(0, profile.corner_radius - 2)
	for edit_type: StringName in [&"LineEdit", &"TextEdit"]:
		var normal := _ensure_flat_stylebox(theme, &"normal", edit_type)
		_configure_flat(normal, Color(profile.surface_inset_color, 0.95), Color(profile.border_color, 0.9), profile.border_width, ctrl_radius, Vector2(10.0, 7.0), Color.TRANSPARENT, 0, Vector2.ZERO)
		var focus := _ensure_flat_stylebox(theme, &"focus", edit_type)
		_configure_flat(focus, Color(profile.surface_inset_color, 1.0), Color(profile.accent_color, 1.0), maxi(2, profile.border_width), ctrl_radius, Vector2(10.0, 7.0), Color.TRANSPARENT, 0, Vector2.ZERO)
		var readonly_box := _ensure_flat_stylebox(theme, &"read_only", edit_type)
		_configure_flat(readonly_box, Color(profile.surface_inset_color, 0.55), Color(profile.border_color, 0.45), profile.border_width, ctrl_radius, Vector2(10.0, 7.0), Color.TRANSPARENT, 0, Vector2.ZERO)
		_set_color(theme, &"font_color", edit_type, profile.text_color)
		_set_color(theme, &"font_placeholder_color", edit_type, profile.text_muted_color)
		_set_color(theme, &"font_selected_color", edit_type, profile.text_color)
		_set_color(theme, &"font_uneditable_color", edit_type, profile.text_muted_color)
		_set_color(theme, &"caret_color", edit_type, profile.accent_color)
		_set_color(theme, &"selection_color", edit_type, Color(profile.accent_color, 0.35))

	# ProgressBar
	var pb_bg := _ensure_flat_stylebox(theme, &"background", &"ProgressBar")
	_configure_flat(pb_bg, Color(profile.surface_inset_color, 0.95), Color(profile.border_color, 0.85), mini(profile.border_width, 2), ctrl_radius, Vector2(4.0, 3.0), Color.TRANSPARENT, 0, Vector2.ZERO)
	var pb_fill := _ensure_flat_stylebox(theme, &"fill", &"ProgressBar")
	_configure_flat(pb_fill, Color(profile.accent_color, 1.0), Color.TRANSPARENT, 0, maxi(0, ctrl_radius - 1), Vector2.ZERO, Color.TRANSPARENT, 0, Vector2.ZERO)
	_set_color(theme, &"font_color", &"ProgressBar", profile.header_text_color)
	_set_color(theme, &"font_outline_color", &"ProgressBar", profile.shadow_color)
	_set_constant(theme, &"outline_size", &"ProgressBar", 3)

	# HSlider
	var slider_bg := _ensure_flat_stylebox(theme, &"slider", &"HSlider")
	_configure_flat(slider_bg, Color(profile.surface_inset_color, 0.95), Color(profile.border_color, 0.85), 1, 4, Vector2(0.0, 4.0), Color.TRANSPARENT, 0, Vector2.ZERO)
	var slider_fill := _ensure_flat_stylebox(theme, &"grabber_area", &"HSlider")
	_configure_flat(slider_fill, Color(profile.accent_color, 0.92), Color.TRANSPARENT, 0, 4, Vector2(0.0, 4.0), Color.TRANSPARENT, 0, Vector2.ZERO)
	var slider_fill_hi := _ensure_flat_stylebox(theme, &"grabber_area_highlight", &"HSlider")
	_configure_flat(slider_fill_hi, Color(profile.accent_color.lightened(0.14), 1.0), Color.TRANSPARENT, 0, 4, Vector2(0.0, 4.0), Color.TRANSPARENT, 0, Vector2.ZERO)

	# CheckBox
	for font_key in BUTTON_FONT_COLORS:
		var alpha := 0.45 if font_key == &"font_disabled_color" else 1.0
		_set_color(theme, font_key, &"CheckBox", Color(profile.text_color, alpha))

	# TabBar
	var tab_sel := _ensure_flat_stylebox(theme, &"tab_selected", &"TabBar")
	_configure_flat(tab_sel, Color(profile.surface_elevated_color, 1.0), Color(profile.accent_color, 1.0), profile.border_width, ctrl_radius, Vector2(12.0, 6.0), Color.TRANSPARENT, 0, Vector2.ZERO)
	var tab_hov := _ensure_flat_stylebox(theme, &"tab_hovered", &"TabBar")
	_configure_flat(tab_hov, Color(profile.button_hover_color, 0.85), Color(profile.border_color, 0.85), 1, ctrl_radius, Vector2(12.0, 6.0), Color.TRANSPARENT, 0, Vector2.ZERO)
	var tab_unsel := _ensure_flat_stylebox(theme, &"tab_unselected", &"TabBar")
	_configure_flat(tab_unsel, Color(profile.surface_inset_color, 0.70), Color(profile.border_color, 0.55), 1, ctrl_radius, Vector2(12.0, 6.0), Color.TRANSPARENT, 0, Vector2.ZERO)
	_set_color(theme, &"font_selected_color", &"TabBar", profile.text_color)
	_set_color(theme, &"font_hovered_color", &"TabBar", profile.text_color)
	_set_color(theme, &"font_unselected_color", &"TabBar", profile.text_muted_color)


static func _apply_separators(theme: Theme, profile: UIAppearanceProfile) -> void:
	var sep_color := Color(profile.separator_color, profile.separator_opacity)
	var h_sep := _ensure_line_stylebox(theme, &"separator", &"HSeparator", false)
	if not h_sep.color.is_equal_approx(sep_color):
		h_sep.color = sep_color
	h_sep.thickness = 2

	var v_sep := _ensure_line_stylebox(theme, &"separator", &"VSeparator", true)
	if not v_sep.color.is_equal_approx(sep_color):
		v_sep.color = sep_color
	v_sep.thickness = 2


static func _apply_panel_groups(theme: Theme, profile: UIAppearanceProfile) -> void:
	for rule in profile.panel_groups:
		if rule == null or rule.variation_name == &"":
			continue
		var target_type := rule.variation_name
		if rule.base_type != &"" and rule.base_type != target_type:
			_ensure_variation(theme, target_type, rule.base_type)

		var bg_rgb := rule.resolve_background_rgb(profile)
		var bg := Color(bg_rgb, rule.background_opacity)
		var border := Color(profile.border_color, rule.border_opacity)
		var shadow := Color(profile.shadow_color, rule.shadow_opacity)
		var radius := rule.corner_radius_override if rule.corner_radius_override >= 0 else profile.corner_radius

		var existing := theme.get_stylebox(&"panel", target_type) if theme.has_stylebox(&"panel", target_type) else null
		if existing is StyleBoxTexture:
			var tex_box := existing as StyleBoxTexture
			var mod := Color(1.0, 1.0, 1.0, rule.background_opacity)
			if not tex_box.modulate_color.is_equal_approx(mod):
				tex_box.modulate_color = mod
		else:
			var panel_style := _ensure_flat_stylebox(theme, &"panel", target_type)
			_configure_flat(
				panel_style,
				bg,
				border,
				profile.border_width,
				radius,
				rule.content_margin,
				shadow,
				8 if rule.shadow_opacity > 0.0 else 0,
				Vector2(0.0, 4.0)
			)

		# Optional per-panel header title variation: `<VariationName>HeaderTitle`.
		var header_label_var := StringName(String(target_type) + "HeaderTitle")
		_ensure_variation(theme, header_label_var, &"HeaderTitle")
		var header_fg := rule.header_text_color if rule.override_header_text_color else profile.header_text_color
		_set_color(theme, &"font_color", header_label_var, header_fg)
		_set_font_size(theme, &"font_size", header_label_var, 18)


## Captures the authored state of a Theme so editor live-preview can restore it
## right before Godot saves external resources on disk.
static func capture_theme_state(theme: Theme) -> Dictionary:
	var state := {
		"types": {},
	}
	if theme == null:
		return state
	var types_map: Dictionary = state["types"]
	for type_name: String in theme.get_type_list():
		var type_sn := StringName(type_name)
		var entry := {
			"variation_base": theme.get_type_variation_base(type_sn),
			"colors": {},
			"font_sizes": {},
			"constants": {},
			"styleboxes": {},
		}
		for color_name: String in theme.get_color_list(type_sn):
			entry["colors"][StringName(color_name)] = theme.get_color(color_name, type_sn)
		for size_name: String in theme.get_font_size_list(type_sn):
			entry["font_sizes"][StringName(size_name)] = theme.get_font_size(size_name, type_sn)
		for const_name: String in theme.get_constant_list(type_sn):
			entry["constants"][StringName(const_name)] = theme.get_constant(const_name, type_sn)
		for box_name: String in theme.get_stylebox_list(type_sn):
			var box := theme.get_stylebox(box_name, type_sn)
			entry["styleboxes"][StringName(box_name)] = _snapshot_stylebox(box)
		types_map[type_sn] = entry
	return state


## Restores a Theme back to a previously captured authored state in-place.
static func restore_theme_state(theme: Theme, state: Dictionary) -> void:
	if theme == null or not state.has("types"):
		return
	var types_map: Dictionary = state["types"]

	# Remove types that were only added during live preview.
	for current_type: String in theme.get_type_list():
		var current_sn := StringName(current_type)
		if not types_map.has(current_sn):
			theme.clear_type_variation(current_sn)
			for c: String in theme.get_color_list(current_sn):
				theme.clear_color(c, current_sn)
			for s: String in theme.get_font_size_list(current_sn):
				theme.clear_font_size(s, current_sn)
			for k: String in theme.get_constant_list(current_sn):
				theme.clear_constant(k, current_sn)
			for b: String in theme.get_stylebox_list(current_sn):
				theme.clear_stylebox(b, current_sn)

	for type_sn: StringName in types_map:
		var entry: Dictionary = types_map[type_sn]
		var base: StringName = entry["variation_base"]
		if base != &"":
			_ensure_variation(theme, type_sn, base)
		var saved_colors: Dictionary = entry["colors"]
		for c_name: String in theme.get_color_list(type_sn):
			if not saved_colors.has(StringName(c_name)):
				theme.clear_color(c_name, type_sn)
		for c_sn: StringName in saved_colors:
			_set_color(theme, c_sn, type_sn, saved_colors[c_sn])

		var saved_sizes: Dictionary = entry["font_sizes"]
		for s_name: String in theme.get_font_size_list(type_sn):
			if not saved_sizes.has(StringName(s_name)):
				theme.clear_font_size(s_name, type_sn)
		for s_sn: StringName in saved_sizes:
			_set_font_size(theme, s_sn, type_sn, saved_sizes[s_sn])

		var saved_consts: Dictionary = entry["constants"]
		for k_name: String in theme.get_constant_list(type_sn):
			if not saved_consts.has(StringName(k_name)):
				theme.clear_constant(k_name, type_sn)
		for k_sn: StringName in saved_consts:
			_set_constant(theme, k_sn, type_sn, saved_consts[k_sn])

		var saved_boxes: Dictionary = entry["styleboxes"]
		for b_name: String in theme.get_stylebox_list(type_sn):
			if not saved_boxes.has(StringName(b_name)):
				theme.clear_stylebox(b_name, type_sn)
		for b_sn: StringName in saved_boxes:
			var snap: Dictionary = saved_boxes[b_sn]
			var box := theme.get_stylebox(b_sn, type_sn) if theme.has_stylebox(b_sn, type_sn) else null
			_restore_stylebox(theme, b_sn, type_sn, box, snap)


static func _snapshot_stylebox(box: StyleBox) -> Dictionary:
	if box is StyleBoxFlat:
		var flat := box as StyleBoxFlat
		return {
			"kind": "flat",
			"bg_color": flat.bg_color,
			"border_color": flat.border_color,
			"draw_center": flat.draw_center,
			"border_widths": [flat.border_width_left, flat.border_width_top, flat.border_width_right, flat.border_width_bottom],
			"corner_radii": [flat.corner_radius_top_left, flat.corner_radius_top_right, flat.corner_radius_bottom_right, flat.corner_radius_bottom_left],
			"content_margins": [flat.content_margin_left, flat.content_margin_top, flat.content_margin_right, flat.content_margin_bottom],
			"expand_margins": [flat.expand_margin_left, flat.expand_margin_top, flat.expand_margin_right, flat.expand_margin_bottom],
			"shadow_color": flat.shadow_color,
			"shadow_size": flat.shadow_size,
			"shadow_offset": flat.shadow_offset,
		}
	if box is StyleBoxLine:
		var line := box as StyleBoxLine
		return {
			"kind": "line",
			"color": line.color,
			"thickness": line.thickness,
			"vertical": line.vertical,
		}
	if box is StyleBoxTexture:
		var tex := box as StyleBoxTexture
		return {
			"kind": "texture",
			"modulate_color": tex.modulate_color,
		}
	return {"kind": "other", "resource": box.duplicate(true) if box != null else null}


static func _restore_stylebox(theme: Theme, item: StringName, type_sn: StringName, box: StyleBox, snap: Dictionary) -> void:
	match snap.get("kind", ""):
		"flat":
			var flat := box as StyleBoxFlat
			if flat == null:
				flat = StyleBoxFlat.new()
				theme.set_stylebox(item, type_sn, flat)
			flat.bg_color = snap["bg_color"]
			flat.border_color = snap["border_color"]
			flat.draw_center = snap["draw_center"]
			var bw: Array = snap["border_widths"]
			flat.border_width_left = bw[0]
			flat.border_width_top = bw[1]
			flat.border_width_right = bw[2]
			flat.border_width_bottom = bw[3]
			var cr: Array = snap["corner_radii"]
			flat.corner_radius_top_left = cr[0]
			flat.corner_radius_top_right = cr[1]
			flat.corner_radius_bottom_right = cr[2]
			flat.corner_radius_bottom_left = cr[3]
			var cm: Array = snap["content_margins"]
			flat.content_margin_left = cm[0]
			flat.content_margin_top = cm[1]
			flat.content_margin_right = cm[2]
			flat.content_margin_bottom = cm[3]
			var em: Array = snap["expand_margins"]
			flat.expand_margin_left = em[0]
			flat.expand_margin_top = em[1]
			flat.expand_margin_right = em[2]
			flat.expand_margin_bottom = em[3]
			flat.shadow_color = snap["shadow_color"]
			flat.shadow_size = snap["shadow_size"]
			flat.shadow_offset = snap["shadow_offset"]
		"line":
			var line := box as StyleBoxLine
			if line == null:
				line = StyleBoxLine.new()
				theme.set_stylebox(item, type_sn, line)
			line.color = snap["color"]
			line.thickness = snap["thickness"]
			line.vertical = snap["vertical"]
		"texture":
			var tex := box as StyleBoxTexture
			if tex != null:
				tex.modulate_color = snap["modulate_color"]
		"other":
			if snap.get("resource") != null:
				theme.set_stylebox(item, type_sn, snap["resource"])


static func _ensure_variation(theme: Theme, variation: StringName, base_type: StringName) -> void:
	if theme.get_type_variation_base(variation) != base_type:
		theme.set_type_variation(variation, base_type)


static func _ensure_flat_stylebox(theme: Theme, item: StringName, type_name: StringName) -> StyleBoxFlat:
	if theme.has_stylebox(item, type_name):
		var existing := theme.get_stylebox(item, type_name) as StyleBoxFlat
		if existing != null:
			return existing
	var style := StyleBoxFlat.new()
	theme.set_stylebox(item, type_name, style)
	return style


static func _ensure_line_stylebox(theme: Theme, item: StringName, type_name: StringName, vertical: bool) -> StyleBoxLine:
	if theme.has_stylebox(item, type_name):
		var existing := theme.get_stylebox(item, type_name) as StyleBoxLine
		if existing != null:
			existing.vertical = vertical
			return existing
	var style := StyleBoxLine.new()
	style.vertical = vertical
	theme.set_stylebox(item, type_name, style)
	return style


static func _configure_flat(
		style: StyleBoxFlat,
		bg: Color,
		border: Color,
		border_width: int,
		radius: int,
		margin: Vector2,
		shadow: Color,
		shadow_size: int,
		shadow_offset: Vector2
) -> void:
	if not style.bg_color.is_equal_approx(bg):
		style.bg_color = bg
	if not style.border_color.is_equal_approx(border):
		style.border_color = border
	if style.border_width_left != border_width \
			or style.border_width_top != border_width \
			or style.border_width_right != border_width \
			or style.border_width_bottom != border_width:
		style.set_border_width_all(border_width)
	if style.corner_radius_top_left != radius \
			or style.corner_radius_top_right != radius \
			or style.corner_radius_bottom_right != radius \
			or style.corner_radius_bottom_left != radius:
		style.set_corner_radius_all(radius)
	if not is_equal_approx(style.content_margin_left, margin.x) \
			or not is_equal_approx(style.content_margin_right, margin.x):
		style.content_margin_left = margin.x
		style.content_margin_right = margin.x
	if not is_equal_approx(style.content_margin_top, margin.y) \
			or not is_equal_approx(style.content_margin_bottom, margin.y):
		style.content_margin_top = margin.y
		style.content_margin_bottom = margin.y
	if not style.shadow_color.is_equal_approx(shadow):
		style.shadow_color = shadow
	if style.shadow_size != shadow_size:
		style.shadow_size = shadow_size
	if not style.shadow_offset.is_equal_approx(shadow_offset):
		style.shadow_offset = shadow_offset


static func _set_color(theme: Theme, item: StringName, type_name: StringName, color: Color) -> void:
	if not theme.has_color(item, type_name) or not theme.get_color(item, type_name).is_equal_approx(color):
		theme.set_color(item, type_name, color)


static func _set_font_size(theme: Theme, item: StringName, type_name: StringName, size: int) -> void:
	if not theme.has_font_size(item, type_name) or theme.get_font_size(item, type_name) != size:
		theme.set_font_size(item, type_name, size)


static func _set_constant(theme: Theme, item: StringName, type_name: StringName, value: int) -> void:
	if not theme.has_constant(item, type_name) or theme.get_constant(item, type_name) != value:
		theme.set_constant(item, type_name, value)
