pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import Yasb.Themes

// chrono's glazewm_restore (V2 CustomWidget): a button that runs glazewm-workspace-restore.ps1 to fix GlazeWM's
// workspace state. Right-click shows "Fix GlazeWM" beside the icon.
Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        property string icon: "\uf021"
        property string alternateLabel: "Fix GlazeWM"
        property string script: "C:/Users/nucle/.glzr/glazewm/glazewm-workspace-restore.ps1"
        property color textColor: theme.colors.text
        property font iconFont
        iconFont.family: "JetBrainsMono NFP"
        property font font
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }

    property bool showAlternate: false

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Process {
        id: restore

        command: ["powershell.exe", "-ExecutionPolicy", "Bypass", "-File", root.settings.script]
    }

    Row {
        id: row

        height: parent.height
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.settings.icon
            color: root.settings.textColor
            font.family: root.settings.iconFont.family
            font.pixelSize: 14
            opacity: restore.running ? 0.4 : 1
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.showAlternate
            text: root.settings.alternateLabel
            textFormat: Text.PlainText
            color: root.settings.textColor
            font: root.settings.font
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => mouse.button === Qt.LeftButton ? restore.run() : root.showAlternate = !root.showAlternate
    }
}
