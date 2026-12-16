# Godot UI Appearance Preview

A standalone, Asset-Library-ready **Godot 4.7** plugin for tuning global UI color palettes, typography accents, button states, and **per-panel-group opacity/transparency** with **instant live feedback** in both the **2D Editor viewport** and the **running game** (even for unsaved Inspector edits, with full native Undo/Redo).

---

## Why This Exists

Styling a Godot game UI normally involves tedious guesswork:

- Editing a `Theme` resource's individual `StyleBoxFlat` items one by one makes global palette iteration slow.
- HUD overlays, sidebars, modals, tooltips, and alert banners need **different background & border opacities** (for example, a 55% translucent HUD next to a 98% opaque tooltip), yet should still share one cohesive color palette.
- Tuning colors in the Inspector usually forces you to save and restart the game to see how the UI actually feels over live gameplay.

**Godot UI Appearance Preview** solves this by separating your palette and per-panel opacity rules into a lightweight `UIAppearanceProfile` resource:

1. **In-place Theme updates**: Changing any color, corner radius, border width, or panel opacity updates your `Theme` resource in-place—so every open 2D scene and running `Control` repaints immediately with zero scene reload.
2. **Per-panel-group opacity rules**: Define as many `UIPanelGroupRule` entries as you want (e.g., `HudPanel`, `ModalPanel`, `TooltipPanel`, `SidebarPanel`, `AlertPanel`) using standard Godot `theme_type_variation` names.
3. **Live Editor-to-Game sync**: An `EditorDebuggerPlugin` streams unsaved Inspector edits directly to running game sessions over Godot's debugger channel (with a monotonic revision guard so bursts never apply out of order).
4. **Non-destructive editor preview**: Previewing unsaved edits does not overwrite your authored `.tres` `Theme` on Play/Save unless you explicitly click **Bake Theme**.

---

## 60-Second Quick Start

1. Open this project in **Godot 4.7+** (`project.godot`). The plugin is already enabled under **Project -> Project Settings -> Plugins -> UI Appearance Preview**.
2. Open **`demo/demo_scene.tscn`** in the 2D Editor.
3. Click the **`UI Appearance`** tab in the bottom editor panel:
   - Use the **Preset** dropdown to switch between **Warm Slate**, **Parchment Workshop**, and **Cyber Neon** and watch the 2D viewport repaint instantly.
   - Drag any **Fill Opacity** or **Border** slider in the dock (press `Ctrl+Z` / `Ctrl+Y` to test native Undo/Redo).
   - Click **Inspect Profile** to open the active `UIAppearanceProfile` in the Inspector and tweak any color picker live.
4. Press **F5** (or run `res://demo/demo_scene.tscn`) to launch the interactive demo:
   - Switch presets, drag **Per-Panel Opacity** sliders, toggle **Glass HUD Mode**, or edit `demo/profiles/warm_slate.tres` in the Godot Inspector while the demo window is running to watch changes sync live into the running game without restarting!

---

## Architecture & Core Concepts

```text
addons/ui_appearance/
├── plugin.cfg                              # Godot Asset-Library-ready plugin manifest
├── plugin.gd                               # EditorPlugin: live 2D preview, save-hook restore, UndoRedo
├── resources/
│   ├── ui_appearance_profile.gd            # UIAppearanceProfile Resource (palette, typography, buttons, panel groups)
│   └── ui_panel_group_rule.gd              # UIPanelGroupRule Resource (per-variation fill role, opacity, margins)
├── runtime/
│   ├── ui_appearance_applier.gd            # UIAppearanceApplier (builds/updates Themes in-place & captures/restores state)
│   └── ui_appearance_controller.gd         # UIAppearanceController (Autoload or scene node + EngineDebugger live sync)
└── editor/
    ├── appearance_dock.gd                  # Bottom "UI Appearance" editor panel
    └── appearance_debugger.gd              # EditorDebuggerPlugin pushing versioned snapshots to running game

demo/
├── demo_scene.tscn / demo_scene.gd         # Runnable interactive showcase (HUD, Sidebar, Modal, Tooltip, Alert)
├── demo_backdrop.gd                        # Procedural patterned backdrop so translucent panels show clearly
├── profiles/
│   ├── warm_slate.tres                     # Dark slate glass HUD with amber & teal accents
│   ├── parchment_workshop.tres             # Warm daylight parchment theme with dark ink text
│   └── cyber_neon.tres                     # Deep obsidian translucent sci-fi theme with neon cyan/magenta accents
└── themes/
    └── demo_ui_theme.tres                  # Shared Theme baked from Warm Slate

tests/
└── test_ui_appearance.tscn / .gd           # Automated headless verification suite (62 checks)
```

---

## Walkthrough: `UIAppearanceProfile` & Panel Groups

A `UIAppearanceProfile` (`.tres`) is a normal Godot `Resource` organized into five Inspector sections:

