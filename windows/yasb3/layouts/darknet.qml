import QtQuick
import Yasb.Bar

// darknet: Omarchy's darknet bar (omarchy/darknet-bar, shell.bar.toml) — one flat bar across the screen, no islands,
// a hairline of the accent under it, the groups split by the Split widget's short accent ticks.
// Use it with theme: darknet.
Bar {
    id: bar

    color: theme.bar.background
    radius: 0
    padding: 12
    spacing: 14

    Rectangle {
        parent: bar.background
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: bar.edge === "bottom" ? parent.top : undefined
        anchors.bottom: bar.edge === "bottom" ? undefined : parent.bottom
        height: 1
        color: bar.theme.bar.border
    }
}
