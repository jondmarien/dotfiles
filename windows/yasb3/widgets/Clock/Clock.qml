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
        // The first one shows on the bar until you pick another in the popup; empty for local time
        timeZones: []
        // Names the city on the bar
        tooltip: true
        showWeekNumbers: false
        // false leaves only the calendar
        showAlarms: true
        // "HH:mm" for a 24-hour clock
        alarmFormat: "h:mm AP"
        // Beside the clock, for the next timer
        showTimeLeft: true
        // The quick start buttons
        timerMinutes: [5, 10, 15, 30]
        snoozeMinutes: 5
        // Repeats every soundInterval milliseconds, for soundSeconds
        sound: true
        soundSeconds: 60
        soundInterval: 3000
        // The timer icon on the bar
        iconFont.family: theme.bar.iconFont.family
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        iconSize: theme.bar.iconFont.pixelSize
        icons {
            timer: "\ue916"
            alarm: "\uea8f"
            pause: "\ue769"
            resume: "\ue768"
            cancel: "\ue711"
            previous: "\ue70e"
            next: "\ue70d"
            remove: "\ue74d"
        }
        accentColor: theme.colors.accent
        // Today in the calendar and the chosen days of an alarm
        todayTextColor: theme.colors.textOnAccent
        popupWidth: 300
        popupHeight: 350
        // The popup: the theme's, unless set here
        popupColor: theme.popup.background
        popupBorderColor: theme.popup.border
        popupTextColor: theme.colors.text
        popupSecondaryTextColor: theme.colors.textSecondary
        // Other months, turned off alarms and paused timers
        popupOffTextColor: theme.colors.textTertiary
        popupHoverColor: theme.colors.hover
        // Days an alarm doesn't ring
        popupControlColor: theme.colors.control
        popupCardColor: theme.colors.card
        popupCardBorderColor: theme.colors.cardBorder
        // Behind the chosen time
        popupChosenColor: theme.colors.selected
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
        popupTitleFont.pixelSize: 12
        popupTitleFont.weight: 600
        popupTabFont.family: theme.popup.font.family
        popupTabFont.pixelSize: 12
        popupTabFont.weight: 600
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        popupIconSize: 12
        // Times on the cards, and the chosen one in the picker
        timeFont.family: theme.popup.font.family
        timeFont.pixelSize: 20
        timeFont.weight: 600
        timeFont.features: { "tnum": 1 }
        // The other times in the picker
        pickerFont.family: theme.popup.font.family
        pickerFont.pixelSize: 15
        weekdayFont.family: theme.popup.font.family
        weekdayFont.pixelSize: 11
        weekNumberFont.family: theme.popup.font.family
        weekNumberFont.pixelSize: 11
        popupDividerColor: theme.colors.divider
    }

    Kit.Pill { theme: root.theme; inset: 8 }
}
