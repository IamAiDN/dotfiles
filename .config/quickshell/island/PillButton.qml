import QtQuick

// Compact labelled button used for confirm/cancel actions in the island.
Item {
    id: root

    property string label: ""
    property color bgColor: "transparent"
    property color hoverColor: "#1fffffff"
    property color borderColor: "transparent"
    property color textColor: "#e8e3f2"
    property string fontFamily: "OpenMono Nerd"
    property int fontSize: 11
    signal clicked()

    implicitWidth: 82
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: mouse.containsMouse ? root.hoverColor : root.bgColor
        border.width: 1
        border.color: root.borderColor
        antialiasing: true

        Behavior on color {
            ColorAnimation { duration: 120 }
        }

        Text {
            anchors.centerIn: parent
            text: root.label
            color: root.textColor
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.weight: Font.DemiBold
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
