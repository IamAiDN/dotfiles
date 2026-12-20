import QtQuick

// Tiny animated equalizer used in the collapsed pill and the media card.
Item {
    id: root

    property bool active: true
    property color color: "#9d7cd8"
    property int barCount: 4
    property real barWidth: 2.2
    property real spacing: 2.2
    property real maxHeight: 14
    property int phase: 0

    implicitWidth: barCount * barWidth + (barCount - 1) * spacing
    implicitHeight: maxHeight

    Timer {
        interval: 140
        running: root.active
        repeat: true
        onTriggered: root.phase = (root.phase + 1) % 8
    }

    Repeater {
        model: root.barCount
        Rectangle {
            required property int index

            x: index * (root.barWidth + root.spacing)
            anchors.bottom: parent.bottom
            width: root.barWidth
            height: root.active
                ? root.barWidth + (root.maxHeight - root.barWidth)
                    * Math.abs(Math.sin((root.phase + index * 1.7) * 0.8))
                : root.barWidth
            radius: width / 2
            color: root.color
            antialiasing: true

            Behavior on height {
                NumberAnimation { duration: 130; easing.type: Easing.InOutSine }
            }
        }
    }
}
