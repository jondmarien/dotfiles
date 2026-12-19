import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's Clock with its settings; change any value here
// Port: ilya's clock: {%a, %d %b - %I:%M %p}; darknet: Omarchy's odometer
Clock {
    id: root
    readonly property bool darknet: theme.variant === "darknet"
    // darknet: the label's text stays, unseen, under the odometer, which keeps its size and clicks
    color: darknet ? "transparent" : settings.popupTextColor
    rightPadding: darknet ? Math.max(0, odometer.implicitWidth - contentWidth) : 0

    settings {
        format: root.darknet ? "hh:mm:ss AP" : "ddd, dd MMM - hh:mm AP"
        alternateFormat: "dddd, dd MMMM yyyy - hh:mm AP"
        locale: ""
        timeZones: []
        showWeekNumbers: false
        accentColor: theme.colors.accent
        // Today's number in the calendar, on the accent colour
        todayTextColor: theme.colors.textOnAccent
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
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        // The arrows that change the month, the weekday names and the week numbers
        arrowFont.family: theme.popup.font.family
        arrowFont.pixelSize: 18
        weekdayFont.family: theme.popup.font.family
        weekdayFont.pixelSize: 11
        weekNumberFont.family: theme.popup.font.family
        weekNumberFont.pixelSize: 11
        popupDividerColor: theme.colors.divider
    }

    Kit.Pill { theme: root.theme; inset: 8 }

    Kit.Odometer {
        id: odometer
        visible: root.darknet
        anchors.verticalCenter: parent.verticalCenter
        x: root.leftPadding
        text: root.text
        font: root.font
        block: root.theme.colors.accent
        ink: root.theme.colors.background
        textColor: root.theme.colors.text
        digitHeight: Math.max(12, root.bar.height - 12)
    }
}
