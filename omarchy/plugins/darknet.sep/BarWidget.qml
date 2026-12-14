import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// A short accent tick that splits the bar into groups. Vertical on a
// horizontal bar and horizontal on a vertical one.
BarWidget {
  id: root
  moduleName: "darknet.sep"

  readonly property real gap: Style.space(Number(setting("gap", 10)))

  implicitWidth: root.vertical ? root.barSize : gap * 2 + 1
  implicitHeight: root.vertical ? gap * 2 + 1 : root.barSize

  Rectangle {
    anchors.centerIn: parent
    width: root.vertical ? root.barSize * 0.4 : 1
    height: root.vertical ? 1 : root.barSize * 0.4
    color: Commons.Color.accent
    opacity: 0.45
  }
}
