#!/usr/bin/env bash
#
# Fresh-install / disaster-recovery script for these dotfiles.
#
# Installs the core Wayland desktop packages, links the tracked configs into
# $HOME, and applies the small machine-specific fixups. Existing files are
# moved into ~/.dotfiles-backup/<timestamp>/ rather than deleted.
#
# Usage: ./install.sh [--dry-run] [--no-packages] [--yes]
#
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO="$SCRIPT_DIR"

DRY_RUN=0
INSTALL_PACKAGES=1
ASSUME_YES=0
CONFIRM=()

HELPER=""
BACKUP_DIR=""

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------

if [ -t 1 ]; then
	C_BLUE=$'\033[1;34m'
	C_GREEN=$'\033[1;32m'
	C_YELLOW=$'\033[1;33m'
	C_RED=$'\033[1;31m'
	C_RESET=$'\033[0m'
else
	C_BLUE=''
	C_GREEN=''
	C_YELLOW=''
	C_RED=''
	C_RESET=''
fi

log()  { printf '%s==>%s %s\n' "$C_BLUE" "$C_RESET" "$*"; }
ok()   { printf '%s  ok%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf '%swarning:%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
die()  { printf '%serror:%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }

run() {
	if [ "$DRY_RUN" -eq 1 ]; then
		printf '  [dry-run] %s\n' "$*"
		return 0
	fi
	"$@"
}

# ---------------------------------------------------------------------------
# Options
# ---------------------------------------------------------------------------

usage() {
	cat <<'EOF'
Usage: ./install.sh [options]

Installs the core desktop packages and links these dotfiles into $HOME.

Options:
  --dry-run       Show what would happen without changing anything
  --no-packages   Skip pacman/AUR package installation
  -y, --yes       Pass --noconfirm to pacman and the AUR helper
  -h, --help      Show this help

Anything already at a target path is moved to
~/.dotfiles-backup/<timestamp>/ before it is replaced.
EOF
}

parse_args() {
	while (($#)); do
		case "$1" in
			--dry-run)
				DRY_RUN=1
				;;
			--no-packages)
				INSTALL_PACKAGES=0
				;;
			-y | --yes)
				ASSUME_YES=1
				;;
			-h | --help)
				usage
				exit 0
				;;
			*)
				die "Unknown option: $1 (try --help)"
				;;
		esac
		shift
	done

	if [ "$ASSUME_YES" -eq 1 ]; then
		CONFIRM=(--noconfirm)
	fi
}

# ---------------------------------------------------------------------------
# Environment checks
# ---------------------------------------------------------------------------

is_arch() {
	[ -r /etc/os-release ] || return 1
	# shellcheck disable=SC1091
	. /etc/os-release
	[[ "${ID:-}" == "arch" || "${ID_LIKE:-}" == *arch* ]]
}

check_environment() {
	if [ "$(id -u)" -eq 0 ]; then
		die "Do not run this as root; it installs into \$HOME."
	fi

	[ -n "${HOME:-}" ] && [ -d "$HOME" ] || die "\$HOME is not set or missing."
	[ -d "$REPO/.config" ] || die "Run this from the dotfiles repository."
	[ -f "$REPO/wp.png" ] || die "Missing $REPO/wp.png"

	if [ "$INSTALL_PACKAGES" -eq 1 ]; then
		is_arch || die "This script targets Arch Linux (no pacman detected)."
		command -v pacman >/dev/null 2>&1 || die "pacman not found."
		command -v sudo >/dev/null 2>&1 || die "sudo not found."
		if [ "$DRY_RUN" -eq 0 ]; then
			sudo -v || die "Could not authenticate with sudo."
		fi
	else
		is_arch || warn "Not an Arch system; continuing because --no-packages was given."
	fi
}

# ---------------------------------------------------------------------------
# Packages
# ---------------------------------------------------------------------------

