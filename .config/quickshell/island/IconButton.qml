import QtQuick

// Small hoverable icon button used for media / power controls.
Item {
    id: root

    property string glyph: ""
    property bool available: true
    property bool active: false
    property color activeColor: "#9d7cd8"
    property color baseColor: "#8b84a3"
    property color hoverColor: "#f7f3fc"
    property color hoverBackground: "#1fffffff"
    property int iconSize: 14
    property string fontFamily: "OpenMono Nerd"
    signal clicked()

    implicitWidth: 26
    implicitHeight: 26
    opacity: available ? 1 : 0.32

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: mouse.containsMouse && root.available ? root.hoverBackground : "transparent"

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }

    Text {
        anchors.centerIn: parent
        text: root.glyph
        color: root.active
            ? root.activeColor
            : (mouse.containsMouse && root.available ? root.hoverColor : root.baseColor)
        font.family: root.fontFamily
        font.pixelSize: root.iconSize
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.available
        cursorShape: root.available ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }
}
