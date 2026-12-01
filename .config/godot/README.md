# Godot — Wisteria editor theme

Applies the [Wisteria palette](../zed/themes/wisteria.json) to the Godot 4
editor: purple-tinted chrome plus a matching script-editor color theme.

Godot editor themes are **global Editor Settings**, not project files, so this
does not touch `project.godot`, scenes, or your game's UI theme.

## Apply

```bash
~/.config/godot/apply.sh
```

Close Godot first — it rewrites `editor_settings-4.*.tres` on exit.

The first run copies `editor_settings-4.*.tres` to
`editor_settings-4.*.tres.pre-wisteria` and never overwrites that backup.

## Revert

```bash
~/.config/godot/revert.sh           # reset the five color settings in place
~/.config/godot/revert.sh --restore # restore the full pre-Wisteria backup
```

`revert.sh` also removes only the `wisteria.tet` symlink, leaving any other
text-editor themes alone.

## What changes

| Setting | Value |
| :--- | :--- |
| `interface/theme/color_preset` | `Custom` |
| `interface/theme/base_color` | `#221f30` (surface) |
| `interface/theme/accent_color` | `#9d7cd8` |
| `interface/theme/contrast` | `0.2` |
| `interface/theme/custom_theme` | empty (no `.tres` needed) |
| `text_editor/theme/color_theme` | `wisteria` |

Godot derives the full chrome ramp from `base_color` + `accent_color`, so no
fragile `.tres` is shipped. `base_color` is the **surface** swatch, not the
background: Godot darkens that into dock/tab panels, which then land on
`#181622` (the canonical background). The script editor background is pinned
to `#181622` by the `.tet`. The syntax colors live in
[`text_editor_themes/wisteria.tet`](text_editor_themes/wisteria.tet).

## Manual alternative

In the editor: **Editor → Editor Settings → Interface → Theme** →

1. Set **Color Preset** to `Custom`.
2. Set **Base Color** to `#221f30`, **Accent Color** to `#9d7cd8`.
3. Set **Contrast** to `0.2`.

Then **Text Editor → Theme → Color Theme** → `wisteria`.
