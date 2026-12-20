import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's Github with its settings; change any value here
// Port: chrono's github: every 300 s (V2 seconds), up to 30
Github {
    id: root

    settings {
        // Label placeholder: {count}, the number of unread notifications. Empty shows only the logo
        label: ""
        // A personal access token; empty signs in from the popup instead. Environment.value("NAME") reads one from an
        // environment variable, such as one in YASB's .env file, to keep it out of this file
        token: ""
        // How often the notifications are fetched, in milliseconds, from 60000 to 3600000
        updateInterval: 300000
        // The most notifications fetched, up to 100
        maxNotifications: 30
        onlyUnread: false
        // Only notifications for these reasons, such as ["mention", "review_requested"]; empty shows every reason
        reasonFilters: []
        // Whether each issue and pull request shows its comment count, which takes a request more for each
        showCommentCount: true
        hideEmpty: false
        popupWidth: 424
        popupHeight: 624
        // The glyph on the bar, drawn in iconFont and the text colour; "" shows the GitHub logo
        icon: "\ueba1"
        iconSize: theme.bar.iconFont.pixelSize
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The dot on the bar while there is something unread, and on each unread notification
        badgeColor: theme.colors.critical
        unreadColor: theme.colors.accent
        // Errors in the popup, such as a fetch that failed
        errorColor: theme.colors.critical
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
            markRead: "\ue73e"
            refresh: "\ue72c"
            open: "\ue76c"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // The arrow of the link to GitHub
        footerIconSize: 10
        // Each notification's title, read and unread
        notificationFont.family: theme.popup.font.family
        notificationFont.pixelSize: 14
        unreadNotificationFont.family: theme.popup.font.family
        unreadNotificationFont.pixelSize: 14
        unreadNotificationFont.weight: 600
        // Signing in: the prompt, and the code to enter on GitHub
        signInFont.family: theme.popup.font.family
        signInFont.pixelSize: 15
        codeFont.family: "Consolas"
        codeFont.pixelSize: 24
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        popupTextColor: theme.colors.text
        popupSecondaryBackgroundColor: theme.colors.backgroundSecondary
        popupDividerColor: theme.colors.divider
        popupHoverColor: theme.colors.hover
        popupSelectedColor: theme.colors.selected
        popupSecondaryTextColor: theme.colors.textSecondary
    }

    Kit.Pill { theme: root.theme }
}
