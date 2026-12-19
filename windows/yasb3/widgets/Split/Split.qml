import QtQuick
import Yasb.Bar

// Splits the bar into groups. YASB 3 has no Grouper: V2's wm_controls and hardware_widget boxed their widgets.
// - On an IslandBar (layouts\ilya.qml) it ends one island and starts the next, so each group gets an island.
// - With theme: darknet it draws Omarchy's darknet.sep, a short accent tick between groups.
Item {
    id: root

    required property BarBase bar
    property bool island: false
    readonly property bool darknet: bar.theme.variant === "darknet"

    implicitWidth: darknet ? 1 : 2
    implicitHeight: 1

    Rectangle {
        visible: root.darknet
        anchors.centerIn: parent
        width: 1
        height: Math.round(root.bar.height * 0.4)
        color: root.bar.theme.colors.accent
        opacity: 0.45
    }
}
