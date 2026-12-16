extends Node
## Automated verification suite for Godot UI Appearance Preview.
##
## Run headless:
##   godot --headless --path . res://tests/test_ui_appearance.tscn --quit-after 600

var _passed := 0
var _failed := 0


func _ready() -> void:
	print("=== UI Appearance Preview Automated Tests ===")
	_test_theme_generation()
	_test_per_panel_opacity_isolation()
	_test_color_roles_and_header_override()
	_test_subresource_change_propagation()
	_test_in_place_palette_and_geometry_updates()
	_test_snapshot_roundtrip_and_validation()
	_test_controller_live_reload_and_revision_guard()
	_test_authored_theme_capture_and_restore()
	_test_builtin_presets_integrity()
	await _test_demo_scene_integration()

	print("=== Summary: %d passed, %d failed ===" % [_passed, _failed])
	print("UI APPEARANCE TESTS %s" % ("OK" if _failed == 0 else "FAILED"))
	get_tree().quit(0 if _failed == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  PASS: %s" % label)
	else:
		_failed += 1
		push_error("FAIL: %s" % label)
		print("  FAIL: %s" % label)


func _test_theme_generation() -> void:
	var profile := UIAppearanceProfile.create_default()
	var theme := UIAppearanceApplier.build_theme(profile)

	_check(theme != null, "build_theme returns a valid Theme")
	_check(theme.has_stylebox(&"panel", &"PanelContainer"), "Theme includes base PanelContainer stylebox")
	_check(theme.has_stylebox(&"normal", &"Button"), "Theme includes standard Button normal stylebox")
	_check(theme.has_stylebox(&"normal", &"PrimaryButton"), "Theme includes PrimaryButton normal stylebox")
	_check(theme.has_stylebox(&"normal", &"DangerButton"), "Theme includes DangerButton normal stylebox")
	_check(theme.has_stylebox(&"separator", &"HSeparator"), "Theme includes HSeparator stylebox")
	_check(theme.has_stylebox(&"panel", &"HudPanel"), "Theme generates HudPanel group variation")
	_check(theme.has_stylebox(&"panel", &"ModalPanel"), "Theme generates ModalPanel group variation")
	_check(theme.has_stylebox(&"panel", &"TooltipPanel"), "Theme generates TooltipPanel group variation")
	_check(theme.get_type_variation_base(&"TooltipPanel") == &"", "TooltipPanel avoids self-referential variation base")
	_check(theme.get_type_variation_base(&"HudPanel") == &"PanelContainer", "HudPanel inherits PanelContainer")


func _test_per_panel_opacity_isolation() -> void:
	var profile := UIAppearanceProfile.create_default()
	var theme := UIAppearanceApplier.build_theme(profile)

	var hud_before := (theme.get_stylebox(&"panel", &"HudPanel") as StyleBoxFlat).bg_color.a
	var modal_before := (theme.get_stylebox(&"panel", &"ModalPanel") as StyleBoxFlat).bg_color.a
	var tooltip_before := (theme.get_stylebox(&"panel", &"TooltipPanel") as StyleBoxFlat).bg_color.a

	_check(profile.set_panel_opacity(&"HudPanel", 0.32), "set_panel_opacity succeeds for HudPanel")
	_check(profile.set_panel_border_opacity(&"HudPanel", 0.55), "set_panel_border_opacity succeeds for HudPanel")
	_check(not profile.set_panel_opacity(&"NonExistentPanel", 0.5), "set_panel_opacity returns false for unknown variation")
	UIAppearanceApplier.apply_profile(theme, profile)

	var hud_style := theme.get_stylebox(&"panel", &"HudPanel") as StyleBoxFlat
	var modal_style := theme.get_stylebox(&"panel", &"ModalPanel") as StyleBoxFlat
	var tooltip_style := theme.get_stylebox(&"panel", &"TooltipPanel") as StyleBoxFlat

	_check(not is_equal_approx(hud_before, 0.32) and is_equal_approx(hud_style.bg_color.a, 0.32),
		"HudPanel background alpha updates to 0.32")
	_check(is_equal_approx(hud_style.border_color.a, 0.55),
		"HudPanel border alpha updates independently to 0.55")
	_check(is_equal_approx(modal_style.bg_color.a, modal_before),
		"ModalPanel alpha remains unaffected by HudPanel change")
	_check(is_equal_approx(tooltip_style.bg_color.a, tooltip_before),
		"TooltipPanel alpha remains unaffected by HudPanel change")


func _test_color_roles_and_header_override() -> void:
	var profile := UIAppearanceProfile.new()
	profile.surface_color = Color(0.10, 0.20, 0.30)
	profile.surface_elevated_color = Color(0.25, 0.35, 0.45)
	profile.surface_inset_color = Color(0.05, 0.08, 0.12)
	profile.header_accent_color = Color(0.40, 0.15, 0.50)
	profile.header_text_color = Color(0.95, 0.95, 0.90)

	var custom_rule := UIPanelGroupRule.create(
		&"CustomBanner",
		UIPanelGroupRule.ColorRole.CUSTOM,
		0.75,
		0.80,
		0.20,
		Vector2(10.0, 8.0),
		&"PanelContainer",
		Color(0.80, 0.60, 0.20)
	)
	custom_rule.override_header_text_color = true
	custom_rule.header_text_color = Color(0.12, 0.09, 0.04)

	var inset_rule := UIPanelGroupRule.create(&"InsetCard", UIPanelGroupRule.ColorRole.INSET, 0.65)
	profile.panel_groups = [custom_rule, inset_rule]

	var theme := UIAppearanceApplier.build_theme(profile)
	var custom_box := theme.get_stylebox(&"panel", &"CustomBanner") as StyleBoxFlat
	var inset_box := theme.get_stylebox(&"panel", &"InsetCard") as StyleBoxFlat

	_check(custom_box.bg_color.is_equal_approx(Color(0.80, 0.60, 0.20, 0.75)),
		"ColorRole.CUSTOM applies custom RGB with per-panel opacity")
	_check(inset_box.bg_color.is_equal_approx(Color(0.05, 0.08, 0.12, 0.65)),
		"ColorRole.INSET applies surface_inset_color with per-panel opacity")
	_check(theme.get_color(&"font_color", &"CustomBannerHeaderTitle").is_equal_approx(Color(0.12, 0.09, 0.04, 1.0)),
		"Per-panel override_header_text_color styles <Variation>HeaderTitle")
	_check(theme.get_color(&"font_color", &"InsetCardHeaderTitle").is_equal_approx(Color(0.95, 0.95, 0.90, 1.0)),
		"Unoverridden panel header inherits global header_text_color")


func _test_subresource_change_propagation() -> void:
	var profile := UIAppearanceProfile.create_default()
	var change_count := [0]
	profile.changed.connect(func(): change_count[0] += 1)

	var hud_rule := profile.get_panel_rule(&"HudPanel")
	hud_rule.background_opacity = 0.42
	_check(change_count[0] == 1, "Mutating a UIPanelGroupRule emits parent profile.changed")

	hud_rule.background_opacity = 0.42
	_check(change_count[0] == 1, "Assigning an identical opacity does not spam redundant changed signals")

	var added := UIPanelGroupRule.create(&"ExtraPanel", UIPanelGroupRule.ColorRole.ELEVATED, 0.85)
	profile.add_panel_rule(added)
	var after_add: int = change_count[0]
	added.border_opacity = 0.40
	_check(change_count[0] == after_add + 1, "Added UIPanelGroupRule forwards changed signal to parent profile")


func _test_in_place_palette_and_geometry_updates() -> void:
	var profile := UIAppearanceProfile.create_default()
	var theme := UIAppearanceApplier.build_theme(profile)
	var original_button_box := theme.get_stylebox(&"normal", &"PrimaryButton")

	profile.primary_button_color = Color(0.15, 0.75, 0.45)
	profile.button_opacity = 0.82
	profile.separator_color = Color(0.90, 0.40, 0.20)
	profile.separator_opacity = 0.70
	profile.corner_radius = 14
	profile.border_width = 3
	UIAppearanceApplier.apply_profile(theme, profile)

	var updated_button_box := theme.get_stylebox(&"normal", &"PrimaryButton") as StyleBoxFlat
	var sep_box := theme.get_stylebox(&"separator", &"HSeparator") as StyleBoxLine

	_check(updated_button_box == original_button_box,
		"apply_profile mutates existing StyleBoxFlat in-place without replacing reference")
	_check(updated_button_box.bg_color.is_equal_approx(Color(0.15, 0.75, 0.45, 0.82)),
		"PrimaryButton reflects updated fill color and button_opacity")
	_check(updated_button_box.corner_radius_top_left == 12 and updated_button_box.border_width_left == 3,
		"Geometry updates propagate corner_radius and border_width")
	_check(sep_box.color.is_equal_approx(Color(0.90, 0.40, 0.20, 0.70)),
		"Separator stylebox updates color and separator_opacity")


func _test_snapshot_roundtrip_and_validation() -> void:
	var source := UIAppearanceProfile.create_default()
	source.profile_name = "Custom Snapshot"
	source.accent_color = Color(0.30, 0.80, 0.95)
	source.corner_radius = 11
	source.set_panel_opacity(&"HudPanel", 0.48)

	var snap := source.to_snapshot()
	var target := UIAppearanceProfile.new()
	_check(target.apply_snapshot(snap), "apply_snapshot succeeds on valid snapshot")
	_check(target.to_snapshot() == snap, "Snapshot round-trip preserves all scalars and panel rules")
	_check(is_equal_approx(target.get_panel_rule(&"HudPanel").background_opacity, 0.48),
		"Round-tripped panel rule retains HudPanel opacity")

	# Malformed payloads must fail safely without mutating target
	_check(not target.apply_snapshot({}), "Empty snapshot is rejected")
	_check(not target.apply_snapshot({"profile_name": 123}), "Type-mismatched snapshot is rejected")
	var bad_rules := snap.duplicate(true)
	bad_rules["panel_groups"] = [{"invalid": true}]
	_check(not target.apply_snapshot(bad_rules), "Malformed panel_groups entry is rejected")
	_check(target.profile_name == "Custom Snapshot", "Rejected snapshots leave profile unmodified")


func _test_controller_live_reload_and_revision_guard() -> void:
	var controller := UIAppearanceController.new()
	controller.auto_load_from_project_settings = false
	controller.listen_to_editor_preview = false
	var theme := UIAppearanceApplier.build_theme(UIAppearanceProfile.create_default())
	controller.target_theme = theme
	add_child(controller)

	var applied_count := [0]
	controller.profile_applied.connect(func(_p): applied_count[0] += 1)

	var preset := UIAppearanceProfile.create_default()
	preset.profile_name = "Test Preset"
	controller.set_profile(preset, true)
	_check(controller.get_active_profile() != preset, "set_profile clones preset by default for runtime safety")

	controller.set_panel_opacity(&"ModalPanel", 0.55)
	var modal_box := theme.get_stylebox(&"panel", &"ModalPanel") as StyleBoxFlat
	_check(is_equal_approx(modal_box.bg_color.a, 0.55), "Controller set_panel_opacity updates Theme live")
	_check(not is_equal_approx(preset.get_panel_rule(&"ModalPanel").background_opacity, 0.55),
		"Runtime tweak does not mutate original preset resource")

	# Simulate out-of-order debugger bursts
	var rev2_profile := controller.get_active_profile().duplicate_profile()
	rev2_profile.accent_color = Color(0.95, 0.25, 0.65)
	var rev1_profile := controller.get_active_profile().duplicate_profile()
	rev1_profile.accent_color = Color(0.10, 0.10, 0.10)

	_check(controller.apply_preview_snapshot(2, rev2_profile.to_snapshot()),
		"Newer preview revision (2) applies")
	_check(not controller.apply_preview_snapshot(1, rev1_profile.to_snapshot()),
		"Stale out-of-order preview revision (1) is rejected")
	_check(not controller.apply_preview_snapshot(2, rev1_profile.to_snapshot()),
		"Duplicate preview revision (2) is rejected")
	_check(theme.get_color(&"font_color", &"AccentLabel").is_equal_approx(Color(0.95, 0.25, 0.65)),
		"Theme retains revision 2 color after stale burst")
	_check(applied_count[0] >= 3, "profile_applied signal fires on preset swap, tweak, and preview snapshot")

	controller.queue_free()


func _test_authored_theme_capture_and_restore() -> void:
	var authored_profile := UIAppearanceProfile.create_default()
	var theme := UIAppearanceApplier.build_theme(authored_profile)
	var captured := UIAppearanceApplier.capture_theme_state(theme)

	var orig_hud_bg := (theme.get_stylebox(&"panel", &"HudPanel") as StyleBoxFlat).bg_color
	var orig_accent := theme.get_color(&"font_color", &"AccentLabel")
	var orig_sep := (theme.get_stylebox(&"separator", &"HSeparator") as StyleBoxLine).color

	var preview_profile := authored_profile.duplicate_profile()
	preview_profile.surface_color = Color(0.95, 0.15, 0.15)
	preview_profile.accent_color = Color(0.10, 0.90, 0.20)
	preview_profile.separator_color = Color(0.20, 0.20, 0.95)
	preview_profile.set_panel_opacity(&"HudPanel", 0.15)
	preview_profile.add_panel_rule(UIPanelGroupRule.create(&"PreviewOnlyTempPanel", UIPanelGroupRule.ColorRole.CUSTOM, 0.5))
	UIAppearanceApplier.apply_profile(theme, preview_profile)

	_check(theme.has_stylebox(&"panel", &"PreviewOnlyTempPanel"), "Preview adds temporary panel group")
	_check(not (theme.get_stylebox(&"panel", &"HudPanel") as StyleBoxFlat).bg_color.is_equal_approx(orig_hud_bg),
		"Preview modifies HudPanel stylebox")

	UIAppearanceApplier.restore_theme_state(theme, captured)
	_check((theme.get_stylebox(&"panel", &"HudPanel") as StyleBoxFlat).bg_color.is_equal_approx(orig_hud_bg),
		"restore_theme_state restores authored HudPanel bg_color & alpha")
	_check(theme.get_color(&"font_color", &"AccentLabel").is_equal_approx(orig_accent),
		"restore_theme_state restores authored AccentLabel color")
	_check((theme.get_stylebox(&"separator", &"HSeparator") as StyleBoxLine).color.is_equal_approx(orig_sep),
		"restore_theme_state restores authored HSeparator color")
	_check(not theme.has_stylebox(&"panel", &"PreviewOnlyTempPanel"),
		"restore_theme_state removes preview-only temporary panel variations")


func _test_builtin_presets_integrity() -> void:
	var paths := UIAppearanceController.list_preset_paths("res://demo/profiles")
	_check(paths.size() >= 3, "At least 3 built-in preset profiles exist in res://demo/profiles")
	var test_theme := Theme.new()
	for path in paths:
		var profile := ResourceLoader.load(path) as UIAppearanceProfile
		_check(profile != null, "Preset loads cleanly as UIAppearanceProfile: %s" % path.get_file())
		if profile != null:
			_check(profile.panel_groups.size() >= 5, "Preset '%s' defines at least 5 panel groups" % profile.profile_name)
			UIAppearanceApplier.apply_profile(test_theme, profile)


func _test_demo_scene_integration() -> void:
	var packed := ResourceLoader.load("res://demo/demo_scene.tscn") as PackedScene
	_check(packed != null, "demo_scene.tscn loads as PackedScene")
	if packed == null:
		return
	var demo := packed.instantiate()
	add_child(demo)
	await get_tree().process_frame

	_check(demo.select_preset_by_path("res://demo/profiles/cyber_neon.tres"),
		"Demo switches cleanly to Cyber Neon preset")
	var theme := UIAppearance.get_target_theme()
	var hud_style := theme.get_stylebox(&"panel", &"HudPanel") as StyleBoxFlat
	_check(is_equal_approx(hud_style.bg_color.a, 0.50),
		"Demo HudPanel reflects Cyber Neon 50% opacity")

	UIAppearance.set_panel_opacity(&"HudPanel", 0.25)
	await get_tree().process_frame
	_check(is_equal_approx(hud_style.bg_color.a, 0.25),
		"Live UIAppearance.set_panel_opacity updates demo HudPanel immediately")

	_check(demo.select_preset_by_path("res://demo/profiles/warm_slate.tres"),
		"Demo switches back to Warm Slate preset cleanly")

	demo.queue_free()
	await get_tree().process_frame
