import QtQuick
import Yasb.Widgets

// YASB's Notifications with its settings; change any value here
// Port: chrono's notifications: hidden when empty
Notifications {
    settings {
        hideEmpty: true
        popupWidth: 364
        // The popup grows with its notifications up to this height
        popupHeight: 544
        // The bell on the bar, drawn in iconFont and the text colour, and the one while Do Not Disturb is on
        icon: "\uf476"
        doNotDisturbIcon: "\ue7ed"
        iconSize: theme.bar.iconFont.pixelSize
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The dot on the bar while there are notifications
        badgeColor: theme.colors.critical
        // The popup: the theme's, unless set here
        popupColor: theme.popup.background
        popupBorderColor: theme.popup.border
        popupRadius: theme.popup.radius
        popupGap: theme.popup.gap
        // Text in the popup: the theme's font family, in this widget's sizes
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 13
        popupSmallFont.family: theme.popup.font.family
        popupSmallFont.pixelSize: 12
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        popupIcons {
            doNotDisturb: "\ue7ed"
            clearAll: "\ue74d"
            // The X on each app's group and on each notification
            dismiss: "\ue711"
            empty: "\uea8f"
            open: "\ue76c"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // The glyph when there are no notifications, and the arrow of the settings link
        emptyIconSize: 28
        footerIconSize: 10
        // Each app's name over its notifications; each notification's title, age and attribution
        appNameFont.family: theme.popup.font.family
        appNameFont.pixelSize: 12
        appNameFont.weight: 600
        notificationTitleFont.family: theme.popup.font.family
        notificationTitleFont.pixelSize: 13
        notificationTitleFont.weight: 600
        timeFont.family: theme.popup.font.family
        timeFont.pixelSize: 11
        attributionFont.family: theme.popup.font.family
        attributionFont.pixelSize: 11
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        popupSecondaryTextColor: theme.colors.textSecondary
        popupTextColor: theme.colors.text
        popupSecondaryBackgroundColor: theme.colors.backgroundSecondary
        popupDividerColor: theme.colors.divider
        popupHoverColor: theme.colors.hover
        popupSelectedColor: theme.colors.selected
        popupCardColor: theme.colors.card
        popupCardBorderColor: theme.colors.cardBorder
    }
}
