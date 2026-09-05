import QtQuick

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property color accent: Theme.green

    signal clicked()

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
        ColorAnimation {
            duration: 140
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: 140
        }
    }

    Text {
        anchors {
            left: parent.left
            top: parent.top

            leftMargin: 16
            topMargin: 14
        }

        text: root.icon

        color: root.accent

	font.family: "JetBrainsMono Nerd Font Mono"
	font.styleName: "Regular"
        font.pixelSize: 22
    }

    Text {
        anchors {
            left: parent.left
            bottom: parent.bottom

            leftMargin: 16
            bottomMargin: 26
        }

        text: root.title

        color: Theme.cream

        font.family: "JetBrains Mono"
	font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        anchors {
            left: parent.left
            bottom: parent.bottom

            leftMargin: 16
            bottomMargin: 11
        }

        text: root.subtitle

        color: Theme.mutedDark

        font.family: "JetBrains Mono"
        font.pixelSize: 10
    }

    MouseArea {
        id: mouse

        anchors.fill: parent

        hoverEnabled: true

        cursorShape: Qt.PointingHandCursor

        onClicked: root.clicked()
    }
}
