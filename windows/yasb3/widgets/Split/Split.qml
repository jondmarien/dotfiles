import QtQuick
import Yasb.Bar

// Ends one island and starts the next. YASB 3 has no Grouper: V2's wm_controls and hardware_widget boxed their
// widgets, so here each group gets an island of its own. It sits on the rail, outside any island, and shows nothing.
Item {
    required property BarBase bar
    property bool island: false

    implicitWidth: 2
    implicitHeight: 1
}
