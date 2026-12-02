import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

// Draws a shaped plate behind the bar when the bar background is "none", so
// the bar can be something other than a flat strip. Shape comes from
// ~/.config/omarchy/darknet-bar/shape (one word), set by `darknet-bar shape`:
//
//   pill   floating rounded capsule, inset from the screen edges
//   cyber  full-width plate, angled bottom corners and an angled tab that
//          drops under the clock
//   tab    full-width plate, square corners, a tab under the clock
//   flat   no plate (use the stock opaque/glassy bar instead)
//
// Sits on the Bottom layer: above the wallpaper, below the bar's widgets.
// Click-through and reserves no space; anything that hangs below the bar
// stays inside the window gap. Static: no animation.
Item {
  id: root

  property var shell: null
  property var manifest: null

  // Third-party plugins get a scoped bar state (size, position) but not the
  // bar's background mode or widget geometry, so shell.json is read directly.
  readonly property var bar: root.shell ? root.shell.bar : null
  readonly property string position: root.bar ? String(root.bar.position || "top") : "top"
  readonly property bool horizontal: root.position === "top" || root.position === "bottom"
  readonly property int barSize: root.bar ? Number(root.bar.barSize || 0) : 0
  readonly property bool barHidden: root.bar ? root.bar.barHidden === true : false
  readonly property string home: Quickshell.env("HOME")
  property string shape: "cyber"
  property string background: "opaque"
  property string clockFormat: "dddd h:mm AP"
  property bool clockCentered: true
  property int centerIcons: 0          // icon widgets beside the clock in `center`

  FileView {
    path: root.home + "/.config/omarchy/darknet-bar/shape"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      var s = String(text() || "").trim()
      root.shape = /^(pill|cyber|tab|flat)$/.test(s) ? s : "cyber"
    }
    onLoadFailed: root.shape = "cyber"
  }

  FileView {
    path: root.home + "/.config/omarchy/shell.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        var cfg = JSON.parse(text() || "{}")
        var b = cfg && cfg.bar ? cfg.bar : {}
        root.background = String(b.background || (b.transparent === true ? "none" : "opaque"))
        var center = b.layout && Array.isArray(b.layout.center) ? b.layout.center : []
        var clock = center.length > 0 && center[0] && center[0].id === "omarchy.clock" ? center[0] : null
        root.clockCentered = clock !== null
        root.centerIcons = Math.max(0, center.length - 1)
        if (clock && typeof clock.format === "string" && clock.format.length < 80) root.clockFormat = clock.format
      } catch (e) {
        root.background = "opaque"
      }
    }
  }

  readonly property bool active: root.horizontal && !root.barHidden && root.background === "none"
    && root.barSize > 0 && root.shape !== "flat"

  // Width of the clock label as the bar renders it, for the tab.
  TextMetrics {
    id: clockText
    font.family: root.bar && root.bar.fontFamily ? root.bar.fontFamily : Style.font.family
    font.pixelSize: Style.font.body
    text: Qt.formatDateTime(new Date(), root.clockFormat)
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: win
      required property var modelData
      screen: modelData
      visible: root.active
      color: "transparent"

      WlrLayershell.namespace: "darknet-plate"
      WlrLayershell.layer: WlrLayer.Bottom
      exclusionMode: ExclusionMode.Ignore
      mask: Region {}

      readonly property bool top: root.position === "top"
      readonly property int drop: root.shape === "pill" ? 0 : 8      // tab depth below the bar
      readonly property int bs: root.barSize

      anchors { left: true; right: true; top: win.top; bottom: !win.top }
      implicitHeight: win.bs + win.drop + 2

      // Tab under the center group (clock + icons beside it); the center box
      // sits on the screen's middle. Without a centered clock it falls back to the middle 18%.
      readonly property real tabW: root.clockCentered
        ? Math.min(width * 0.5, clockText.advanceWidth + root.centerIcons * Style.bar.iconSlot + Style.space(30) * 2)
        : width * 0.18
      readonly property real tabX: (width - tabW) / 2

      readonly property color fill: Qt.rgba(Commons.Color.background.r, Commons.Color.background.g, Commons.Color.background.b, 0.72)
      readonly property color edge: Qt.rgba(Commons.Color.accent.r, Commons.Color.accent.g, Commons.Color.accent.b, 0.55)

      // Everything is drawn for a top bar and mirrored for a bottom one.
      Item {
        anchors.fill: parent
        transform: Scale { origin.y: win.height / 2; yScale: win.top ? 1 : -1 }

        // ── pill ──────────────────────────────────────────────────────────
        Rectangle {
          visible: root.shape === "pill"
          x: 6; y: 4
          width: win.width - 12
          height: win.bs - 6
          radius: height / 2
          color: win.fill
          border.width: 1
          border.color: win.edge
        }

        // ── cyber / tab ───────────────────────────────────────────────────
        Shape {
          id: plate
          visible: root.shape === "cyber" || root.shape === "tab"
          anchors.fill: parent
          preferredRendererType: Shape.CurveRenderer

          readonly property real h: win.bs                       // plate bottom
          readonly property real d: win.bs + win.drop            // tab bottom
          readonly property real c: root.shape === "cyber" ? 12 : 0   // corner cut
          readonly property real s: root.shape === "cyber" ? 10 : 8   // tab slope / radius
          readonly property real x0: win.tabX
          readonly property real x1: win.tabX + win.tabW

          ShapePath {
            fillColor: win.fill
            strokeColor: "transparent"
            startX: 0; startY: 0
            PathLine { x: win.width; y: 0 }
            PathLine { x: win.width; y: plate.h - plate.c }
            PathLine { x: win.width - plate.c; y: plate.h }
            PathLine { x: plate.x1 + plate.s; y: plate.h }
            PathLine { x: plate.x1; y: plate.d }
            PathLine { x: plate.x0; y: plate.d }
            PathLine { x: plate.x0 - plate.s; y: plate.h }
            PathLine { x: plate.c; y: plate.h }
            PathLine { x: 0; y: plate.h - plate.c }
            PathLine { x: 0; y: 0 }
          }

          // Edge line along the bottom outline only.
          ShapePath {
            fillColor: "transparent"
            strokeColor: win.edge
            strokeWidth: 1
            startX: 0; startY: plate.h - plate.c
            PathLine { x: plate.c; y: plate.h }
            PathLine { x: plate.x0 - plate.s; y: plate.h }
            PathLine { x: plate.x0; y: plate.d }
            PathLine { x: plate.x1; y: plate.d }
            PathLine { x: plate.x1 + plate.s; y: plate.h }
            PathLine { x: win.width - plate.c; y: plate.h }
            PathLine { x: win.width; y: plate.h - plate.c }
          }
        }
      }
    }
  }
}
