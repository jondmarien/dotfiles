import QtQuick
import Yasb.Bar

// Each widget on an island of its own, with nothing between them
BarBase {
    id: root

    property int islandPadding: 12
    property int islandGap: 8

    readonly property var islands: findIslands()
    readonly property real area: (vertical ? height : width) - 2 * padding
    readonly property real centerEnd: area - room(endSlot)
    readonly property real centerStart: Math.max(room(startSlot),
        Math.min(Math.round((area - centerSlot.contentLength) / 2), centerEnd - centerSlot.contentLength))
    readonly property real endStart: Math.max(area - endSlot.contentLength, centerStart + room(centerSlot))

    // A slot's widgets and the gap to the next slot
    function room(slot: WidgetSlot): real {
        return slot.contentLength > 0 ? slot.contentLength + spacing : 0
    }

    function findIslands(): var {
        const found = []
        for (const slot of slots) {
            for (const widget of slot.content.children) {
                const length = (vertical ? widget.height : widget.width) + 2 * islandPadding
                if (!widget.visible || length <= 2 * islandPadding)
                    continue
                if (vertical)
                    found.push({ x: 0, y: slot.y + widget.y, width: width, height: length,
                        radius: Math.min(width, length) / 2 })
                else
                    found.push({ x: slot.x + widget.x, y: 0, width: length, height: height,
                        radius: Math.min(height, length) / 2 })
            }
        }
        return found
    }

    color: "transparent"
    padding: islandPadding
    spacing: 2 * islandPadding + islandGap
    contentImplicitLength: Math.max(0, room(startSlot) + room(centerSlot) + room(endSlot) - spacing)
    backdropShapes: islands

    Repeater {
        parent: root.background
        model: root.islands.length

        Rectangle {
            required property int index
            readonly property var island: root.islands[index]

            x: island?.x ?? 0
            y: island?.y ?? 0
            width: island?.width ?? 0
            height: island?.height ?? 0
            radius: island?.radius ?? 0
            color: root.theme.bar.background
            border.width: 1
            border.color: root.theme.bar.border
        }
    }

    WidgetSlot {
        id: startSlot

        name: root.vertical ? "top" : "left"
        bar: root
    }

    WidgetSlot {
        id: centerSlot

        name: "center"
        bar: root
        x: root.vertical ? 0 : root.centerStart
        y: root.vertical ? root.centerStart : 0
    }

    WidgetSlot {
        id: endSlot

        name: root.vertical ? "bottom" : "right"
        bar: root
        x: root.vertical ? 0 : root.endStart
        y: root.vertical ? root.endStart : 0
    }
}
