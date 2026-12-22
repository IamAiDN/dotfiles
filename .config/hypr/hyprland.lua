-- Hyprland configuration.
-- Entry point: environment, autostart and module loading.

require("monitors")
require("appearance")
require("input")
require("rules")
require("keybinds")

-----------------------
---- ENVIRONMENT ----
-----------------------

hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("XCURSOR_SIZE", "22")
hl.env("HYPRCURSOR_SIZE", "22")

hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
hl.env("AQ_NO_ATOMIC", "1")
hl.env("AQ_DRM_DEVICES", "/dev/dri/card1")

-----------------------
---- AUTOSTART ----
-----------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("command -v hyprpaper >/dev/null 2>&1 && hyprpaper")
    hl.exec_cmd("PATH=\"$HOME/.cargo/bin:$PATH\"; command -v risland >/dev/null 2>&1 && exec risland > \"$XDG_RUNTIME_DIR/risland.log\" 2>&1")
    hl.exec_cmd("[ -x /usr/lib/hyprpolkitagent/hyprpolkitagent ] && /usr/lib/hyprpolkitagent/hyprpolkitagent")
    hl.exec_cmd("command -v discord >/dev/null 2>&1 && discord")
    hl.exec_cmd("command -v steam >/dev/null 2>&1 && steam -silent")
    hl.exec_cmd("command -v gsr-ui >/dev/null 2>&1 && gsr-ui")
end)