| Section | Properties | What It Controls |
| --- | --- | --- |
| **Palette** | `surface_color`, `surface_elevated_color`, `surface_inset_color`, `border_color`, `shadow_color`, `separator_color`, `separator_opacity`, `default_panel_opacity`, `default_border_opacity`, `default_shadow_opacity` | Base surfaces, borders, shadows, `HSeparator`/`VSeparator`, and fallback opacity for untagged panels. |
| **Typography & Accents** | `text_color`, `text_muted_color`, `header_text_color`, `accent_color`, `header_accent_color`, `danger_color`, `success_color` | `Label`, `RichTextLabel`, `HeaderTitle`, `HeaderMutedLabel`, `SectionTitle`, `MutedLabel`, `AccentLabel`, `DangerLabel`, `SuccessLabel`, `HeaderBand`, `ProgressBar`, `HSlider`, `TabBar`, and focus rings. |
| **Buttons** | Standard (`button_*`), Primary (`primary_button_*`), Danger (`danger_button_*`), plus shared `button_opacity`, `button_hover_opacity`, `button_pressed_opacity`, `button_disabled_opacity`, `button_border_opacity` | `Button`, `OptionButton`, `PrimaryButton`, and `DangerButton` across all 5 states (`normal`, `hover`, `pressed`, `disabled`, `focus`). |
| **Geometry** | `corner_radius`, `border_width` | Global rounded-corner radius and stroke thickness applied to flat styleboxes. |
| **Panel Groups** | `panel_groups: Array[UIPanelGroupRule]` | Unlimited custom panel groups with independent opacity and fill rules. |

### How `UIPanelGroupRule` Works

Each entry in `panel_groups` defines a reusable Theme Type Variation:

