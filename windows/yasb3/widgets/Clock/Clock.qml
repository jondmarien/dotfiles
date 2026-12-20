import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's Clock with its settings; change any value here
// Port: chrono's clock: {%a, %d %b - %I:%M %p}; darknet: Omarchy's console clock, [ ddd h:mm:ss AP ]
Clock {
    id: root
    readonly property bool darknet: theme.variant === "darknet"

    settings {
        format: root.darknet ? "'[ 'ddd h:mm:ss AP' ]'" : "ddd, dd MMM - hh:mm AP"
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
}
