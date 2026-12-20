pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../common" as Kit

// chrono's burpcord (V2 CustomWidget): Burp Suite's activity from burpcord-status.ps1, every 8 s. Left-click shows
// the detail and state instead. Burp's REST API key comes from BURP_API_KEY, in YASB's .env or Windows.
Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        property string icon: "\uf188"
        property int interval: 8000
        property string label: "{activity}"
        property string alternateLabel: "{detail} | {state}"
        property color iconColor: "#fe640b"                 // .burpcord-widget .label span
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
    readonly property var status: burp.data ?? {}
    readonly property string text: (showAlternate ? settings.alternateLabel : settings.label)
        .replace(/\{(\w+)\}/g, (match, key) => root.status[key] ?? "")

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Process {
        id: burp

        command: ["pwsh.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-NonInteractive", "-File",
            decodeURIComponent(Qt.resolvedUrl("burpcord-status.ps1").toString().replace("file:///", "")),
            "-ApiKey", Environment.value("BURP_API_KEY")]
        format: "json"
        interval: root.settings.interval
        active: root.visible
        timeout: 15000
    }

    Kit.Pill {
        theme: root.theme
    }

    Row {
        id: row

        height: parent.height
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.settings.icon
            color: root.settings.iconColor
            font.family: root.settings.iconFont.family
            font.pixelSize: 14
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            textFormat: Text.PlainText
            color: root.settings.textColor
            font: root.settings.font
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.showAlternate = !root.showAlternate
    }

    ToolTip {
        visible: hover.hovered
        text: `Status: ${root.status.status ?? ""}\nActivity: ${root.status.activity ?? ""}\nDetail: ${root.status.detail ?? ""}`
    }

    HoverHandler {
        id: hover
    }
}
