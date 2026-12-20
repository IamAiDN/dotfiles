import Quickshell
import QtQuick

// Hyprland-only "dynamic island" bar prototype.
// Run with: qs -c island
ShellRoot {
    Variants {
        model: Quickshell.screens

        Island {
            required property var modelData
            screen: modelData
        }
    }
}
