import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// `user@host:~$ <focused window>` — the title is typed out on every focus
// change, followed by a blinking block cursor. Vertical bars get `$_` only.
BarWidget {
  id: root
  moduleName: "darknet.prompt"
  readonly property bool tooltipHovered: hover.containsMouse

  readonly property var toplevel: ToplevelManager.activeToplevel
  readonly property string title: toplevel ? (toplevel.title || toplevel.appId || "") : ""
  readonly property int maxTitleWidth: Number(setting("maxWidth", 320))
  readonly property bool motion: Style.duration(100) > 0
  readonly property color fg: root.bar ? root.bar.barForeground : Commons.Color.foreground
  readonly property color accent: Commons.Color.accent
  readonly property string user: Quickshell.env("USER") || "root"
  property string host: "localhost"
  property string typed: ""
  property bool cursorOn: true

  FileView {
    path: "/etc/hostname"
    printErrors: false
    onLoaded: {
      var h = text().trim().split("\n")[0]
      if (h.length > 0 && h.length <= 64) root.host = h
    }
  }

  // Typewriter: ~14 ms per character, capped so long titles still land in
  // about a third of a second. Instant when animations are off.
  // Only a focus change types; a window renaming itself (terminals do this
  // constantly) updates in place.
  property int typeIndex: 0
  property int typeStep: 1
  property var typedFor: null
  onTitleChanged: {
    if (!root.motion || root.toplevel === root.typedFor) {
      typer.stop()
      root.typed = root.title
      return
    }
    root.typedFor = root.toplevel
    root.typeIndex = 0
    root.typeStep = Math.max(1, Math.ceil(root.title.length / 24))
    root.typed = ""
    typer.restart()
  }
  Component.onCompleted: { root.typedFor = root.toplevel; root.typed = root.title }

  Timer {
    id: typer
    interval: 14
    repeat: true
    onTriggered: {
      root.typeIndex = Math.min(root.title.length, root.typeIndex + root.typeStep)
      root.typed = root.title.slice(0, root.typeIndex)
      if (root.typeIndex >= root.title.length) stop()
    }
  }

  Timer {
    interval: 530
    repeat: true
    running: root.motion && root.visible
    onTriggered: root.cursorOn = !root.cursorOn
    onRunningChanged: if (!running) root.cursorOn = true
  }

  readonly property real pad: Style.space(8)
  implicitWidth: root.vertical ? root.barSize : row.implicitWidth + pad * 2
  implicitHeight: root.vertical ? Style.space(24) : root.barSize

  Behavior on implicitWidth {
    enabled: root.motion
    NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic }
  }

  Row {
    id: row
    visible: !root.vertical
    anchors.verticalCenter: parent.verticalCenter
    x: root.pad
    spacing: 0

    Text {
      id: promptText
      textFormat: Text.PlainText
      text: root.user + "@" + root.host
      color: root.accent
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.bodySmall
      font.bold: true
    }
    Text {
      textFormat: Text.PlainText
      text: ":~$ "
      color: root.fg
      opacity: 0.6
      font: promptText.font
    }
    Text {
      textFormat: Text.PlainText
      text: root.typed
      width: Math.min(implicitWidth, root.maxTitleWidth)
      elide: Text.ElideRight
      color: root.fg
      font.family: promptText.font.family
      font.pixelSize: promptText.font.pixelSize
    }
    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.round(promptText.font.pixelSize * 0.55)
      height: Math.round(promptText.font.pixelSize * 1.05)
      color: root.accent
      opacity: root.cursorOn ? 0.9 : 0
    }
  }

  Text {
    visible: root.vertical
    anchors.centerIn: parent
    textFormat: Text.PlainText
    text: root.cursorOn ? "$_" : "$ "
    color: root.accent
    font.family: root.bar ? root.bar.fontFamily : Style.font.family
    font.pixelSize: Style.font.bodySmall
    font.bold: true
  }

  MouseArea {
    id: hover
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor
    onClicked: function(mouse) {
      if (!root.toplevel) return
      if (mouse.button === Qt.MiddleButton) root.toplevel.close()
      else root.toplevel.activate()
    }
    onEntered: if (root.bar && root.title) root.bar.showTooltip(root, root.title)
    onExited: if (root.bar) root.bar.hideTooltip(root)
  }
}
