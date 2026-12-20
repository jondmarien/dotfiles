import QtQuick

// Omarchy's darknet.sparks part (omarchy/plugins/darknet.sparks): a bold accent name, then a sparkline of the last
// values, filled under the line, with a dot at its head. The widget's own label after it is the readout.
Row {
    id: spark

    property string label
    property color labelColor
    property font font
    property var values: []
    property real maximum: 100          // values are drawn against this
    property int samples: 24
    property color color
    property real graphWidth: 48
    property real graphHeight: 16

    spacing: 5

    Text {
        anchors.verticalCenter: parent.verticalCenter
        visible: spark.label !== ""
        text: spark.label
        textFormat: Text.PlainText
        color: spark.labelColor
        font.family: spark.font.family
        font.pixelSize: Math.max(9, spark.font.pixelSize - 1)
        font.bold: true
    }

    Canvas {
        id: canvas

        anchors.verticalCenter: parent.verticalCenter
        width: spark.graphWidth
        height: spark.graphHeight

        Connections {
            target: spark
            function onValuesChanged() { canvas.requestPaint() }
            function onColorChanged() { canvas.requestPaint() }
            function onMaximumChanged() { canvas.requestPaint() }
        }

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            const vals = spark.values.slice(-spark.samples)
            if (vals.length < 2 || spark.maximum <= 0)
                return
            const w = width, h = height, n = spark.samples - 1
            const pts = vals.map((v, i) => [w - (vals.length - 1 - i) * (w / n),
                                            h - 1 - Math.max(0, Math.min(1, v / spark.maximum)) * (h - 2)])
            const c = spark.color
            const fill = ctx.createLinearGradient(0, 0, 0, h)
            fill.addColorStop(0, Qt.rgba(c.r, c.g, c.b, 0.35))
            fill.addColorStop(1, Qt.rgba(c.r, c.g, c.b, 0))
            ctx.beginPath()
            ctx.moveTo(pts[0][0], h)
            pts.forEach(p => ctx.lineTo(p[0], p[1]))
            ctx.lineTo(pts[pts.length - 1][0], h)
            ctx.closePath()
            ctx.fillStyle = fill
            ctx.fill()
            ctx.beginPath()
            ctx.moveTo(pts[0][0], pts[0][1])
            pts.slice(1).forEach(p => ctx.lineTo(p[0], p[1]))
            ctx.strokeStyle = Qt.rgba(c.r, c.g, c.b, 0.95)
            ctx.lineWidth = 1.25
            ctx.stroke()
            const head = pts[pts.length - 1]
            ctx.fillStyle = c
            ctx.beginPath()
            ctx.arc(head[0] - 1, head[1], 1.6, 0, Math.PI * 2)
            ctx.fill()
        }
    }
}
