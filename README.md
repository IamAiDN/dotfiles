<div align="center">

# Arch + Hyprland Dotfiles

**A cohesive, Wisteria-themed Wayland desktop for Arch Linux — Hyprland, Thunar, Kitty and a matching theme across GTK, Qt, Zed, Micro and Godot.**

![OS](https://img.shields.io/badge/OS-Arch%20Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Display](https://img.shields.io/badge/Display-Wayland-FFBC00?style=for-the-badge&logo=wayland&logoColor=black)
![Theme](https://img.shields.io/badge/Palette-Wisteria-9D7CD8?style=for-the-badge)

<img width="1920" height="1080" alt="Desktop screenshot" src="https://github.com/user-attachments/assets/350b84af-8898-4559-84f1-0d9d66fb26ba" />
</div>

---

## Stack

| Component | Tool | Notes |
| :--- | :--- | :--- |
| **Compositor** | [`hypr`](.config/hypr) | Hyprland, configured in Lua: monitors, keybinds, rules, tags, animations |
| **Bar + Notifications** | `risland` | Standalone Rust dynamic island (not tracked here); talks to Hyprland directly |
| **Wallpaper** | `hyprpaper` | [`hyprpaper.conf`](.config/hypr/hyprpaper.conf), wallpaper at `~/Pictures/wp/wp.png` |
| **Polkit Agent** | `hyprpolkitagent` | Started from `hyprland.lua` |
| **File Manager** | `thunar` | `SUPER+E`; user config lives in `~/.config/Thunar` (untracked) |
| **Terminal** | [`kitty`](.config/kitty) | Styling and font configuration |
| **Launcher** | [`fuzzel`](.config/fuzzel) | Application launcher (`SUPER+Space`) and password prompts |
| **System Info** | [`fastfetch`](.config/fastfetch) | Wisteria-coloured fetch layout |
| **Editor** | [`zed`](.config/zed) | Editor settings and the canonical Wisteria theme |
| **TUI Editor** | [`micro`](.config/micro) | Wisteria colorscheme; LSP plugin included for `rust-analyzer` |
| **Game Engine** | [`godot`](.config/godot) | Wisteria editor chrome + GDScript theme (apply/revert scripts) |
| **Qt Theming** | [`qt6ct`](.config/qt6ct) | Qt6 appearance using the Wisteria palette |
| **GTK Theming** | [`gtk-3.0`](.config/gtk-3.0) / [`gtk-4.0`](.config/gtk-4.0) | `adw-gtk3-dark` + Wisteria CSS |
| **Fonts** | [`fontconfig`](.config/fontconfig) | OpenMono Nerd rendering hints, `cv01` feature |
| **Screen Recording** | `gpu-screen-recorder` | Overlay and replay controls bound in Hyprland |
| **Portals** | [`xdg-desktop-portal`](.config/xdg-desktop-portal) | Hyprland portal for screen sharing/screenshots, GTK for file pickers |
| **Shell** | [`.bashrc`](.bashrc) | Prompt, `dotsync` helper, `micro` as `$EDITOR` |

## Wisteria Palette

Canonical source: [`.config/zed/themes/wisteria.json`](.config/zed/themes/wisteria.json)

Dark surfaces step up as `#131120` → `#181622` → `#201d2e` → `#292538` → `#342f47`.

| Color | Hex | Role |
| :--- | :--- | :--- |
| Background | `#131120` | Base window / terminal background |
| Surface low | `#181622` | Elevated backgrounds |
| Surface | `#201d2e` | Panels, cards, elevated surfaces |
| Hover | `#292538` | Hover / selected rows |
| Active | `#342f47` | Active and pressed elements |
| Border | `#3d3752` | Borders, dividers, ANSI black |
| Muted | `#8b84a3` | Placeholders, disabled text |
| Text (soft) | `#b7b0c7` | Secondary text |
| Text | `#e8e3f2` | Primary foreground |
| Accent | `#9d7cd8` | Focus, selection, cursor, magenta |
| Blue | `#8f9fe8` | Links, functions, ANSI blue |
| Green | `#9ccf9f` | Success, strings, ANSI green |
| Amber | `#e2b58d` | Warning, constants, ANSI yellow |
| Red | `#eb6f92` | Error, ANSI red |
| Teal | `#7fc6c2` | Operators/types, ANSI cyan |

## Fresh Install / Recovery

```bash
git clone https://github.com/IamAiDN/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run   # preview changes
./install.sh             # install packages + link configs
```

The script:

- Installs the desktop packages from the official repos with `pacman`.
- Symlinks tracked configs into `~/.config`, plus `~/.bashrc`, `~/.bash_profile`, `~/.gitconfig`, the KDE colour scheme, and `~/Pictures/wp/wp.png`.
- Keeps `~/.config/godot` a real directory (Godot writes settings there) and links only the theme helpers into it.
- Builds the `Papirus-Dark-Wisteria` icon theme from Papirus-Dark, points `gsettings` at it, sets the UI font, and refreshes the font cache.
- Repoints `qt6ct` at the current `$HOME`.
- Applies the Godot theme when editor settings already exist.
- Moves anything it replaces into `~/.dotfiles-backup/<timestamp>/`.

| Flag | Effect |
| :--- | :--- |
| `--dry-run` | Show what would happen without changing anything |
| `--no-packages` | Skip package installation; only deploy configs |
| `-y`, `--yes` | Pass `--noconfirm` to pacman |
| `-h`, `--help` | Show usage |

After installing:

- Adjust monitor outputs in [`.config/hypr/monitors.lua`](.config/hypr/monitors.lua).
- Install **Risland** separately (Cargo binary at `~/.cargo/bin/risland`) and edit `~/.config/risland/config.toml` — it handles the bar, notifications, media, volume, power menu and devices.
- Make sure `efibootmgr` lists a `Windows Boot Manager` entry (the power menu finds it by label).
- Run `gh auth login` if you want `dotsync` to push.
- `OpenMono Nerd` and `adw-gtk3` are expected but not installed by the script.

> Not installed by `install.sh`: Risland, Steam, Discord, Godot, Zed, Firefox. Install them separately if you want them.

## Repository Structure

```text
dotfiles/
├── .config/
│   ├── fastfetch/              # System info fetch
│   ├── fontconfig/             # Font configuration
│   ├── fuzzel/                 # App launcher
│   ├── godot/                  # Godot theme + helper scripts (examples for ~/.config/godot)
│   ├── gtk-3.0/ gtk-4.0/       # GTK theming
│   ├── hypr/                   # Hyprland (Lua config), hyprpaper
│   ├── kitty/                  # Terminal
│   ├── micro/                  # Micro colorscheme, bindings, LSP plugin
│   ├── qt6ct/                  # Qt6 theming
│   ├── xdg-desktop-portal/     # Hyprland portal config
│   └── zed/                    # Zed settings + Wisteria theme
├── .local/share/color-schemes/
│   └── Wisteria.colors         # KDE colour scheme
├── .bash_profile .bashrc .gitconfig
├── install.sh
├── wp.png                      # Wallpaper
└── README.md
```

## Notes

- Thunar settings live in `~/.config/Thunar` and are not tracked or synced.
- Risland's config is not in this repo; back up `~/.config/risland/config.toml` separately.
- `~/.config/micro/buffers` and `backups` are generated by Micro and ignored by git.
- `dotsync "message"` in `.bashrc` stages, commits and pushes this repo.
