import QtQuick
import Quickshell
import Quickshell.Hyprland

// The screensaver is a fullscreen terminal on a special workspace, and
// Hyprland draws top-layer surfaces (the bar) above special workspaces. So
// hide the bar while any screensaver window is open, and show it again when
// the last one closes — but only if this service was the one that hid it.
Item {
  id: root

  property var shell: null
  property var manifest: null

  readonly property string saverClass: "org.omarchy.screensaver"
  property var saverWindows: ({})      // address -> true
  property bool weHid: false

  function count() { return Object.keys(root.saverWindows).length }

  function barHidden() {
    return root.shell && root.shell.bar ? root.shell.bar.barHidden === true : false
  }

  function update() {
    if (root.count() > 0 && !root.weHid && !root.barHidden()) {
      root.weHid = true
      Quickshell.execDetached(["omarchy-toggle-bar", "on"])
    } else if (root.count() === 0 && root.weHid) {
      root.weHid = false
      Quickshell.execDetached(["omarchy-toggle-bar", "off"])
    }
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      var name = event ? String(event.name) : ""
      var data = event ? String(event.data || "") : ""
      if (name === "openwindow") {
        // address,workspace,class,title
        var parts = data.split(",")
        if (parts.length >= 3 && parts[2] === root.saverClass) {
          var next = Object.assign({}, root.saverWindows)
          next[parts[0]] = true
          root.saverWindows = next
          root.update()
        }
      } else if (name === "closewindow") {
        if (root.saverWindows[data]) {
          var rest = Object.assign({}, root.saverWindows)
          delete rest[data]
          root.saverWindows = rest
          root.update()
        }
      }
    }
  }
}
