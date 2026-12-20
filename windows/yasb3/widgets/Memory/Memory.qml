import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's Memory with its settings; change any value here
// Port: chrono's memory: used/total, a ring, the label coloured by usage (thresholds 25/50/90)
Memory {
    id: root
    readonly property bool darknet: theme.variant === "darknet"
    // The newest reading; history is the widget's own list of the last 60
    readonly property real usage: history.length ? history[history.length - 1] : 0
    readonly property color usageColor: theme.usageColor ? theme.usageColor(usage) : theme.colors.text
    readonly property string sparkName: "MEM"
    // The readout in bold; set here, not in settings, so yasbc addons update keeps it
    settings.font.weight: Font.Bold

    settings {
        // Label placeholders: {virtual_mem_percent} and {swap_mem_percent} in %; sizes such as 8.0G: {virtual_mem_used}
        // {virtual_mem_free} (the same as {virtual_mem_avail}) {virtual_mem_total} {virtual_mem_cached} {swap_mem_used}
        // {swap_mem_free} {swap_mem_total}, and {virtual_mem_outof} for used / total. :.0f after a name sets the decimals,
        // as {virtual_mem_percent:.0f}. Right-click shows the alternate label.
        label: root.darknet ? "{virtual_mem_percent:.0f}%" : "{virtual_mem_used}/{virtual_mem_total}"
        alternateLabel: "VIRT: {virtual_mem_percent}% SWAP: {swap_mem_percent}%"
        updateInterval: 5000
        graphColor: theme.colors.accent
        // Square grid lines behind the graph
        graphGrid: true
        // The glyph in front of the text, drawn in iconFont and the text colour; "" for none
        icon: root.darknet ? "\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0" : "\u00a0\u00a0"
        iconSize: 14
        popupWidth: 400
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: root.usageColor
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The popup: the theme's, unless set here
        popupColor: theme.popup.background
        popupBorderColor: theme.popup.border
        popupTextColor: theme.colors.text
        popupRadius: theme.popup.radius
        popupGap: theme.popup.gap
        // Text in the popup: the theme's font family, in this widget's sizes
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 13
        popupSmallFont.family: theme.popup.font.family
        popupSmallFont.pixelSize: 12
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        popupDividerColor: theme.colors.divider
        popupSecondaryTextColor: theme.colors.textSecondary
        popupTertiaryTextColor: theme.colors.textTertiary
        popupCardColor: theme.colors.card
        popupCardBorderColor: theme.colors.cardBorder
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        popupIcons {
            pin: "\ue840"
            unpin: "\ue77a"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // The pin glyph, and each stat's value under its name
        popupIconSize: 14
        valueFont.family: theme.popup.font.family
        valueFont.pixelSize: 20
        valueFont.weight: 700
    }

    // The ring (chrono) or sparkline (darknet) is drawn over the icon, which is blank cells kept as its room
    Kit.Ring {
        visible: !root.darknet
        x: 1
        anchors.verticalCenter: parent.verticalCenter
        value: root.usage
        color: root.theme.ringColor ?? root.theme.colors.accent
        track: root.theme.ringTrack ?? root.theme.colors.divider
    }

    Kit.Spark {
        visible: root.darknet
        anchors.verticalCenter: parent.verticalCenter
        label: root.sparkName
        labelColor: root.theme.colors.accent
        font: root.theme.bar.font
        values: root.history
        color: root.usageColor
    }
}