- **`variation_name`**: Name you assign to any `PanelContainer`, `Panel`, or `PopupPanel`'s **Theme Type Variation** property in the Inspector (for example, `HudPanel`, `ModalPanel`, `TooltipPanel`, `AlertPanel`).
- **`base_type`**: Base Godot Control type (usually `PanelContainer`; set to `TooltipPanel` when targeting Godot's built-in tooltip panel directly).
- **`color_role`**: Picks its RGB source from `Surface`, `Elevated`, `Inset`, `Header Accent`, or `Custom` (`custom_background_color`).
- **`background_opacity`** (`0.0` = transparent, `1.0` = opaque): Controls ONLY this panel group's fill alpha.
- **`border_opacity`** / **`shadow_opacity`**: Independent border and drop-shadow opacity.
- **`override_header_text_color`** & **`header_text_color`**: Automatically styles a matching `<variation_name>HeaderTitle` Label variation (e.g., `AlertPanelHeaderTitle`) when a specific panel needs custom header contrast.
- **`content_margin`** & **`corner_radius_override`**: Per-group padding and optional corner radius override (`-1` inherits the profile's global `corner_radius`).

Editing any `UIPanelGroupRule` sub-resource automatically forwards its `changed` signal to its parent `UIAppearanceProfile`, triggering an immediate repaint in both the 2D editor and running game.

---

## Walkthrough: Editor Controls

### Bottom Panel (`UI Appearance`)

- **Preset** + **Refresh**: Lists all `.tres` `UIAppearanceProfile` resources inside `ui_appearance/config/presets_dir`. Selecting one switches the active preview immediately.
- **Inspect Profile**: Selects the active `UIAppearanceProfile` in the Godot Inspector so you can edit every color, button state, and panel group natively.
- **Save Profile**: Writes your edits to the active `.tres` profile file on disk.
- **Bake Theme**: Saves the generated/updated `Theme` directly into `ui_appearance/config/theme_path` (or `gui/theme/custom`) and updates the plugin's authored baseline.
- **Live Preview**: Toggle off to inspect your original on-disk `Theme` without preview overrides; toggle back on to resume live preview.
- **Per-Panel Sliders**: Drag **Fill Opacity** or **Border** for any panel group directly in the dock (grouped into native `UndoRedo.MERGE_ENDS` actions).
- **Live Sync Status** (top-right): Shows `Live Sync: waiting for game` or `Live Sync: 1 running session` when connected to a running game via `EditorDebuggerPlugin`.

### Tools Menu Shortcuts

- **Project -> Tools -> UI Appearance: Inspect Active Profile**
- **Project -> Tools -> UI Appearance: Bake Theme from Profile**

---

## Integrating Into Your Own Godot 4 Project

1. **Copy the plugin**: Copy `addons/ui_appearance/` into your project's `addons/` folder.
2. **Enable the plugin**: Go to **Project -> Project Settings -> Plugins** and enable **UI Appearance Preview**.
3. **Add the runtime controller** (choose either option):
   - **Option A — Autoload (recommended)**: Add `res://addons/ui_appearance/runtime/ui_appearance_controller.gd` as an Autoload named `UIAppearance`.
   - **Option B — Scene node**: Add a `UIAppearanceController` node to your root UI scene and assign `profile` and `target_theme` in the Inspector.
4. **Configure Project Settings** (with **Advanced Settings** enabled in Project Settings, under `ui_appearance/config`):
   - `ui_appearance/config/profile_path`: Path to your default `UIAppearanceProfile` `.tres` file.
   - `ui_appearance/config/theme_path`: Path to your project `Theme` `.tres` (leave blank to automatically use `gui/theme/custom`).
   - `ui_appearance/config/presets_dir`: Optional folder containing preset `.tres` profiles for the dock dropdown.
   - `ui_appearance/config/live_editor_preview`: Keep `true` for live 2D editor & debugger preview.
5. **Tag your panels in scenes**: Set **Theme Type Variation** on your `PanelContainer` nodes to match your `UIPanelGroupRule` names (e.g., `HudPanel`, `ModalPanel`, `TooltipPanel`), and set action buttons to `PrimaryButton` or `DangerButton`.
6. **Optional runtime scripting**:
   ```gdscript
   # Swap a preset at runtime (clones by default so saved presets stay untouched)
   UIAppearance.load_profile_from_path("res://demo/profiles/cyber_neon.tres")

   # Tweak one panel group's opacity live (e.g., from a player Settings slider)
   UIAppearance.set_panel_opacity(&"HudPanel", 0.55)

   # Change a global palette accent live
   UIAppearance.set_palette_color(&"accent_color", Color(0.2, 0.85, 0.95))
   ```

> **Existing custom `StyleBoxTexture` themes**: If your project's `Theme` already uses `StyleBoxTexture` on a panel or button variation, `UIAppearanceApplier` preserves your texture and adjusts `modulate_color.a` to respect your opacity slider instead of replacing it with a flat box.

---

## Running Tests & Demo from CLI

Replace `godot` with your Godot 4.7 executable (on Windows, use the `*_console.exe` binary to print stdout in PowerShell):

```bash
# Run the automated headless test suite (62 checks: theme generation, per-panel alpha isolation,
# snapshot round-trip, out-of-order revision guard, save-hook theme restore, presets, demo smoke)
godot --headless --path . res://tests/test_ui_appearance.tscn --quit-after 600

# Verify the EditorPlugin loads cleanly in headless editor mode with zero errors
godot --headless --path . --editor --quit --quit-after 600

# Launch the interactive demo scene
godot --path . res://demo/demo_scene.tscn --quit-after 600
```

Expected test output ends with:

```text
=== Summary: 62 passed, 0 failed ===
UI APPEARANCE TESTS OK
```

---

## Troubleshooting FAQ

**Q: Editing my `UIAppearanceProfile` does not update controls in the 2D editor.**
- Make sure **Live Preview** is enabled in the **UI Appearance** bottom panel.
- Verify `gui/theme/custom` (or `ui_appearance/config/theme_path`) points to a valid `.tres` `Theme` file on disk.
- Confirm your `PanelContainer` nodes do not have local `theme_override_styles/panel` overrides—local node overrides always take priority over a `Theme` in Godot.

**Q: Why didn't my edited colors get written into `demo_ui_theme.tres` when I pressed Save or F5?**
- By design! `plugin.gd` temporarily restores the authored `Theme` inside `_apply_changes()` so live preview tweaks never silently dirty your shared `Theme` file in Git. Save your `UIAppearanceProfile` (`.tres`) for runtime styling, or click **Bake Theme** in the **UI Appearance** dock whenever you want to persist the styled `Theme` to disk.

**Q: My running game isn't updating when I drag sliders in the Godot Inspector.**
- Check that the game was launched from the Godot Editor (so `EngineDebugger.is_active()` is true) and that `UIAppearanceController` (the `UIAppearance` autoload) is active with `listen_to_editor_preview = true`.
- Check the top-right status label in the **UI Appearance** dock: it should read `Live Sync: 1 running session`.

**Q: Can I edit `panel_groups` directly via `.append()` in GDScript?**
- Prefer `profile.add_panel_rule(rule)` (or reassign `profile.panel_groups = ...`), or call `profile.rebind_panel_rule_signals()` after `.append()`, so the new `UIPanelGroupRule` forwards its `changed` signal to the parent profile.

**Q: How do I add a brand-new panel group without editing any plugin script?**
- Click **Inspect Profile** -> expand **Panel Groups** -> **Add Element** -> **New UIPanelGroupRule**, set `variation_name` (e.g., `InventoryPanel`), pick a `color_role` and `background_opacity`, and assign `InventoryPanel` as the **Theme Type Variation** on your `PanelContainer` nodes.

---

## License

MIT License — see [`LICENSE`](LICENSE).
