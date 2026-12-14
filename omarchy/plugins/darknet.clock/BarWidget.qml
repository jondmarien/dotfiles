import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Odometer clock: each digit rolls vertically inside a solid block, the
// digit drawn in the bar background colour so it reads as cut out. Hours,
// minutes and seconds blocks step down in brightness. 12-hour by default.
BarWidget {
  id: root
  moduleName: "darknet.clock"
  readonly property bool tooltipHovered: hover.containsMouse

  readonly property bool use24: setting("use24Hour", false) === true
  property bool showSeconds: setting("showSeconds", true) !== false
  readonly property bool motion: Style.duration(100) > 0
  readonly property color accent: Commons.Color.accent
  readonly property color ink: Commons.Color.background
  readonly property color fg: root.bar ? root.bar.barForeground : Commons.Color.foreground

  property int h1: 0; property int h2: 0
  property int m1: 0; property int m2: 0
  property int s1: 0; property int s2: 0
  property string meridiem: "AM"

  function tick() {
    var now = new Date()
    var h = now.getHours()
    root.meridiem = h < 12 ? "AM" : "PM"
    if (!root.use24) { h = h % 12; if (h === 0) h = 12 }
    root.h1 = Math.floor(h / 10); root.h2 = h % 10
    root.m1 = Math.floor(now.getMinutes() / 10); root.m2 = now.getMinutes() % 10
    root.s1 = Math.floor(now.getSeconds() / 10); root.s2 = now.getSeconds() % 10
  }

  Timer {
    interval: 1000; repeat: true; running: true; triggeredOnStart: true
    onTriggered: root.tick()
  }

  readonly property real digitH: root.vertical ? Style.space(16) : root.barSize - Style.space(12)
  readonly property real digitW: Math.round(digitH * 0.62)
  readonly property int fontPx: Math.round(digitH * 0.78)

  component Digit: Item {
    id: digit
    property int value: 0
    property color block: root.accent
    property bool blankZero: false
    // A blank leading zero (12-hour "6") takes no space at all.
    visible: !(digit.blankZero && digit.value === 0)
    width: root.digitW
    height: root.digitH
    clip: true

    Rectangle { anchors.fill: parent; color: digit.block }

    Column {
      id: strip
      y: -digit.value * root.digitH
      Behavior on y {
        enabled: root.motion
        NumberAnimation { duration: Style.duration(280); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
      }
      Repeater {
        model: 10
        Text {
          required property int index
          width: root.digitW
          height: root.digitH
          textFormat: Text.PlainText
          text: digit.blankZero && index === 0 ? "" : String(index)
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          color: root.ink
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: root.fontPx
          font.bold: true
        }
      }
    }
  }

  component Pair: Row {
    property int a: 0
    property int b: 0
    property color block: root.accent
    property bool blankLeadingZero: false
    spacing: 1
    Digit { value: parent.a; block: parent.block; blankZero: parent.blankLeadingZero }
    Digit { value: parent.b; block: parent.block }
  }

  readonly property color hBlock: root.accent
  readonly property color mBlock: Qt.darker(root.accent, 1.2)
  readonly property color sBlock: Qt.darker(root.accent, 1.45)

  Grid {
    id: body
    anchors.centerIn: parent
    columns: root.vertical ? 1 : 5
    rowSpacing: Style.space(3)
    columnSpacing: Style.space(3)
    verticalItemAlignment: Grid.AlignVCenter
    horizontalItemAlignment: Grid.AlignHCenter

    Pair { a: root.h1; b: root.h2; block: root.hBlock; blankLeadingZero: !root.use24 }
    Pair { a: root.m1; b: root.m2; block: root.mBlock }
    Pair { visible: root.showSeconds; a: root.s1; b: root.s2; block: root.sBlock }
    Text {
      visible: !root.use24
      textFormat: Text.PlainText
      text: root.meridiem
      color: root.fg
      opacity: 0.75
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
    }
  }

  implicitWidth: root.vertical ? root.barSize : body.implicitWidth + Style.space(12)
  implicitHeight: root.vertical ? body.implicitHeight + Style.space(10) : root.barSize

  MouseArea {
    id: hover
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.showSeconds = !root.showSeconds
    onEntered: if (root.bar) root.bar.showTooltip(root, Qt.formatDate(new Date(), "dddd d MMMM yyyy") + " · click: seconds")
    onExited: if (root.bar) root.bar.hideTooltip(root)
  }
}
