import QtQuick

// The small bordered pill chrono's V2 CSS drew around single widgets (clock, volume, launchpad, github, updates,
// media). Put it inside a copy of a widget: it sits behind the widget and reaches `inset` past its sides, into the
// layout's spacing. Its colours come from the theme's pill values; a theme without them draws nothing.
Rectangle {
    required property var theme
    property real inset: 6

    z: -1
    anchors.centerIn: parent
    width: parent ? parent.width + inset * 2 : 0
    height: theme.pillHeight ?? 24
    radius: theme.pillRadius ?? 5
    color: theme.pill ?? "transparent"
    border.width: 1
    border.color: theme.pillBorder ?? "transparent"
}
