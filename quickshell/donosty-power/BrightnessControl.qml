import QtQuick

Rectangle {
    id: root

    property int value: 100
    property color accent: Theme.beige

    signal brightnessChanged(int value)

    implicitWidth: 170
    implicitHeight: 85

    radius: Theme.buttonRadius

    color: mouse.containsMouse
        ? Theme.surfaceHover
        : Theme.surface

    border.width: 1
    border.color: mouse.containsMouse
        ? root.accent
        : Theme.forest

    Behavior on color {
        ColorAnimation { duration: 140 }
    }

    Behavior on border.color {
        ColorAnimation { duration: 140 }
    }

    Text {
        anchors {
            left: parent.left
            top: parent.top
            leftMargin: 16
            topMargin: 13
        }

        text: "󰃠"
        color: root.accent

        font.family: "JetBrainsMono Nerd Font Mono"
        font.pixelSize: 20
    }

    Text {
        anchors {
            left: parent.left
            top: parent.top
            leftMargin: 44
            topMargin: 13
        }

        width: 72
        elide: Text.ElideRight
        text: "Brightness"
        color: Theme.cream

        font.family: "JetBrains Mono"
        font.pixelSize: 12
        font.weight: Font.Medium
    }

    Text {
        anchors {
            right: parent.right
            top: parent.top
            rightMargin: 16
            topMargin: 14
        }

        text: root.value + "%"
        color: Theme.beige

        font.family: "JetBrains Mono"
        font.pixelSize: 11
    }

    Rectangle {
        id: track

        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            leftMargin: 16
            rightMargin: 16
            bottomMargin: 17
        }

        height: 7
        radius: 4
        color: Theme.mutedDark

        Rectangle {
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
            }

            width: parent.width * Math.max(0, Math.min(root.value, 100)) / 100
            radius: 4
            color: root.accent

            Behavior on width {
                NumberAnimation {
                    duration: 90
                    easing.type: Easing.OutCubic
                }
            }
        }

        Rectangle {
            width: 14
            height: 14
            radius: 7

            x: parent.width * Math.max(0, Math.min(root.value, 100)) / 100
                 - width / 2

            anchors.verticalCenter: parent.verticalCenter

            color: Theme.cream
            border.width: 2
            border.color: root.accent

            Behavior on x {
                NumberAnimation {
                    duration: 90
                    easing.type: Easing.OutCubic
                }
            }
        }

        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            function setFromPosition(xpos) {
                const clamped = Math.max(0, Math.min(width, xpos))
                const percent = Math.round((clamped / width) * 100)
                root.brightnessChanged(percent)
            }

            onPressed: setFromPosition(mouse.x)
            onPositionChanged: {
                if (pressed)
                    setFromPosition(mouse.x)
            }
        }
    }
}