PACMAN_PACKAGES=(
	# Build tools (needed to bootstrap an AUR helper if one is missing)
	base-devel git

	# Compositors and desktop shell (Mango kept as fallback, Hyprland primary)
	mangowm hyprland swaybg kitty fuzzel dunst

	# Hyprland ecosystem (wallpaper, polkit agent, GUI utilities, Quickshell bar)
	hyprpaper hyprpolkitagent hyprland-guiutils quickshell

	# Audio and media
	pipewire pipewire-audio pipewire-pulse pipewire-alsa wireplumber playerctl

	# Screenshots and recording
	grim slurp wl-clipboard
	gpu-screen-recorder gpu-screen-recorder-ui gpu-screen-recorder-notification

	# Fonts, icons, Qt theming
	ttf-cascadia-code-nerd noto-fonts noto-fonts-emoji papirus-icon-theme qt6ct

	# Wayland portals (wlr for the Mango fallback, hyprland for Hyprland)
	xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr xdg-desktop-portal-hyprland

	# Used by the bar / power menu / headset / bluetooth scripts
	efibootmgr solaar upower bluez bluez-utils libnotify

	# Small utilities used by the configs
	micro fastfetch github-cli yazi
)

AUR_PACKAGES=(
	mangobar-git
)

ensure_aur_helper() {
	if command -v yay >/dev/null 2>&1; then
		HELPER="yay"
		return
	fi
	if command -v paru >/dev/null 2>&1; then
		HELPER="paru"
		return
	fi

	log "No AUR helper found; bootstrapping yay-bin"
	if [ "$DRY_RUN" -eq 1 ]; then
		printf '  [dry-run] git clone https://aur.archlinux.org/yay-bin.git\n'
		printf '  [dry-run] (cd yay-bin && makepkg -si --noconfirm)\n'
		HELPER="yay"
		return
	fi

	local tmp
	tmp="$(mktemp -d)"
	if ! git clone --depth=1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"; then
		rm -rf "$tmp"
		die "Could not clone yay-bin."
	fi
	if ! (cd "$tmp/yay-bin" && makepkg -si --noconfirm); then
		rm -rf "$tmp"
		die "Building yay-bin failed."
	fi
	rm -rf "$tmp"

	command -v yay >/dev/null 2>&1 || die "yay was built but is not on PATH."
	HELPER="yay"
}

install_packages() {
	if [ "$INSTALL_PACKAGES" -eq 0 ]; then
		log "Skipping package installation (--no-packages)"
		return
	fi

	log "Installing official-repo packages"
	run sudo pacman -Syu --needed "${CONFIRM[@]}" "${PACMAN_PACKAGES[@]}"

	ensure_aur_helper

	log "Installing AUR packages"
	run "$HELPER" -S --needed "${CONFIRM[@]}" "${AUR_PACKAGES[@]}"
}

# ---------------------------------------------------------------------------
# Linking
# ---------------------------------------------------------------------------

ensure_backup_dir() {
	if [ -z "$BACKUP_DIR" ]; then
		BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
		mkdir -p "$BACKUP_DIR"
	fi
}

