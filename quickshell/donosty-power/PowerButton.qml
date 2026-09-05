import QtQuick
import QtQuick.Controls

Item {
    id: root

    required property string icon
    required property string title
    required property color accent

    signal clicked()

    implicitWidth: 165
    implicitHeight: 82

    Rectangle {
        id: background

        anchors.fill: parent
        radius: 12
        color: Theme.surface
        border.width: 1
        border.color: mouseArea.containsMouse ? root.accent : Theme.forest

        Behavior on border.color {
            ColorAnimation { duration: 140 }
        }

        Rectangle {
            id: iconBox

            anchors {
                left: parent.left
                top: parent.top
                leftMargin: 12
                topMargin: 12
            }

            width: 34
            height: 34
            radius: 10

            color: Theme.background
            border.width: 1
            border.color: root.accent

            Text {
                anchors.centerIn: parent

                text: root.icon
                color: root.accent
                font.family: "JetBrainsMono Nerd Font Mono"
                font.pixelSize: 17
            }
        }

        Text {
            id: titleLabel

            anchors {
                left: iconBox.right
                right: parent.right
                verticalCenter: iconBox.verticalCenter
                leftMargin: 10
                rightMargin: 10
            }

            text: root.title
            color: Theme.cream
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            font.weight: Font.Medium
            elide: Text.ElideRight
        }

        MouseArea {
            id: mouseArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: root.clicked()
        }
    }
}
