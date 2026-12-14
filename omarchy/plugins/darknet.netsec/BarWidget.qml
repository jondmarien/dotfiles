import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// SECURE when a VPN-style interface (tailscale, wireguard, tun, …) holds an
// IPv4 address, EXPOSED otherwise. Shows the primary LAN IP; left click
// masks it (handy when screen sharing). Reads `ip -4 -o addr` every 10 s.
BarWidget {
  id: root
  moduleName: "darknet.netsec"
  readonly property bool tooltipHovered: hover.containsMouse

  readonly property color fg: root.bar ? root.bar.barForeground : Commons.Color.foreground
  readonly property color hot: Commons.Color.urgent
  readonly property color accent: Commons.Color.accent
  readonly property bool motion: Style.duration(100) > 0
  readonly property var vpnPattern: /^(tailscale|wg|tun|tap|proton|nordlynx|mullvad|ppp)/
  readonly property var skipPattern: /^(lo|docker|veth|br-|virbr)/

  property string lanIp: ""
  property string lanIf: ""
  property var vpns: []
  // IP hidden by default (laptop width); click reveals it.
  property bool masked: root.setting("showIp", false) !== true
  readonly property bool secure: root.vpns.length > 0

  Process {
    id: proc
    command: ["ip", "-4", "-o", "addr", "show"]
    stdout: StdioCollector {
      onStreamFinished: {
        var lines = String(text || "").split("\n")
        var ip = "", iface = "", vpns = []
        for (var i = 0; i < lines.length && i < 64; i++) {
          var m = /^\d+:\s+(\S+)\s+inet\s+(\d{1,3}(?:\.\d{1,3}){3})\//.exec(lines[i])
          if (!m) continue
          if (root.vpnPattern.test(m[1])) { if (vpns.indexOf(m[1]) < 0) vpns.push(m[1]); continue }
          if (root.skipPattern.test(m[1])) continue
          if (!ip) { ip = m[2]; iface = m[1] }
        }
        root.lanIp = ip; root.lanIf = iface; root.vpns = vpns
      }
    }
  }

  Timer {
    interval: 10000; repeat: true; running: root.visible; triggeredOnStart: true
    onTriggered: if (!proc.running) proc.running = true
  }

  // Slow breathing on the status diamond: alive, not distracting.
  property real pulse: 1
  SequentialAnimation on pulse {
    running: root.motion && root.visible
    loops: Animation.Infinite
    NumberAnimation { from: 1; to: 0.45; duration: 1400; easing.type: Easing.InOutSine }
    NumberAnimation { from: 0.45; to: 1; duration: 1400; easing.type: Easing.InOutSine }
  }

  readonly property string ipText: !root.lanIp ? "offline" : (root.masked ? "•••.•••.•••.•••" : root.lanIp)

  implicitWidth: root.vertical ? root.barSize : row.implicitWidth + Style.space(12)
  implicitHeight: root.vertical ? Style.space(22) : root.barSize

  Row {
    id: row
    visible: !root.vertical
    anchors.centerIn: parent
    spacing: Style.space(5)

    Text {
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: root.secure ? "◆" : "◇"
      color: root.secure ? root.fg : root.hot
      opacity: root.pulse
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.bodySmall
    }
    Text {
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: root.secure ? "SECURE" : "EXPOSED"
      color: root.secure ? root.fg : root.hot
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
    }
    Text {
      visible: !root.masked || !root.lanIp
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: root.ipText
      color: root.accent
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.caption
    }
  }

  Text {
    visible: root.vertical
    anchors.centerIn: parent
    textFormat: Text.PlainText
    text: root.secure ? "◆" : "◇"
    color: root.secure ? root.fg : root.hot
    opacity: root.pulse
    font.family: root.bar ? root.bar.fontFamily : Style.font.family
    font.pixelSize: Style.font.body
  }

  function showTip() {
    if (root.bar) root.bar.showTooltip(root,
      (root.secure ? "VPN up: " + root.vpns.join(", ") : "No VPN interface up")
      + (root.lanIp ? " · " + root.lanIf + " " + (root.masked ? "(hidden)" : root.lanIp) : "")
      + " · click: " + (root.masked ? "show" : "hide") + " IP")
  }

  MouseArea {
    id: hover
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      root.masked = !root.masked
      root.showTip()
    }
    onEntered: root.showTip()
    onExited: if (root.bar) root.bar.hideTooltip(root)
  }
}