backup_path() {
	local path="$1"
	local rel

	case "$path" in
		"$HOME"/*) rel="${path#"$HOME"/}" ;;
		*) rel="${path#/}" ;;
	esac

	ensure_backup_dir
	mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
	mv "$path" "$BACKUP_DIR/$rel"
	ok "backed up $path -> $BACKUP_DIR/$rel"
}

# link_path SRC DEST
link_path() {
	local src="$1"
	local dest="$2"

	if [ ! -e "$src" ] && [ ! -L "$src" ]; then
		die "Missing source: $src"
	fi

	if [ -L "$dest" ] && [ "$(readlink -f "$dest" 2>/dev/null || true)" = "$(readlink -f "$src")" ]; then
		ok "$dest"
		return
	fi

	if [ -e "$dest" ] || [ -L "$dest" ]; then
		if [ "$DRY_RUN" -eq 1 ]; then
			printf '  [dry-run] would back up %s\n' "$dest"
		else
			backup_path "$dest"
		fi
	fi

	run mkdir -p "$(dirname "$dest")"
	run ln -sfn "$src" "$dest"
	ok "$dest -> $src"
}

# link_item PATH (relative to both $REPO and $HOME)
link_item() {
	link_path "$REPO/$1" "$HOME/$1"
}

LINKS=(
	.bashrc
	.bash_profile
	.gitconfig
	.config/dunst
	.config/fastfetch
	.config/fuzzel
	.config/kitty
	.config/luciole
	.config/mango
	.config/mangobar
	.config/micro
	.config/qt6ct
	.config/gtk-3.0
	.config/gtk-4.0
	.config/hypr
	.config/quickshell
	.config/fontconfig
	.config/xdg-desktop-portal
	.config/xdg-desktop-portal-wlr
	.config/yazi
	.config/zed
	.local/share/color-schemes/Wisteria.colors
)

deploy_godot() {
	local dest="$HOME/.config/godot"

	# Godot writes editor_settings-*.tres, recent_dirs, etc. here, so keep the
	# directory real and link only the tracked theme helpers into it.
	if [ -L "$dest" ] || { [ -e "$dest" ] && [ ! -d "$dest" ]; }; then
		if [ "$DRY_RUN" -eq 1 ]; then
			printf '  [dry-run] would replace %s with a real directory\n' "$dest"
		else
			backup_path "$dest"
			mkdir -p "$dest"
		fi
	elif [ ! -d "$dest" ]; then
		run mkdir -p "$dest"
	fi

	link_item ".config/godot/apply.sh"
	link_item ".config/godot/revert.sh"
	link_item ".config/godot/text_editor_themes"
}

# Papirus bakes its folder colour into the SVGs, so it cannot follow
# colors.toml. Build a small user theme that inherits Papirus-Dark and only
# overrides the folder icons, recoloured to the Wisteria accent.
deploy_wisteria_icons() {
	local src="/usr/share/icons/Papirus-Dark"
	local dest="$HOME/.local/share/icons/Papirus-Dark-Wisteria"
	local names="folder inode-directory folder-documents folder-download
		folder-music folder-pictures folder-publicshare folder-remote
		folder-templates folder-videos user-home user-desktop"
	local sizes="16x16 22x22 24x24 32x32 48x48 64x64 96x96 128x128"

	if [ ! -d "$src" ]; then
		warn "Papirus-Dark not installed; skipping Wisteria folder icons."
		return
	fi

	log "Generating Wisteria folder icons from Papirus-Dark"
	if [ "$DRY_RUN" -eq 1 ]; then
		printf '  [dry-run] build %s\n' "$dest"
		return
	fi

	rm -rf "$dest"
	local size name file source pixels dirs=""
	for size in $sizes; do
		mkdir -p "$dest/$size/places"
		dirs="${dirs:+$dirs,}$size/places"
		for name in $names; do
			file="$(readlink -f "$src/$size/places/$name.svg" 2>/dev/null || true)"
			[ -f "$file" ] || continue
			sed -e 's/#5294e2/#9d7cd8/gI' \
				-e 's/#4877b1/#7d60ad/gI' \
				-e 's/#1d344f/#3b2a63/gI' \
				"$file" > "$dest/$size/places/$name.svg"
		done
	done

	{
		printf '[Icon Theme]\n'
		printf 'Name=Papirus-Dark-Wisteria\n'
		printf 'Comment=Wisteria folder colours on top of Papirus-Dark\n'
		printf 'Inherits=Papirus-Dark\n'
		printf 'FollowsColorScheme=true\n\n'
		printf 'Directories=%s\n' "$dirs"
		for size in $sizes; do
			pixels="${size%x*}"
			printf '\n[%s/places]\nSize=%s\nType=Fixed\nContext=Places\n' \
				"$size" "$pixels"
		done
	} > "$dest/index.theme"

	ok "$dest"
}

deploy_dotfiles() {
	log "Linking dotfiles into $HOME"

	local item
	for item in "${LINKS[@]}"; do
		link_item "$item"
	done

	deploy_godot
	deploy_wisteria_icons

	log "Linking wallpaper"
	link_path "$REPO/wp.png" "$HOME/Pictures/wp/wp.png"
}

# ---------------------------------------------------------------------------
# Fixups that depend on the machine
# ---------------------------------------------------------------------------

fix_qt6ct_path() {
	local conf="$REPO/.config/qt6ct/qt6ct.conf"
	local desired="color_scheme_path=$HOME/.config/qt6ct/colors/wisteria.conf"

	if grep -qxF "$desired" "$conf" 2>/dev/null; then
		ok "qt6ct color scheme path"
		return
	fi

	log "Pointing qt6ct at $HOME/.config/qt6ct/colors/wisteria.conf"
	# qt6ct is symlinked from the repo, so this updates the tracked file.
	run sed -i "s|^color_scheme_path=.*$|$desired|" "$conf"
}

# adjust_exec_once CMD "exec_once=line"
# Comments the line out when CMD is missing, and restores it when CMD exists.
adjust_exec_once() {
	local cmd="$1"
	local line="$2"
	local conf="$REPO/.config/mango/config.conf"

	if command -v "$cmd" >/dev/null 2>&1; then
		if grep -qxF "# $line" "$conf"; then
			log "Re-enabling startup entry for installed app: $cmd"
			run sed -i "s|^# ${line}$|${line}|" "$conf"
		fi
	else
		if grep -qxF "$line" "$conf"; then
			log "Disabling startup entry for missing app: $cmd"
			run sed -i "s|^${line}$|# ${line}|" "$conf"
		fi
	fi
}

apply_fixups() {
	log "Applying machine-specific fixups"
	fix_qt6ct_path
	adjust_exec_once steam "exec_once=steam -silent"
	adjust_exec_once discord "exec_once=discord"
}

# ---------------------------------------------------------------------------
# Post-install
# ---------------------------------------------------------------------------

post_install() {
	if command -v fc-cache >/dev/null 2>&1; then
		if [ "$DRY_RUN" -eq 1 ]; then
			printf '  [dry-run] fc-cache -f\n'
		else
			fc-cache -f >/dev/null 2>&1 || warn "fc-cache failed; fonts may need a re-login."
		fi
	fi

	command -v gsettings >/dev/null 2>&1 && gsettings set org.gnome.desktop.interface font-name 'OpenMono Nerd 12'
	command -v gsettings >/dev/null 2>&1 && gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark-Wisteria'

	if compgen -G "$HOME/.config/godot/editor_settings-4.*.tres" >/dev/null; then
		if [ -x "$HOME/.config/godot/apply.sh" ]; then
			run "$HOME/.config/godot/apply.sh" || warn "Could not apply the Godot theme; open Godot once, close it, then run ~/.config/godot/apply.sh."
		fi
	else
		log "Godot has no editor settings yet; open Godot once, then run ~/.config/godot/apply.sh."
	fi
}

# ---------------------------------------------------------------------------
# Wrap-up
# ---------------------------------------------------------------------------

summary() {
	printf '\n'
	log "Done."

	if [ -n "$BACKUP_DIR" ]; then
		log "Previous configs were saved in $BACKUP_DIR"
	fi

	printf '\n'
	log "Next steps"
	printf '  - Log out and pick Mango from your login manager, or start it from a TTY.\n'
	printf '  - Review ~/.config/mango/monitors.conf (outputs and layout are machine-specific).\n'
	printf '  - Review ~/.config/mangobar/audio.sh (audio sink names are machine-specific).\n'
	printf '  - Make sure efibootmgr lists a "Windows Boot Manager" entry (the power menu finds it by label).\n'
	printf '  - Run "gh auth login" if you want the dotsync shell function to push.\n'
}

main() {
	parse_args "$@"
	check_environment
	install_packages
	deploy_dotfiles
	apply_fixups
	post_install
	summary
}

main "$@"
