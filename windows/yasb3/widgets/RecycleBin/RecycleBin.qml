pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import Yasb.Themes

// chrono's bin (V2 RecycleBinWidget): an icon, empty or full, and the bin's size. Left-click opens the bin,
// middle-click empties it, after Windows asks to confirm. YASB 3 has the RecycleBin service but no widget for it.
Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        property string emptyIcon: "\udb82\ude7a"
        property string filledIcon: "\udb82\ude79"
        property int iconSize: theme.bar.iconFont.pixelSize
        property color textColor: theme.colors.text
        // Nerd Font glyphs, as in V2
        property font iconFont
        iconFont.family: "JetBrainsMono NFP"
        property font font
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }

    function size(bytes: real): string {
        const units = ["B", "KB", "MB", "GB", "TB"]
        let unit = 0
        while (bytes >= 1024 && unit < units.length - 1) {
            bytes /= 1024
            unit++
        }
        return `${bytes.toFixed(unit === 0 ? 0 : 1)} ${units[unit]}`
    }

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RecycleBin {
        id: bin
    }

    Row {
        id: row

        height: parent.height
        spacing: 4

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: bin.itemCount > 0 ? root.settings.filledIcon : root.settings.emptyIcon
            color: root.settings.textColor
            font.family: root.settings.iconFont.family
            font.pixelSize: root.settings.iconSize
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: `(${root.size(bin.sizeBytes)})`
            textFormat: Text.PlainText
            color: root.settings.textColor
            font: root.settings.font
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => mouse.button === Qt.MiddleButton ? bin.empty() : bin.open()
    }
}
