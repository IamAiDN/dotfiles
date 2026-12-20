<div align="center">

# Arch + Mango Wayland Dotfiles

**A cohesive, Wisteria-inspired Wayland desktop environment tailored for Arch Linux.**

![OS](https://img.shields.io/badge/OS-Arch%20Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Display](https://img.shields.io/badge/Display-Wayland-FFBC00?style=for-the-badge&logo=wayland&logoColor=black)
![Theme](https://img.shields.io/badge/Palette-Wisteria-9D7CD8?style=for-the-badge)

<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/350b84af-8898-4559-84f1-0d9d66fb26ba" />
</div>

---

## Stack Overview

| Component | Tool | Highlights & Notes |
| :--- | :--- | :--- |
| **Compositor** | [`mango`](.config/mango) | Modular setup (`config`, `appearance`, `input`, `keybinds`, `monitors`) |
| **Alternate Compositor** | [`hypr`](.config/hypr) | Hyprland Lua config mirroring the Mango setup: same keybinds, Wisteria styling, per-monitor tags and window rules; uses `hyprpaper` + `hyprpolkitagent` |
| **Status Bar** | [`mangobar`](.config/mangobar) / [`quickshell`](.config/quickshell) | `mangobar` for Mango (workspaces, clock, media, audio, battery pill, power menu). `quickshell` provides a macOS-style dynamic island for Hyprland: a slim top-center pill that reserves 24px and expands on hover with per-monitor tags, clock, media controls, audio + output-device switcher, device battery and an in-island power menu (Power Off, Restart, Restart into Windows) |
| **Wallpaper** | `swaybg` / `hyprpaper` | `swaybg` for Mango (`exec_once`), [`hyprpaper`](.config/hypr/hyprpaper.conf) for Hyprland |
| **Terminal** | [`kitty`](.config/kitty) | GPU-accelerated terminal styling & font configuration |
| **App Launcher** | [`fuzzel`](.config/fuzzel) | Fast, native Wayland application launcher |
| **File Manager (GUI)** | [`luciole`](.config/luciole) | Default GUI file manager, Wisteria colors and square corners |
| **File Manager (TUI)** | [`yazi`](.config/yazi) | Themed, installed, and linked by `install.sh` — kept in the repo, but I don't use it |
| **System Info** | [`fastfetch`](.config/fastfetch) | Wisteria-colored fetch with a custom layout |
| **Notifications** | [`dunst`](.config/dunst) | Minimalist notification daemon rules & Wisteria styling |
| **Editor** | [`zed`](.config/zed) | Zed editor preferences and workspace settings |
| **TUI Editor** | [`micro`](.config/micro) | Truecolor Wisteria colorscheme for the terminal editor |
| **Game Engine** | [`godot`](.config/godot) | Wisteria editor chrome + GDScript syntax theme (apply/revert scripts) |
| **Qt Theming** | [`qt6ct`](.config/qt6ct) | Qt6 appearance using the `wisteria` color palette |
| **GTK Theming** | [`gtk-3.0`](.config/gtk-3.0) / [`gtk-4.0`](.config/gtk-4.0) | Dark GTK setup on `adw-gtk3-dark` plus Wisteria CSS colors |
| **Fonts** | [`fontconfig`](.config/fontconfig) | OpenMono Nerd rendering hints and the `cv01` feature |
| **Screen Recording** | `gpu-screen-recorder` | Overlay and replay controls bound in `mango` (Alt+Z, Alt+F9, Alt+F10) |
| **Portals** | [`xdg-desktop-portal`](.config/xdg-desktop-portal) | Screen sharing and file pickers; `hyprland` portal for Hyprland, `wlr` portal for the Mango fallback |

---

## Fresh Install / Disaster Recovery

```bash
git clone https://github.com/IamAiDN/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run   # preview the changes
./install.sh             # install packages + link configs
```

The script:

- Installs the core packages from the official repos and `mangobar-git` from the AUR (using `yay` or `paru`, and bootstrapping `yay-bin` if neither is present).
- Symlinks the tracked configs into `~/.config`, plus `~/.bashrc`, `~/.bash_profile`, `~/.gitconfig`, the KDE color scheme, and `~/Pictures/wp/wp.png`.
- Keeps `~/.config/godot` a real directory (Godot writes editor settings there) and links the theme helpers into it.
- Builds a `Papirus-Dark-Wisteria` icon theme from Papirus-Dark, points gsettings at it, sets the UI font, and refreshes the font cache.
- Repoints `qt6ct` at the current `$HOME`.
- Comments out `steam` / `discord` startup entries in `mango` when those apps are not installed (and restores them if they are).
- Applies the Godot theme when editor settings already exist.
- Moves anything it replaces into `~/.dotfiles-backup/<timestamp>/`.

| Flag | Effect |
| :--- | :--- |
| `--dry-run` | Print what would happen without changing anything |
| `--no-packages` | Skip the pacman/AUR step; only deploy configs |
| `-y`, `--yes` | Pass `--noconfirm` to pacman and the AUR helper |
| `-h`, `--help` | Show usage |

Afterwards, adjust the machine-specific bits: monitor outputs in [`.config/mango/monitors.conf`](.config/mango/monitors.conf) (and [`.config/hypr/monitors.lua`](.config/hypr/monitors.lua) if you use the Hyprland config) and audio sink names in [`.config/mangobar/audio.sh`](.config/mangobar/audio.sh). Make sure `efibootmgr` lists a `Windows Boot Manager` entry — the power menu finds it by label, so nothing needs hardcoding. Run `gh auth login` if you want `dotsync` to push.

> Deliberately not installed: Steam, Discord, Godot, Zed, Firefox, and Luciole. Install them separately if you want the full setup; Luciole is the default file manager binding (`SUPER+E`). The OpenMono Nerd font and the `adw-gtk3` GTK theme are also expected but not installed by the script.

---

## Wisteria Palette

Canonical source: [`.config/zed/themes/wisteria.json`](.config/zed/themes/wisteria.json)

The dark surfaces step up as `#131120` → `#181622` → `#201d2e` → `#292538` → `#342f47`.

| Color | Hex | Role |
| :--- | :--- | :--- |
| Background | `#131120` | Base window / terminal background |
| Surface low | `#181622` | Mangobar background |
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

---

## Repository Structure

```text
dotfiles/
├── .config/
│   ├── dunst/                  # Notification daemon
│   │   └── dunstrc
│   ├── fastfetch/              # System info fetch
│   │   └── config.jsonc
│   ├── fontconfig/             # Font configuration
│   │   └── fonts.conf
│   ├── fuzzel/                 # App launcher
│   │   └── fuzzel.ini
│   ├── godot/                  # Godot editor theme
│   │   ├── README.md
│   │   ├── apply.sh
│   │   ├── revert.sh
│   │   └── text_editor_themes/
│   │       └── wisteria.tet
│   ├── gtk-3.0/                # GTK 3 application theming
│   │   └── settings.ini
│   ├── gtk-4.0/                # GTK 4 application theming
│   │   └── gtk.css
│   ├── hypr/                   # Hyprland (alternate compositor, Lua config)
│   │   ├── hyprland.lua        # Entry point: programs, env, autostart
│   │   ├── hyprpaper.conf      # Hyprland wallpaper config
│   │   ├── monitors.lua        # Monitors and per-monitor tag workspaces
│   │   ├── appearance.lua      # Wisteria palette, gaps, blur, animations
│   │   ├── input.lua           # Keyboard, touchpad, mouse
│   │   ├── keybinds.lua        # Mango keybinds and media keys
│   │   ├── rules.lua           # Window rules
│   │   └── tags.lua            # Per-monitor tag helpers
│   ├── kitty/                  # Terminal emulator
│   │   └── kitty.conf
│   ├── luciole/                # GUI file manager
│   │   ├── colors.toml
│   │   ├── config.toml
│   │   └── settings.toml
│   ├── mango/                  # Wayland compositor
│   │   ├── appearance.conf
│   │   ├── config.conf
│   │   ├── input.conf
│   │   ├── keybinds.conf
│   │   └── monitors.conf
│   ├── mangobar/               # Custom status bar & scripts
│   │   ├── audio.sh
│   │   ├── config.jsonc
│   │   ├── devices.sh
│   │   ├── media.sh
│   │   ├── power-menu.sh
│   │   └── style.css
│   ├── micro/                  # Terminal editor
│   │   ├── colorschemes/
│   │   │   └── wisteria.micro
│   │   ├── bindings.json
│   │   └── settings.json
│   ├── quickshell/             # Hyprland bar (dynamic island)
│   │   └── island/
│   │       ├── shell.qml       # Per-screen entry point
│   │       ├── Island.qml      # Pill / expanded panel / power & output pages
│   │       ├── EqBars.qml      # Animated playing equalizer
│   │       ├── IconButton.qml  # Reusable icon button
│   │       ├── PillButton.qml  # Confirm/cancel button
│   │       ├── power-action.sh # Power/restart/Windows boot actions
│   │       └── theme.js        # Wisteria palette
│   ├── qt6ct/                  # Qt6 theming
│   │   ├── colors/
│   │   │   └── wisteria.conf
│   │   └── qt6ct.conf
│   ├── xdg-desktop-portal/     # Wayland portals
│   │   ├── mango-portals.conf
│   │   └── hyprland-portals.conf
│   ├── xdg-desktop-portal-wlr/
│   │   └── config
│   ├── yazi/                   # TUI file manager (kept, unused)
│   │   ├── theme.toml
│   │   └── yazi.toml
│   └── zed/                    # Code editor
│       ├── settings.json
│       └── themes/
│           ├── aidn-nord-minimal.json
│           └── wisteria.json
├── .local/
│   └── share/
│       └── color-schemes/
│           └── Wisteria.colors
├── .bash_profile
├── .bashrc
├── .gitconfig
├── .gitignore
├── install.sh
├── rice1.png
├── wp.png
└── README.md
```
