pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Yasb
import Yasb.Bar
import Yasb.Themes

// GlazeWM workspaces, from YASB's GlazewmWorkspaces, in two looks picked by the theme:
// - chrono: V2's .ws-btn buttons (styles.css): name, app icons on the shown workspace, a tinted fill when shown.
// - darknet: Omarchy's chrono.workspaces: 0x1, 0x2... cells, with a glowing accent block that slides to the
//   shown workspace.
// A widget of its own, not a copy of YASB's, so a YASB update never swaps it back to the stock look.
Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        property string serverUri: "ws://localhost:6123"
        property bool monitorExclusive: true
        property string offlineLabel: "GlazeWM Offline"
        property bool enableScrollSwitching: true
        property bool reverseScrollDirection: false
        // chrono: app icons on the shown and focused workspace, 14 px, at most 4, one per app
        property bool iconsPopulated: false
        property bool iconsActive: true
        property int iconSize: 14
        property int maxIcons: 4
        property bool hideDuplicates: true
        property color textColor: theme.colors.text
        property color populatedColor: theme.variant === "darknet" ? theme.colors.text : "#89dceb"
        property color emptyColor: theme.variant === "darknet" ? theme.colors.text : theme.colors.textTertiary
        property color shownColor: theme.colors.selected
        property color hoverColor: theme.colors.hover
        property color accentColor: theme.colors.accent
        property font font
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }

    readonly property bool darknet: theme.variant === "darknet"
    readonly property var workspaces: workspaceList.workspaces ?? []
    readonly property int shownIndex: {
        const focused = workspaces.findIndex(workspace => workspace.focused)
        return focused >= 0 ? focused : workspaces.findIndex(workspace => workspace.displayed)
    }
    // The shown workspace's cell, for chrono's sliding fill
    property Item shownCell: null
    // darknet cells are all one width, so the block can slide by index
    readonly property real cellWidth: hexMetrics.advanceWidth("0xA") + 14

    implicitWidth: workspaceList.connected ? buttons.implicitWidth : offline.implicitWidth
    implicitHeight: workspaceList.connected ? buttons.implicitHeight : offline.implicitHeight

    function hex(workspace: var): string {
        const number = Number(workspace.name)
        return Number.isInteger(number) ? "0x" + number.toString(16).toUpperCase() : (workspace.displayName || workspace.name)
    }

    GlazewmWorkspaceList {
        id: workspaceList

        serverUri: root.settings.serverUri
        screenName: root.bar.screenName
        monitorExclusive: root.settings.monitorExclusive
        appIcons: ({
            enabledPopulated: !root.darknet && root.settings.iconsPopulated,
            enabledActive: !root.darknet && root.settings.iconsActive,
            maxIcons: root.settings.maxIcons,
            hideDuplicates: root.settings.hideDuplicates
        })
    }

    FontMetrics {
        id: hexMetrics
        font: root.settings.font
    }

    Label {
        id: offline

        anchors.verticalCenter: parent.verticalCenter
        visible: !workspaceList.connected
        text: root.settings.offlineLabel
        textFormat: Text.PlainText
        color: root.settings.textColor
        font: root.settings.font
    }

    // darknet's sliding block, behind the cells
    Rectangle {
        visible: root.darknet && workspaceList.connected && root.shownIndex >= 0
        x: Math.max(0, root.shownIndex) * root.cellWidth + 2
        anchors.verticalCenter: parent.verticalCenter
        width: root.cellWidth - 4
        height: Math.max(0, Math.min(root.bar.height - 10, 22))
        radius: 5
        color: root.settings.accentColor
        layer.enabled: visible
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: root.settings.accentColor
            shadowBlur: 0.6
            shadowOpacity: 0.7
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
        }

        Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    }

    // chrono's fill behind the shown workspace, sliding to it the same way. Its cells differ in width, so it follows
    // the cell that is shown, which sets itself as shownCell.
    Rectangle {
        readonly property Item target: root.shownCell

        visible: !root.darknet && workspaceList.connected && target !== null
        x: buttons.x + (target?.x ?? 0)
        y: buttons.y + (target?.y ?? 0)
        width: target?.width ?? 0
        height: target?.height ?? 0
        radius: 5
        color: root.settings.shownColor

        Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    }

    Row {
        id: buttons

        anchors.verticalCenter: parent.verticalCenter
        spacing: root.darknet ? 0 : 8                       // .ws-btn margin: 0 4px
        visible: workspaceList.connected

        Repeater {
            model: root.workspaces

            delegate: Item {
                id: cell

                required property var modelData
                required property int index
                readonly property bool shown: index === root.shownIndex
                readonly property bool populated: modelData.windowCount > 0

                width: root.darknet ? root.cellWidth : Math.max(26, content.implicitWidth + 16)
                height: Math.max(0, Math.min(root.bar.height - 10, 22))

                onShownChanged: if (shown) root.shownCell = cell
                Component.onCompleted: if (shown) root.shownCell = cell

                // chrono's fill under the pointer; the shown workspace's fill slides behind the cells
                Rectangle {
                    anchors.fill: parent
                    visible: !root.darknet && !cell.shown && mouse.containsMouse
                    radius: 5
                    color: root.settings.hoverColor
                }

                Row {
                    id: content

                    anchors.centerIn: parent
                    spacing: 4

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.darknet ? root.hex(cell.modelData) : (cell.modelData.displayName || cell.modelData.name)
                        textFormat: Text.PlainText
                        font: root.settings.font
                        color: root.darknet
                            ? (cell.shown ? root.theme.colors.background : root.settings.textColor)
                            : (cell.shown ? root.settings.textColor : mouse.containsMouse ? root.settings.populatedColor
                               : cell.populated ? root.settings.populatedColor : root.settings.emptyColor)
                        opacity: !root.darknet || cell.shown ? 1 : cell.populated ? 0.9 : 0.35

                        Behavior on color { ColorAnimation { duration: 160 } }
                    }

                    Repeater {
                        model: root.darknet ? [] : cell.modelData.icons

                        delegate: Image {
                            required property var modelData

                            anchors.verticalCenter: parent?.verticalCenter
                            width: root.settings.iconSize
                            height: width
                            sourceSize: Qt.size(width, height)
                            source: modelData.source
                        }
                    }
                }

                MouseArea {
                    id: mouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: workspaceList.activateWorkspace(cell.modelData.name)
                }
            }
        }
    }

    WheelHandler {
        enabled: root.settings.enableScrollSwitching && workspaceList.connected
        onWheel: event => {
            const delta = event.angleDelta.y || event.angleDelta.x
            if (delta !== 0) {
                workspaceList.switchWorkspace(root.settings.reverseScrollDirection ? -delta : delta)
                event.accepted = true
            }
        }
    }
}
