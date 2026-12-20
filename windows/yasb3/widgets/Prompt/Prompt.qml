pragma ComponentBehavior: Bound

import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes

// Omarchy's darknet.prompt: `user@host:~$ <active window>`, the title typed out on each focus change, and a blinking
// block cursor. Shows only with theme: darknet; with chrono it takes no room.
Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        property string user: Environment.value("USERNAME").toLowerCase()
        property string host: Environment.value("COMPUTERNAME").toLowerCase()
        property int maxTitleWidth: 320
        property color promptColor: theme.colors.accent
        property color textColor: theme.colors.text
        property font font
        font.family: theme.bar.font.family
        font.pixelSize: theme.bar.font.pixelSize
        font.weight: Font.Bold
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }

    readonly property bool shown: theme.variant === "darknet"
    readonly property string title: tracker.hasWindow ? tracker.text : ""
    property string typed: ""
    property int typeIndex: 0
    property bool cursorOn: true

    visible: shown
    implicitWidth: shown ? row.implicitWidth : 0
    implicitHeight: shown ? row.implicitHeight : 0

    // Typewriter: about 14 ms a step, long titles still land in about a third of a second
    onTitleChanged: {
        typeIndex = 0
        typed = ""
        typer.restart()
    }

    ActiveWindowTracker {
        id: tracker

        screenName: root.bar.screenName
        label: "{win[title]}"
    }

    Timer {
        id: typer

        interval: 14
        repeat: true
        onTriggered: {
            root.typeIndex = Math.min(root.title.length, root.typeIndex + Math.max(1, Math.ceil(root.title.length / 24)))
            root.typed = root.title.slice(0, root.typeIndex)
            if (root.typeIndex >= root.title.length)
                stop()
        }
    }

    Timer {
        interval: 530
        repeat: true
        running: root.shown
        onTriggered: root.cursorOn = !root.cursorOn
    }

    Row {
        id: row

        anchors.verticalCenter: parent.verticalCenter

        Text {
            text: `${root.settings.user}@${root.settings.host}`
            textFormat: Text.PlainText
            color: root.settings.promptColor
            font: root.settings.font
        }

        Text {
            text: ":~$ "
            textFormat: Text.PlainText
            color: root.settings.textColor
            opacity: 0.6
            font: root.settings.font
        }

        Text {
            width: Math.min(implicitWidth, root.settings.maxTitleWidth)
            text: root.typed
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: root.settings.textColor
            font.family: root.settings.font.family
            font.pixelSize: root.settings.font.pixelSize
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(root.settings.font.pixelSize * 0.55)
            height: Math.round(root.settings.font.pixelSize * 1.05)
            color: root.settings.promptColor
            opacity: root.cursorOn ? 0.9 : 0
        }
    }
}
