import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

import "theme.js" as Theme

// macOS-style dynamic island for Hyprland.
// One transparent overlay per screen; the visible pill is the only clickable
// part of the window thanks to the input mask. Hover expands it, leaving
// collapses it.
PanelWindow {
    id: root

    // ---------- Screen / Hyprland ----------
    readonly property string monitorName: {
        const mon = Hyprland.monitorFor(root.screen);
        if (mon && mon.name)
            return mon.name;
        return root.screen ? (root.screen.name || "") : "";
    }

    readonly property var activeWorkspace: {
        const mon = Hyprland.monitorFor(root.screen);
        return mon ? mon.activeWorkspace : null;
    }

    readonly property string activeTagText: {
        const ws = root.activeWorkspace;
        if (!ws || !ws.name)
            return "–";
        const m = String(ws.name).match(/_(\d+)$/);
        return m ? m[1] : "•";
    }

    function workspaceByName(name) {
        const list = Hyprland.workspaces.values;
        for (let i = 0; i < list.length; ++i) {
            if (list[i] && list[i].name === name)
                return list[i];
        }
        return null;
    }

    function workspaceOccupied(ws) {
        if (!ws || !ws.toplevels || !ws.toplevels.values)
            return false;
        return ws.toplevels.values.length > 0;
    }

    function focusWorkspace(name) {
        if (Hyprland.usingLua)
            Hyprland.dispatch('hl.dsp.focus({ workspace = "' + name + '" })');
        else
            Hyprland.dispatch("workspace " + name);
    }

    // ---------- Clock ----------
    property var now: new Date()
    readonly property string timeText: Qt.formatDateTime(root.now, "HH:mm")
    readonly property string dateText: Qt.formatDateTime(root.now, "ddd dd MMM")

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    // ---------- Media (MPRIS) ----------
    readonly property var players: Mpris.players.values
    readonly property var player: {
        const list = root.players;
        if (!list)
            return null;
        for (let i = 0; i < list.length; ++i) {
            if (list[i] && list[i].isPlaying)
                return list[i];
        }
        return list.length > 0 ? list[0] : null;
    }
    readonly property bool isPlaying: root.player !== null && root.player.isPlaying
    readonly property string trackTitle: root.player
        ? (root.player.trackTitle || "Unknown Title")
        : "Nothing playing"
    readonly property string trackArtist: root.player
        ? (root.player.trackArtist || root.player.trackAlbum
            || (root.player.isPlaying ? "Playing" : "Paused"))
        : "No active player"
    readonly property string artUrl: root.player && root.player.trackArtUrl
        ? root.player.trackArtUrl
        : ""

    // ---------- Audio (wpctl, same sink handling as mangobar/audio.sh) ----------
    property int audioPct: 0
    property bool audioMuted: false

    function parseVolume(text) {
        const m = /Volume:\s*([0-9.]+)/.exec(text || "");
        if (!m)
            return;
        root.audioPct = Math.round(parseFloat(m[1]) * 100);
        root.audioMuted = (text || "").indexOf("[MUTED]") !== -1;
    }

    Process {
        id: volumeProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: root.parseVolume(this.text)
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!volumeProc.running) volumeProc.running = true
    }

    Process {
        id: actionProc
    }

    function runShell(cmd) {
        actionProc.exec(["sh", "-c", cmd]);
    }

    function toggleMute() {
        runShell("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle");
    }

    function changeVolume(step) {
        const sign = step > 0 ? "+" : "-";
        const amount = Math.abs(step);
        runShell("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ "
            + amount + "%" + sign);
    }

    // ---------- Controller / headset batteries (mangobar script) ----------
    property string devicesText: ""

    Process {
        id: devicesProc
        command: ["bash", "-c", "$HOME/.config/mangobar/devices.sh status"]
        stdout: StdioCollector {
            onStreamFinished: root.devicesText = (this.text || "").trim()
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!devicesProc.running) devicesProc.running = true
    }

    function toggleDevices() {
        devicesProc.exec(["bash", "-c",
            "$HOME/.config/mangobar/devices.sh toggle >/dev/null 2>&1; $HOME/.config/mangobar/devices.sh status"]);
    }

    // ---------- Power menu ----------
    function launchPowerMenu() {
        Quickshell.execDetached(["bash", "-c", "$HOME/.config/mangobar/power-menu.sh"]);
    }

    // ---------- Window ----------
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 168
    color: "transparent"
    aboveWindows: true
    // Reserve exactly the collapsed pill's strip so tiled windows start right
    // below it; the expanded panel still overlaps them.
    exclusiveZone: 28
    WlrLayershell.namespace: "quickshell-island"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {
        id: islandMask
        item: island
    }

    property bool expanded: false

    Timer {
        id: collapseTimer
        interval: 320
        repeat: false
        onTriggered: root.expanded = false
    }

    Rectangle {
        id: island

        anchors.horizontalCenter: parent.horizontalCenter
        y: 4
        width: root.expanded ? 460 : 150
        height: root.expanded ? 144 : 24
        radius: root.expanded ? 30 : 12
        color: Theme.bg
        border.width: 1
        border.color: Theme.cardBorder
        clip: true
        antialiasing: true

        onWidthChanged: islandMask.changed()
        onHeightChanged: islandMask.changed()
        onXChanged: islandMask.changed()
        onYChanged: islandMask.changed()

        Behavior on width {
            NumberAnimation { duration: 300; easing.type: Easing.OutQuart }
        }
        Behavior on height {
            NumberAnimation { duration: 300; easing.type: Easing.OutQuart }
        }
        Behavior on radius {
            NumberAnimation { duration: 300; easing.type: Easing.OutQuart }
        }

        HoverHandler {
            id: pillHover
            onHoveredChanged: {
                if (hovered) {
                    collapseTimer.stop();
                    root.expanded = true;
                } else {
                    collapseTimer.restart();
                }
            }
        }

        // ===================== Collapsed pill =====================
        Item {
            id: collapsedContent
            anchors.fill: parent
            opacity: root.expanded ? 0 : 1
            visible: opacity > 0.01

            Behavior on opacity {
                NumberAnimation {
                    duration: root.expanded ? 90 : 180
                    easing.type: Easing.OutCubic
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 13
                anchors.verticalCenter: parent.verticalCenter
                text: root.activeTagText
                color: Theme.accent
                font.family: Theme.font
                font.pixelSize: 12
                font.weight: Font.Bold
            }

            Text {
                anchors.centerIn: parent
                text: root.timeText
                color: Theme.bright
                font.family: Theme.font
                font.pixelSize: 12
                font.weight: Font.DemiBold
                font.letterSpacing: 0.5
            }

            EqBars {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                visible: root.player !== null
                active: root.isPlaying
                color: root.isPlaying ? Theme.accent : Theme.muted
                barCount: 3
                barWidth: 2
                spacing: 2
                maxHeight: 10
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                visible: root.player === null
                text: root.audioMuted ? "󰖁" : "󰕾"
                color: root.audioMuted ? Theme.urgent : Theme.muted
                font.family: Theme.font
                font.pixelSize: 12
            }
        }

        // ===================== Expanded island =====================
        Item {
            id: expandedContent
            width: 432
            height: 116
            anchors.centerIn: parent
            opacity: root.expanded ? 1 : 0
            visible: opacity > 0.01

            Behavior on opacity {
                NumberAnimation {
                    duration: root.expanded ? 210 : 80
                    easing.type: Easing.OutCubic
                }
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 8

                // ---------- Row 1: tags + date/time ----------
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    spacing: 4

                    Repeater {
                        model: 9

                        Rectangle {
                            id: tag
                            required property int index

                            readonly property string wsName: root.monitorName + "_" + (tag.index + 1)
                            readonly property var ws: root.workspaceByName(wsName)
                            // Compare names with the monitor's active workspace instead of
                            // trusting HyprlandWorkspace.active, which can lag behind events.
                            readonly property bool isActive: root.activeWorkspace !== null
                                && root.activeWorkspace.name === wsName
                            readonly property bool isOccupied: root.workspaceOccupied(ws)
                            readonly property bool isUrgent: ws ? ws.urgent : false

                            Layout.preferredWidth: 27
                            Layout.preferredHeight: 27
                            Layout.alignment: Qt.AlignVCenter
                            radius: 9
                            color: isActive
                                ? Theme.accent
                                : (tagMouse.containsMouse ? Theme.hover : Theme.chip)
                            border.width: 1
                            border.color: isActive ? Theme.accent : Theme.chipBorder
                            antialiasing: true

                            Behavior on color {
                                ColorAnimation { duration: 120 }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: tag.index + 1
                                color: tag.isActive
                                    ? Theme.textOnAccent
                                    : (tag.isUrgent ? Theme.urgent
                                        : (tag.isOccupied ? Theme.bright : Theme.dim))
                                font.family: Theme.font
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }

                            MouseArea {
                                id: tagMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.focusWorkspace(tag.wsName)
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    RowLayout {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 10

                        Text {
                            Layout.alignment: Qt.AlignVCenter
                            text: root.dateText
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 11
                            font.letterSpacing: 0.3
                        }

                        Text {
                            Layout.alignment: Qt.AlignVCenter
                            text: root.timeText
                            color: Theme.bright
                            font.family: Theme.font
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                            font.letterSpacing: 0.5
                        }
                    }
                }

                // ---------- Row 2: media card ----------
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    radius: 14
                    color: Theme.card
                    border.width: 1
                    border.color: Theme.cardBorder
                    antialiasing: true

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 9
                        anchors.rightMargin: 7
                        spacing: 10

                        ClippingRectangle {
                            Layout.preferredWidth: 34
                            Layout.preferredHeight: 34
                            Layout.alignment: Qt.AlignVCenter
                            radius: 9
                            color: "#1c1930"

                            Text {
                                anchors.centerIn: parent
                                text: "󰎆"
                                color: Theme.accent
                                font.family: Theme.font
                                font.pixelSize: 16
                            }

                            Image {
                                anchors.fill: parent
                                source: root.artUrl
                                sourceSize: Qt.size(68, 68)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                                visible: status === Image.Ready
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 1

                            Text {
                                Layout.fillWidth: true
                                text: root.trackTitle
                                color: Theme.bright
                                font.family: Theme.font
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: root.trackArtist
                                color: Theme.muted
                                font.family: Theme.font
                                font.pixelSize: 10
                                elide: Text.ElideRight
                            }
                        }

                        EqBars {
                            Layout.alignment: Qt.AlignVCenter
                            Layout.preferredWidth: implicitWidth
                            Layout.preferredHeight: 12
                            visible: root.player !== null
                            active: root.isPlaying
                            color: Theme.accent
                            maxHeight: 12
                        }

                        IconButton {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                            Layout.alignment: Qt.AlignVCenter
                            glyph: "󰒮"
                            baseColor: Theme.muted
                            hoverColor: Theme.bright
                            fontFamily: Theme.font
                            iconSize: 13
                            available: root.player !== null && root.player.canGoPrevious
                            onClicked: if (root.player) root.player.previous()
                        }

                        IconButton {
                            Layout.preferredWidth: 28
                            Layout.preferredHeight: 28
                            Layout.alignment: Qt.AlignVCenter
                            glyph: root.isPlaying ? "󰏤" : "󰐊"
                            baseColor: Theme.accent
                            hoverColor: Theme.bright
                            active: root.isPlaying
                            activeColor: Theme.accent
                            hoverBackground: "#26ffffff"
                            fontFamily: Theme.font
                            iconSize: 16
                            available: root.player !== null && root.player.canTogglePlaying
                            onClicked: if (root.player) root.player.togglePlaying()
                        }

                        IconButton {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                            Layout.alignment: Qt.AlignVCenter
                            glyph: "󰒭"
                            baseColor: Theme.muted
                            hoverColor: Theme.bright
                            fontFamily: Theme.font
                            iconSize: 13
                            available: root.player !== null && root.player.canGoNext
                            onClicked: if (root.player) root.player.next()
                        }
                    }
                }

                // ---------- Row 3: audio / devices / power ----------
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 24
                    spacing: 8

                    RowLayout {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 4

                        IconButton {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                            glyph: root.audioMuted ? "󰖁" : "󰕾"
                            active: root.audioMuted
                            activeColor: Theme.urgent
                            baseColor: root.audioMuted ? Theme.urgent : Theme.muted
                            hoverColor: Theme.bright
                            fontFamily: Theme.font
                            iconSize: 13
                            onClicked: root.toggleMute()
                        }

                        Rectangle {
                            Layout.preferredWidth: 64
                            Layout.preferredHeight: 4
                            Layout.alignment: Qt.AlignVCenter
                            radius: 2
                            color: Theme.track

                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(100, root.audioPct)) / 100
                                height: parent.height
                                radius: 2
                                color: root.audioMuted ? Theme.muted : Theme.accent

                                Behavior on width {
                                    NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                anchors.topMargin: -9
                                anchors.bottomMargin: -9
                                onWheel: function (wheel) {
                                    if (wheel.angleDelta.y > 0)
                                        root.changeVolume(5);
                                    else if (wheel.angleDelta.y < 0)
                                        root.changeVolume(-5);
                                    wheel.accepted = true;
                                }
                            }
                        }

                        Text {
                            Layout.alignment: Qt.AlignVCenter
                            Layout.preferredWidth: 32
                            text: root.audioPct + "%"
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 11
                        }
                    }

                    Rectangle {
                        id: devicesChip
                        visible: root.devicesText.length > 0
                        Layout.preferredWidth: devicesLabel.implicitWidth + 14
                        Layout.preferredHeight: 22
                        Layout.alignment: Qt.AlignVCenter
                        radius: 7
                        color: deviceMouse.containsMouse ? Theme.hover : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: 120 }
                        }

                        Text {
                            id: devicesLabel
                            anchors.centerIn: parent
                            text: root.devicesText
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 12
                            font.letterSpacing: 0.5
                        }

                        MouseArea {
                            id: deviceMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleDevices()
                        }
                    }

                    Item { Layout.fillWidth: true }

                    IconButton {
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 24
                        Layout.alignment: Qt.AlignVCenter
                        glyph: "󰐥"
                        baseColor: Theme.muted
                        hoverColor: Theme.urgent
                        hoverBackground: "#26eb6f92"
                        fontFamily: Theme.font
                        iconSize: 14
                        onClicked: root.launchPowerMenu()
                    }
                }
            }
        }
    }
}
