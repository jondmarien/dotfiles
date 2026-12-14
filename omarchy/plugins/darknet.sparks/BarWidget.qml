import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// CPU / MEM / NET sparklines read straight from /proc (no subprocesses).
// Lines are the bar text color and shift toward the alert color under load.
BarWidget {
  id: root
  moduleName: "darknet.sparks"
  readonly property bool tooltipHovered: hover.containsMouse

  readonly property int samples: 24
  readonly property int periodMs: 1500
  readonly property color fg: root.bar ? root.bar.barForeground : Commons.Color.foreground
  readonly property color hot: Commons.Color.urgent
  readonly property color accent: Commons.Color.accent

  property var cpu: []
  property var mem: []
  property var net: []          // bytes/s, total rx+tx
  property real netPeak: 1
  property real lastRx: -1
  property real lastTx: -1
  property real rxRate: 0
  property real txRate: 0
  property var lastCpu: null

  function push(list, value) {
    var next = list.slice(Math.max(0, list.length - root.samples + 1))
    next.push(value)
    return next
  }

  function human(bps) {
    if (bps >= 1048576) return (bps / 1048576).toFixed(1) + "M"
    if (bps >= 1024) return Math.round(bps / 1024) + "K"
    return Math.round(bps) + "B"
  }

  function last(list) { return list.length ? list[list.length - 1] : 0 }

  FileView { id: statFile; path: "/proc/stat"; printErrors: false }
  FileView { id: memFile; path: "/proc/meminfo"; printErrors: false }
  FileView { id: netFile; path: "/proc/net/dev"; printErrors: false }

  function sample() {
    statFile.reload(); memFile.reload(); netFile.reload()

    // CPU: aggregate line, busy = total - idle - iowait.
    var line = String(statFile.text() || "").split("\n")[0].trim().split(/\s+/)
    if (line[0] === "cpu") {
      var v = line.slice(1).map(Number)
      var idle = v[3] + (v[4] || 0)
      var total = v.reduce(function(a, b) { return a + b }, 0)
      if (root.lastCpu) {
        var dt = total - root.lastCpu.total
        var di = idle - root.lastCpu.idle
        if (dt > 0) root.cpu = root.push(root.cpu, Math.max(0, Math.min(1, 1 - di / dt)))
      }
      root.lastCpu = { total: total, idle: idle }
    }

    // MEM: 1 - available/total.
    var m = String(memFile.text() || "")
    var mt = /MemTotal:\s+(\d+)/.exec(m), ma = /MemAvailable:\s+(\d+)/.exec(m)
    if (mt && ma) root.mem = root.push(root.mem, 1 - Number(ma[1]) / Number(mt[1]))

    // NET: sum of non-loopback, non-virtual interfaces.
    var rx = 0, tx = 0
    var rows = String(netFile.text() || "").split("\n").slice(2)
    for (var i = 0; i < rows.length; i++) {
      var parts = rows[i].trim().split(/[:\s]+/)
      if (parts.length < 10) continue
      var name = parts[0]
      if (name === "lo" || /^(docker|veth|br-|virbr)/.test(name)) continue
      rx += Number(parts[1]); tx += Number(parts[9])
    }
    if (root.lastRx >= 0) {
      var secs = root.periodMs / 1000
      root.rxRate = Math.max(0, (rx - root.lastRx) / secs)
      root.txRate = Math.max(0, (tx - root.lastTx) / secs)
      root.net = root.push(root.net, root.rxRate + root.txRate)
      root.netPeak = Math.max(64 * 1024, Math.max.apply(null, root.net))
    }
    root.lastRx = rx; root.lastTx = tx
  }

  Timer {
    interval: root.periodMs
    repeat: true
    running: root.visible
    triggeredOnStart: true
    onTriggered: root.sample()
  }

  readonly property real graphW: root.vertical ? root.barSize - 10 : Style.space(24)
  readonly property real graphH: root.vertical ? Style.space(12) : root.barSize - 14

  implicitWidth: root.vertical ? root.barSize : layout.implicitWidth + Style.space(12)
  implicitHeight: root.vertical ? layout.implicitHeight + Style.space(8) : root.barSize

  component Spark: Item {
    id: spark
    property string label
    property var values: []
    property real scale: 1           // values are divided by this
    property string readout: ""
    property bool alert: false

    readonly property color lineColor: spark.alert ? root.hot : root.fg
    onValuesChanged: canvas.requestPaint()
    onLineColorChanged: canvas.requestPaint()

    implicitWidth: root.vertical ? root.barSize : row.implicitWidth
    implicitHeight: root.vertical ? col.implicitHeight : root.barSize

    Row {
      id: row
      visible: !root.vertical
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(5)
      Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: spark.label
        color: root.accent
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.caption
        font.bold: true
      }
      Item { id: hSlot; width: root.graphW; height: root.graphH; anchors.verticalCenter: parent.verticalCenter }
      Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: spark.readout
        color: spark.lineColor
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.caption
        width: Math.max(implicitWidth, Style.space(22))
      }
    }

    Column {
      id: col
      visible: root.vertical
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: 1
      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        textFormat: Text.PlainText
        text: spark.label
        color: root.accent
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.caption - 1
        font.bold: true
      }
      Item { id: vSlot; width: root.graphW; height: root.graphH; anchors.horizontalCenter: parent.horizontalCenter }
    }

    Canvas {
      id: canvas
      parent: root.vertical ? vSlot : hSlot
      anchors.fill: parent
      onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        var vals = spark.values
        if (vals.length < 2) return
        var w = width, h = height, n = root.samples - 1
        var pts = []
        for (var i = 0; i < vals.length; i++) {
          var x = w - (vals.length - 1 - i) * (w / n)
          var y = h - 1 - Math.max(0, Math.min(1, vals[i] / spark.scale)) * (h - 2)
          pts.push([x, y])
        }
        var c = spark.lineColor
        // fill
        var grad = ctx.createLinearGradient(0, 0, 0, h)
        grad.addColorStop(0, Qt.rgba(c.r, c.g, c.b, 0.35))
        grad.addColorStop(1, Qt.rgba(c.r, c.g, c.b, 0.0))
        ctx.beginPath()
        ctx.moveTo(pts[0][0], h)
        for (var j = 0; j < pts.length; j++) ctx.lineTo(pts[j][0], pts[j][1])
        ctx.lineTo(pts[pts.length - 1][0], h)
        ctx.closePath()
        ctx.fillStyle = grad
        ctx.fill()
        // line
        ctx.beginPath()
        ctx.moveTo(pts[0][0], pts[0][1])
        for (var k = 1; k < pts.length; k++) ctx.lineTo(pts[k][0], pts[k][1])
        ctx.strokeStyle = Qt.rgba(c.r, c.g, c.b, 0.95)
        ctx.lineWidth = 1.25
        ctx.stroke()
        // head dot
        var hp = pts[pts.length - 1]
        ctx.fillStyle = c
        ctx.beginPath(); ctx.arc(hp[0] - 1, hp[1], 1.6, 0, Math.PI * 2); ctx.fill()
      }
    }
  }

  Grid {
    id: layout
    anchors.centerIn: parent
    columns: root.vertical ? 1 : 3
    columnSpacing: Style.space(8)
    rowSpacing: Style.space(6)

    Spark {
      label: "CPU"
      values: root.cpu
      readout: Math.round(root.last(root.cpu) * 100) + "%"
      alert: root.last(root.cpu) > 0.8
    }
    Spark {
      label: "MEM"
      values: root.mem
      readout: Math.round(root.last(root.mem) * 100) + "%"
      alert: root.last(root.mem) > 0.85
    }
    Spark {
      label: "NET"
      values: root.net
      scale: root.netPeak
      readout: "▼" + root.human(root.rxRate)
    }
  }

  MouseArea {
    id: hover
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: if (root.bar) root.bar.run("omarchy-launch-or-focus-tui btop")
    onEntered: if (root.bar) root.bar.showTooltip(root,
      "CPU " + Math.round(root.last(root.cpu) * 100) + "% · MEM " + Math.round(root.last(root.mem) * 100)
      + "% · ▼" + root.human(root.rxRate) + "/s ▲" + root.human(root.txRate) + "/s · click: btop")
    onExited: if (root.bar) root.bar.hideTooltip(root)
  }
}
