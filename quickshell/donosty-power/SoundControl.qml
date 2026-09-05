import QtQuick
import QtQuick.Controls

Rectangle {
    id: root

    property var audioSink: null
    property color accent: Theme.cream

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

        text: {
            if (!root.audioSink)
                return "󰖁"
            if (root.audioSink.audio.muted)
                return "󰝟"
            if (root.audioSink.audio.volume <= 0)
                return "󰕿"
            if (root.audioSink.audio.volume < 0.5)
                return "󰖀"
            return "󰕾"
        }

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
        text: "Sound"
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

        text: root.audioSink
            ? Math.round(Math.max(0, Math.min(1.5, root.audioSink.audio.volume)) * 100) + "%"
            : "—"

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

            width: parent.width * Math.max(0, Math.min(1.5, root.audioSink ? root.audioSink.audio.volume : 0)) / 1.5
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

            x: parent.width * Math.max(0, Math.min(1.5, root.audioSink ? root.audioSink.audio.volume : 0)) / 1.5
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
                if (!root.audioSink)
                    return

                const clamped = Math.max(0, Math.min(width, xpos))
                const percent = Math.round((clamped / width) * 150)

                root.audioSink.audio.volume = percent / 100

                if (root.audioSink.audio.muted && percent > 0)
                    root.audioSink.audio.muted = false
            }

            onPressed: {
                root.forceActiveFocus()
                setFromPosition(mouse.x)
            }
            onPositionChanged: {
                if (pressed)
                    setFromPosition(mouse.x)
            }
        }
    }

    MouseArea {
        anchors {
            left: parent.left
            top: parent.top
            leftMargin: 10
            topMargin: 8
        }

        width: 26
        height: 26
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (root.audioSink)
                root.audioSink.audio.muted = !root.audioSink.audio.muted
        }
    }

    Keys.onLeftPressed: {
        if (!root.audioSink)
            return

        const next = Math.max(0, Math.round(root.audioSink.audio.volume * 100) - 1)
        root.audioSink.audio.volume = next / 100

        if (root.audioSink.audio.muted && next > 0)
            root.audioSink.audio.muted = false
    }

    Keys.onRightPressed: {
        if (!root.audioSink)
            return

        const next = Math.min(150, Math.round(root.audioSink.audio.volume * 100) + 1)
        root.audioSink.audio.volume = next / 100

        if (root.audioSink.audio.muted && next > 0)
            root.audioSink.audio.muted = false
    }

    activeFocusOnTab: true
    focus: false
}
