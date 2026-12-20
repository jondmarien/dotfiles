import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's Gpu with its settings; change any value here
// Port: chrono's gpu: label GPU, a ring, the label coloured by usage
Gpu {
    id: root
    readonly property bool darknet: theme.variant === "darknet"
    // The newest reading; history is the widget's own list of the last 60
    readonly property real usage: history.length ? history[history.length - 1] : 0
    readonly property color usageColor: theme.usageColor ? theme.usageColor(usage) : theme.colors.text
    readonly property string sparkName: "GPU"
    // The readout in bold; set here, not in settings, so yasbc addons update keeps it
    settings.font.weight: Font.Bold

    settings {
        // Label placeholders: {info[utilization]} in %, sizes such as 8.0G: {info[mem_used]} {info[mem_free]}
        // {info[mem_total]} {info[mem_shared_used]} {info[mem_shared_total]}, {info[temp]} in °C, {info[fan_speed]} in %,
        // {info[power_draw]} in W, {info[name]} and {info[index]}. :.0f after a name sets the decimals, as
        // {info[utilization]:.0f}. Right-click shows the alternate label.
        label: root.darknet ? "{info[utilization]:.0f}%" : "GPU"
        alternateLabel: "GPU {info[utilization]}% {info[temp]}\u00b0C {info[power_draw]}W"
        updateInterval: 5000
        gpuIndex: 0
        graphColor: theme.colors.accent
        // Square grid lines behind the graph
        graphGrid: true
        temperatureColor: theme.colors.warning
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
