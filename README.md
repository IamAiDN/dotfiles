<div align="center">

# Arch + Mango Wayland Dotfiles

**A cohesive, Wisteria-inspired Wayland desktop environment tailored for Arch Linux.**

![OS](https://img.shields.io/badge/OS-Arch%20Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Display](https://img.shields.io/badge/Display-Wayland-FFBC00?style=for-the-badge&logo=wayland&logoColor=black)
![Theme](https://img.shields.io/badge/Palette-Wisteria-9D7CD8?style=for-the-badge)

<!-- Drop a screenshot of your desktop here! -->
![My Mango rice](rice1.png)
</div>

---

## Stack Overview

| Component | Tool | Highlights & Notes |
| :--- | :--- | :--- |
| **Compositor** | [`mango`](.config/mango) | Modular setup (`config`, `appearance`, `input`, `keybinds`, `monitors`) |
| **Status Bar** | [`mangobar`](.config/mangobar) | Custom Wisteria bar with interactive audio controls, power menu, & wireless headset battery script |
| **Wallpaper** | `swaybg` | Lightweight Wayland background daemon spawned via `mango` (`exec_once`) |
| **Terminal** | [`kitty`](.config/kitty) | GPU-accelerated terminal styling & font configuration |
| **App Launcher** | [`fuzzel`](.config/fuzzel) | Fast, native Wayland application launcher |
| **Notifications** | [`dunst`](.config/dunst) | Minimalist notification daemon rules & Wisteria styling |
| **Editor** | [`zed`](.config/zed) | Zed editor preferences and workspace settings |
| **TUI Editor** | [`micro`](.config/micro) | Truecolor Wisteria colorscheme for the terminal editor |
| **Game Engine** | [`godot`](.config/godot) | Wisteria editor chrome + GDScript syntax theme (apply/revert scripts) |
| **Qt Theming** | [`qt6ct`](.config/qt6ct) | Qt6 appearance using the `wisteria` color palette |
| **Portals** | [`xdg-desktop-portal`](.config/xdg-desktop-portal) | Screen sharing, file pickers, and `wlr` portal integration |

---

## resh Install / Disaster Recovery

```bash
git clone https://github.com/IamAiDN/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run   # preview the changes
./install.sh             # install packages + link configs
```

The script:

- Installs the core packages from the official repos and `mangobar-git` from the AUR (bootstrapping `yay-bin` if no AUR helper is present).
- Symlinks the tracked configs into `~/.config`, plus `~/.bashrc`, `~/.bash_profile`, `~/.gitconfig`, the KDE color scheme, and `~/Pictures/wp/wp.png`.
- Keeps `~/.config/godot` a real directory (Godot writes editor settings there) and links the theme helpers into it.
- Repoints `qt6ct` at the current `$HOME`.
- Comments out `steam` / `discord` startup entries in `mango` when those apps are not installed (and restores them if they are).
- Moves anything it replaces into `~/.dotfiles-backup/<timestamp>/`.

| Flag | Effect |
| :--- | :--- |
| `--dry-run` | Print what would happen without changing anything |
| `--no-packages` | Skip the pacman/AUR step; only deploy configs |
| `-y`, `--yes` | Pass `--noconfirm` to pacman and the AUR helper |
| `-h`, `--help` | Show usage |

Afterwards, adjust the machine-specific bits: monitor outputs in [`.config/mango/monitors.conf`](.config/mango/monitors.conf), audio sink names in [`.config/mangobar/audio.sh`](.config/mangobar/audio.sh), and the Windows EFI entry in [`.config/mangobar/power-menu.sh`](.config/mangobar/power-menu.sh). Run `gh auth login` if you want `dotsync` to push.

> Deliberately not installed: Steam, Discord, Godot, Zed, Firefox, and Dolphin. Install them separately if you want the full setup.

---

## Wisteria Palette

Canonical source: [`.config/zed/themes/wisteria.json`](.config/zed/themes/wisteria.json)

| Color | Hex | Role |
| :--- | :--- | :--- |
| Background | `#181622` | Base window / terminal background |
| Surface | `#221f30` | Panels, bars, elevated surfaces |
| Border | `#332e45` | Borders, dividers, ANSI black |
| Muted | `#6e6885` | Placeholders, disabled text |
| Text (soft) | `#c9c3d6` | Secondary text |
| Text | `#e6e1f0` | Primary foreground |
| Accent | `#9d7cd8` | Focus, selection, cursor, magenta |
| Blue | `#89b4fa` | Links, functions, ANSI blue |
| Green | `#95c799` | Success, strings, ANSI green |
| Amber | `#dfb58e` | Warning, constants, ANSI yellow |
| Red | `#eb6f92` | Error, ANSI red |
| Teal | `#8fc4c0` | Operators/types, ANSI cyan |

---

## Repository Structure

```text
dotfiles/
├── .config/
│   ├── dunst/                  # Notification daemon
│   │   └── dunstrc
│   ├── fastfetch/              # System info fetch
│   │   └── config.jsonc
│   ├── fontconfig/				# Font configuration
│   │   └── fonts.conf
│   ├── fuzzel/                 # App launcher
│   │   └── fuzzel.ini
│   ├── godot/                  # Godot editor theme
│   │   ├── apply.sh
│   │   ├── revert.sh
│   │   └── text_editor_themes/
│   │       └── wisteria.tet
│   ├── gtk-3.0/				# GTK 3 application theming
│   │   └── settings.ini		
│   ├── gtk-4.0/				# GTK 4 application theming
│   │   └── gtk.css				
│   ├── kitty/                  # Terminal emulator
│   │   └── kitty.conf
│   ├── mango/                  # Wayland compositor
│   │   ├── appearance.conf
│   │   ├── config.conf
│   │   ├── input.conf
│   │   ├── keybinds.conf
│   │   └── monitors.conf
│   ├── mangobar/               # Custom status bar & scripts
│   │   ├── audio.sh
│   │   ├── config.jsonc
│   │   ├── headset-battery.sh
│   │   ├── power-menu.sh
│   │   └── style.css
│   ├── micro/                  # Terminal editor
│   │   ├── colorschemes/
│   │   │   └── wisteria.micro
│   │   ├── bindings.json
│   │   └── settings.json
│   ├── qt6ct/                  # Qt6 theming
│   │   ├── colors/
│   │   │   └── wisteria.conf
│   │   └── qt6ct.conf
│   ├── xdg-desktop-portal/     # Wayland portals
│   │   └── mango-portals.conf
│   ├── xdg-desktop-portal-wlr/
│   │   └── config
│   └── zed/                    # Code editor
│       ├── settings.json
│       └── themes/
│           └── wisteria.json
├── .local/
│   └── share/
│       └── color-schemes/
│           └── Wisteria.colors
└── README.md
