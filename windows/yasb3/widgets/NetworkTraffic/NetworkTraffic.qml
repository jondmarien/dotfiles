import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's NetworkTraffic with its settings; change any value here
// Port: chrono's traffic: down and up speed in bytes, every 5 s; darknet: a sparkline of both
NetworkTraffic {
    id: root
    readonly property bool darknet: theme.variant === "darknet"
    // Download and upload together, the last 24 readings, for the sparkline
    property var rates: []
    onStatsChanged: rates = [...rates, (stats.downloadRate ?? 0) + (stats.uploadRate ?? 0)].slice(-24)

    settings {
        // Label placeholders: {download_speed} {upload_speed}, 0 below minimumDownloadRate and minimumUploadRate;
        // {session_downloaded} {session_uploaded} {session_time} while YASB runs; {today_downloaded} {today_uploaded},
        // {week_downloaded} {week_uploaded} and {month_downloaded} {month_uploaded} for the last 7 and 30 days, from
        // Windows' usage estimates; {network} {adapter} {ip}. Such as "↓ {download_speed}  ↑ {upload_speed}".
        // Right-click shows the alternate label.
        label: root.darknet ? "{download_speed}" : "\ueab4 {download_speed}  \ueab7 {upload_speed}"
        alternateLabel: "Download {download_speed}  Upload {upload_speed}"
        // "auto" follows the adapter Windows uses for internet; an adapter name, such as "Ethernet" or "Wi-Fi", watches that
        // adapter alone, even when another one carries the internet
        interfaceName: "auto"
        updateInterval: root.darknet ? 2000 : 5000
        speedUnit: "bytes"
        decimals: 1
        // Bar-label thresholds in bytes per second; the popup always shows the measured rates
        minimumUploadRate: 1000
        minimumDownloadRate: 1000
        hideWhenOffline: false
        showInterfaceName: true
        showInternetInfo: true
        tooltip: true
        icon: root.darknet ? "\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0\u00a0" : ""
        iconSize: 14
        hotkey: ""
        alternateHotkey: ""
        resetHotkey: ""
        labelWidth: 0
        labelAlignment: Qt.AlignLeft
        popupWidth: 404
        // Where the popup lines up with the widget: left, center or right; top, center or bottom on a vertical bar
        popupAlignment: "center"
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The download and upload graphs, and the internet status while there is internet
        downColor: theme.dark ? "#62a8ff" : "#1269d8"
        upColor: theme.dark ? "#b39aff" : "#8457ce"
        internetColor: theme.dark ? "#8fd5a4" : "#237b45"
        // The chosen period's tab, and the card with the numbers of the pointed sample
        // The tab takes the selected fill over a card: a card alone is fainter in dark mode than a tab under the pointer
        tabColor: Qt.tint(theme.colors.card, theme.colors.selected)
        tabBorderColor: theme.colors.cardBorder
        // The numbers card floats over the graph, so it takes the menu's colours, which hide what is behind it
        detailColor: theme.menu.background
        detailBorderColor: theme.menu.border
        // The popup: the theme's, unless set here
        popupColor: theme.popup.background
        popupBorderColor: theme.popup.border
        popupTextColor: theme.colors.text
        popupSecondaryTextColor: theme.colors.textSecondary
        popupRadius: theme.popup.radius
        popupGap: theme.popup.gap
        // Text in the popup: the theme's font family, in this widget's sizes
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 13
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        popupSecondaryBackgroundColor: theme.colors.backgroundSecondary
        popupDividerColor: theme.colors.divider
        popupTertiaryTextColor: theme.colors.textTertiary
        popupHoverColor: theme.colors.hover
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        popupSmallFont.family: theme.popup.font.family
        popupSmallFont.pixelSize: 12
        // The connection's name and the history's heading, the date of the pointed day, each live rate, and the
        // total over the period
        popupStrongFont.family: theme.popup.font.family
        popupStrongFont.pixelSize: 14
        popupStrongFont.weight: 600
        detailTitleFont.family: theme.popup.font.family
        detailTitleFont.pixelSize: 13
        detailTitleFont.weight: 600
        rateFont.family: theme.popup.font.family
        rateFont.pixelSize: 20
        rateFont.weight: 600
        totalFont.family: theme.popup.font.family
        totalFont.pixelSize: 25
        totalFont.weight: 600
        popupIcons {
            refresh: "\ue72c"
            pin: "\ue840"
            unpin: "\ue77a"
            wifi: "\ue701"
            ethernet: "\ue839"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // The glyphs of the history's buttons, and of the connection
        popupIconSize: 14
        connectionIconSize: 19
    }

    Kit.Spark {
        visible: root.darknet
        anchors.verticalCenter: parent.verticalCenter
        label: "NET"
        labelColor: root.theme.colors.accent
        font: root.theme.bar.font
        values: root.rates
        maximum: Math.max(65536, ...root.rates)
        color: root.theme.colors.text
    }
}
