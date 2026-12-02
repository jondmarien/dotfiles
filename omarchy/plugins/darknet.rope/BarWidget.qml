import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// A static line between two nodes that spans `fraction` of the screen. The bar has no
// fill-width slot, so length comes from the screen size instead.
BarWidget {
  id: root
  moduleName: "darknet.rope"

  readonly property real fraction: Number(setting("fraction", 0.42))
  readonly property real thickness: Number(setting("thickness", 2))
  readonly property color accent: Commons.Color.accent
  readonly property color fg: root.bar ? root.bar.barForeground : Commons.Color.foreground
  readonly property var screen: root.QsWindow.window ? root.QsWindow.window.screen : null
  readonly property real length: Math.round((root.vertical
    ? (root.screen ? root.screen.height : 1000)
    : (root.screen ? root.screen.width : 2000)) * root.fraction)
  readonly property real node: 7

  implicitWidth: root.vertical ? root.barSize : root.length
  implicitHeight: root.vertical ? root.length : root.barSize

  Item {
    id: track
    anchors.centerIn: parent
    width: root.vertical ? root.node : root.length
    height: root.vertical ? root.length : root.node

    Rectangle {
      id: line
      anchors.centerIn: parent
      width: root.vertical ? root.thickness : parent.width - root.node
      height: root.vertical ? parent.height - root.node : root.thickness
      gradient: Gradient {
        orientation: root.vertical ? Gradient.Vertical : Gradient.Horizontal
        GradientStop { position: 0.0; color: root.accent }
        GradientStop { position: 1.0; color: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.55) }
      }
      opacity: 0.8
    }

    // End nodes: accent at the start, text color at the end.
    Rectangle {
      width: root.node; height: root.node; radius: root.node / 2
      color: root.accent
      x: 0; y: 0
    }
    Rectangle {
      width: root.node; height: root.node; radius: root.node / 2
      color: root.fg
      x: root.vertical ? 0 : parent.width - root.node
      y: root.vertical ? parent.height - root.node : 0
    }
  }
}
