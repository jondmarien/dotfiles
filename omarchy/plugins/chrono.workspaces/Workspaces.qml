import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  // Every monitor has workspaces 1-10 of its own, which Hyprland numbers in a
  // block of ten per monitor: 1-10, 11-20, and so on (see
  // default/hypr/monitor-workspaces.lua). Each bar shows its own monitor's block,
  // numbered 1-10, and the one that monitor shows, whichever monitor has focus.
  readonly property int slots: 10

  readonly property var monitor: {
    var window = root.QsWindow.window
    var screen = window ? window.screen : null
    return screen ? Hyprland.monitorFor(screen) : Hyprland.focusedMonitor
  }
  readonly property string monitorName: root.monitor ? root.monitor.name : ""

  // Connector -> block, from the file Hyprland keeps them in.
  property var blocks: ({})

  function readBlocks(text) {
    var next = {}
    var lines = String(text || "").split("\n")
    for (var i = 0; i < lines.length; i++) {
      var fields = lines[i].split("\t")
      if (fields.length >= 3 && fields[1] !== "") next[fields[1]] = parseInt(fields[0], 10)
    }
    root.blocks = next
  }

  FileView {
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/omarchy/monitors/workspaces"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.readBlocks(text())
    onLoadFailed: root.readBlocks("")
  }

  function blockOf(id) {
    return Math.floor((id - 1) / root.slots)
  }

  function slotOf(id) {
    return (id - 1) % root.slots + 1
  }

  function activeWorkspaceId() {
    return root.monitor && root.monitor.activeWorkspace ? root.monitor.activeWorkspace.id : -1
  }

  // Until Hyprland has written the file, the workspace a monitor shows is in
  // its own block.
  readonly property int block: {
    var block = root.blocks[root.monitorName]
    if (block !== undefined) return block
    var active = root.activeWorkspaceId()
    return active > 0 ? root.blockOf(active) : 0
  }

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }

    return null
  }

  // The first five of the monitor's own, and any of the rest that exist. After
  // them come workspaces that are only visiting: those of a monitor that is
  // unplugged, which had no room to join this one's.
  function workspaceIds() {
    var base = root.block * root.slots
    var ids = [base + 1, base + 2, base + 3, base + 4, base + 5]
    var guests = []
    var values = Hyprland.workspaces.values

    for (var i = 0; i < values.length; i++) {
      var id = values[i].id
      if (id <= 0) continue
      if (root.blockOf(id) === root.block) {
        if (ids.indexOf(id) === -1) ids.push(id)
      } else if (values[i].monitor && values[i].monitor.name === root.monitorName) {
        guests.push(id)
      }
    }

    ids.sort(function(left, right) { return left - right })
    guests.sort(function(left, right) { return left - right })
    return ids.concat(guests)
  }

  function dispatch(expression) {
    Hyprland.dispatch(expression)
  }

  function focusWorkspace(id) {
    if (root.blockOf(id) === root.block) {
      root.dispatch("o.workspaces.focus(" + root.slotOf(id) + ", \"" + root.monitorName + "\")")
    } else {
      root.dispatch("hl.dsp.focus({ workspace = \"" + id + "\" })")
    }
  }

  // A wheel notch moves one entry along the row, and a touchpad adds up its
  // smaller deltas until they make a notch's worth.
  property real wheelAccumulator: 0

  function scrollWorkspaces(delta) {
    var wheel = Util.wheelSteps(root.wheelAccumulator, delta)
    root.wheelAccumulator = wheel.remainder
    if (wheel.steps === 0) return

    // Holds at either end rather than wrapping, so a touchpad swipe that runs
    // long stops on the last workspace.
    var ids = root.workspaceIds()
    var index = ids.indexOf(root.activeWorkspaceId())
    if (index === -1) return
    var target = ids[Util.clamp(index - wheel.steps, 0, ids.length - 1)]
    if (target !== ids[index]) root.focusWorkspace(target)
  }

  // The workspace each monitor shows carries its layout: a square tiles, a
  // circle scrolls, and a triangle floats. Clicking it cycles to the next one,
  // as Super + L does.
  property string activeMode: "dwindle"
  property bool modeStale: false

  function modeGlyph(mode) {
    if (mode === "scrolling") return "󰝥"
    if (mode === "floating") return "󰔶"
    return "󱓻"
  }

  // A layout only changes through the layout commands, which ask for a refresh,
  // or a config reload, so each workspace's mode is read once and cached rather
  // than running the script on every workspace switch.
  property var modeCache: ({})
  property int modeGeneration: 0
  property int modeProcWorkspace: -1
  property int modeProcGeneration: 0

  function showActiveMode() {
    var mode = root.modeCache[root.activeWorkspaceId()]
    if (mode !== undefined) root.activeMode = mode
    else readMode()
  }

  function readMode() {
    if (modeProc.running) {
      root.modeStale = true
      return
    }
    var id = root.activeWorkspaceId()
    if (id === -1) return
    root.modeProcWorkspace = id
    root.modeProcGeneration = root.modeGeneration
    modeProc.command = ["omarchy-hyprland-workspace-layout-current", String(id)]
    modeProc.running = true
  }

  function refresh() {
    root.modeCache = ({})
    root.modeGeneration++
    readMode()
  }

  // The layout commands act on the focused workspace, so a click on another
  // monitor's bar focuses that monitor first.
  function cycleLayout() {
    if (!root.bar) return
    var command = "omarchy-hyprland-workspace-layout-toggle"
    if (root.monitor && !root.monitor.focused) {
      command = "hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ monitor = \"" + root.monitorName + "\" })") + " >/dev/null && " + command
    }
    root.bar.run(command)
  }

  Component.onCompleted: refresh()
  onMonitorChanged: root.showActiveMode()

  Connections {
    target: root.monitor
    function onActiveWorkspaceChanged() { root.showActiveMode() }
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      var name = event ? String(event.name) : ""
      if (name === "configreloaded") root.refresh()
      // Quickshell credits every workspace switch to the focused monitor, as
      // the event doesn't say which one switched, and misses the workspace a
      // monitor falls back to when its own is moved away. Moving workspaces
      // between monitors switches the others, so ask Hyprland for the truth.
      // A workspace that changes number is only learned by asking too. Every
      // bar shares what Hyprland answers, so one asks after a plain switch.
      var switched = name === "workspacev2" && root.monitor !== null && root.monitor.focused
      if (switched || name === "moveworkspacev2" || name === "changeworkspaceid") {
        Hyprland.refreshMonitors()
        Hyprland.refreshWorkspaces()
      }
    }
  }

  Process {
    id: modeProc
    stdout: StdioCollector {
      onStreamFinished: {
        var mode = text.trim()
        // A read that started before a refresh may predate the change.
        if (!mode || root.modeProcGeneration !== root.modeGeneration) return
        root.modeCache[root.modeProcWorkspace] = mode
        if (root.modeProcWorkspace === root.activeWorkspaceId()) root.activeMode = mode
      }
    }
    onExited: {
      if (!root.modeStale) return
      root.modeStale = false
      // Deferred: the process still reports running while it signals exit.
      Qt.callLater(root.showActiveMode)
    }
  }

  // Super + L and the default layout change the mode without a focus change,
  // so they ask every bar to read it again.
  ShellIpc {
    target: "omarchy.workspaces"

    function refresh(): void { root.broadcast("refresh") }
  }

  // ── darknet look ─────────────────────────────────────────────────────────
  // Hex labels (0x1..0xA), a glowing indicator that slides to the shown
  // workspace as a solid block. Logic above is upstream.

  readonly property color fg: root.bar ? root.bar.barForeground : Commons.Color.foreground
  readonly property color accent: Commons.Color.accent
  readonly property bool motion: Style.duration(100) > 0
  readonly property var ids: root.workspaceIds()
  readonly property int shownIndex: root.ids.indexOf(root.activeWorkspaceId())
  readonly property real cellW: root.vertical ? root.barSize : Style.space(36)
  readonly property real cellH: root.vertical ? Style.space(22) : root.barSize
  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(3)

  function hexLabel(slot) { return "0x" + slot.toString(16).toUpperCase() }

  // style "hex" (default): every workspace, sliding active block.
  // style "word": only the shown workspace, spelled out, sliding in from
  // the direction you moved (zephyr-style minimal).
  readonly property string style: String(setting("style", "hex"))
  readonly property bool wordMode: root.style === "word"
  readonly property var words: ["ZERO", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE", "TEN"]
  readonly property int shownSlot: root.activeWorkspaceId() > 0 ? root.slotOf(root.activeWorkspaceId()) : 0
  property int lastSlot: 0
  property int slideDir: 1

  onShownSlotChanged: {
    root.slideDir = root.shownSlot >= root.lastSlot ? 1 : -1
    root.lastSlot = root.shownSlot
    if (root.wordMode && root.motion) wordIn.restart()
  }

  implicitWidth: root.wordMode ? wordBox.implicitWidth : grid.implicitWidth + trailingGap
  implicitHeight: root.wordMode ? wordBox.implicitHeight : grid.implicitHeight

  Item {
    id: wordBox
    visible: root.wordMode
    clip: true
    implicitWidth: root.vertical ? root.barSize : wordText.implicitWidth + Style.space(16)
    implicitHeight: root.vertical ? wordText.implicitHeight + Style.space(12) : root.barSize
    Behavior on implicitWidth {
      enabled: root.motion
      NumberAnimation { duration: Style.duration(220); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
    }

    property real offset: 0
    readonly property bool tooltipHovered: wordHover.containsMouse
    Text {
      id: wordText
      textFormat: Text.PlainText
      anchors.centerIn: parent
      anchors.horizontalCenterOffset: root.vertical ? 0 : wordBox.offset
      anchors.verticalCenterOffset: root.vertical ? wordBox.offset : 0
      text: root.vertical
        ? root.hexLabel(root.shownSlot)
        : (root.words[root.shownSlot] || String(root.shownSlot))
      color: root.accent
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: root.vertical ? Style.font.caption : Style.font.body + 2
      font.bold: true
      font.letterSpacing: root.vertical ? 0 : 3
      layer.enabled: true
      layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: root.accent
        shadowBlur: 0.5
        shadowOpacity: 0.6
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
      }
    }

    ParallelAnimation {
      id: wordIn
      NumberAnimation { target: wordBox; property: "offset"; from: 14 * root.slideDir; to: 0; duration: Style.duration(220); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
      NumberAnimation { target: wordText; property: "opacity"; from: 0; to: 1; duration: Style.duration(180); easing.type: Easing.OutCubic }
    }

    MouseArea {
      id: wordHover
      anchors.fill: parent
      onWheel: function(wheel) { root.scrollWorkspaces(wheel.angleDelta.y) }
      onEntered: if (root.bar) root.bar.showTooltip(wordBox, "workspace " + root.shownSlot + " · " + root.activeMode + " · scroll to switch")
      onExited: if (root.bar) root.bar.hideTooltip(wordBox)
      hoverEnabled: true
    }
  }

  // Sliding active block (solid accent, like a terminal selection), drawn
  // behind the labels.
  Item {
    id: indicator
    // Cells are uniform, so position by index; itemAt() isn't reactive.
    visible: root.shownIndex >= 0 && !root.wordMode
    x: root.vertical ? 0 : Math.max(0, root.shownIndex) * root.cellW
    y: root.vertical ? Math.max(0, root.shownIndex) * root.cellH : 0
    width: root.cellW
    height: root.cellH
    Behavior on x { enabled: root.motion; NumberAnimation { duration: Style.duration(220); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut } }
    Behavior on y { enabled: root.motion; NumberAnimation { duration: Style.duration(220); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut } }

    Rectangle {
      anchors.fill: parent
      anchors.topMargin: root.vertical ? 2 : 5
      anchors.bottomMargin: root.vertical ? 2 : 5
      anchors.leftMargin: root.vertical ? 4 : 2
      anchors.rightMargin: root.vertical ? 4 : 2
      radius: 2
      color: root.accent
      layer.enabled: true
      layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: root.accent
        shadowBlur: 0.6
        shadowOpacity: 0.7
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
      }
    }
  }

  Grid {
    id: grid
    visible: !root.wordMode
    anchors.left: parent.left
    anchors.top: parent.top
    columns: root.vertical ? 1 : Math.max(1, root.ids.length)

    Repeater {
      id: cells
      model: root.ids

      Item {
        id: cell
        required property int modelData
        required property int index

        readonly property var workspace: root.workspaceById(modelData)
        readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0
        readonly property bool shown: index === root.shownIndex
        readonly property int slot: root.slotOf(modelData)
        readonly property bool guest: root.blockOf(modelData) !== root.block

        width: root.cellW
        height: root.cellH
        readonly property bool tooltipHovered: cellHover.containsMouse

        Text {
          id: label
          anchors.centerIn: parent
          textFormat: Text.PlainText
          text: cell.guest ? String(cell.modelData) : root.hexLabel(cell.slot)
          color: cell.shown ? Commons.Color.background : root.fg
          opacity: cell.shown ? 1 : (cell.occupied ? 0.9 : 0.35)
          Behavior on color { enabled: root.motion; ColorAnimation { duration: Style.duration(160); easing.type: Easing.OutCubic } }
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: root.vertical ? Style.font.caption : Style.font.bodySmall
          font.bold: cell.shown
          Behavior on opacity { enabled: root.motion; NumberAnimation { duration: Style.duration(160); easing.type: Easing.OutCubic } }
        }

        MouseArea {
          id: cellHover
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: {
            if (cell.shown) root.cycleLayout()
            else root.focusWorkspace(cell.modelData)
          }
          onWheel: function(wheel) { root.scrollWorkspaces(wheel.angleDelta.y) }
          onEntered: if (root.bar) root.bar.showTooltip(cell, (cell.shown ? "workspace " + cell.slot + " · " + root.activeMode + " · click: cycle layout" : "workspace " + cell.slot))
          onExited: if (root.bar) root.bar.hideTooltip(cell)
        }
      }
    }
  }
}
