import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's Updates with its settings; change any value here
// Port: chrono's update_check: winget only, checked every 60 minutes (V2's interval was in minutes)
Updates {
    id: root

    settings {
        // Which sources are checked; winget and Scoop are left out where they are not installed
        windowsUpdate: false
        winget: true
        scoop: false
        // How often Windows Update is checked, in milliseconds, from 1800000 to 604800000
        windowsInterval: 86400000
        // How often winget and Scoop are checked, in milliseconds, from 600000 to 604800000
        packageInterval: 3600000
        // Updates to leave out, by a name or id they contain, in any case, such as ["Microsoft.Edge", "Defender"]
        exclude: []
        // Label placeholders: {count}, {windows}, {winget} and {scoop}
        label: "{count}"
        // The glyph in front of the label, in the icon font
        icon: "\uf0ab"
        // Hides the widget while there is nothing to update and no restart waiting
        hideWhenNone: true
        tooltip: true
        // Hotkey that opens the popup, such as "alt+shift+u"
        hotkey: ""
        popupWidth: 364
        // Where the popup lines up with the widget: left, center or right; top, center or bottom on a vertical bar
        popupAlignment: "center"
        // The updates scroll when they exceed this height
        maxListHeight: 420
        accentColor: theme.colors.accent
        cautionColor: theme.colors.warning
        criticalColor: theme.colors.critical
        successColor: theme.colors.success
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconSize: 14
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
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
        popupSmallFont.family: theme.popup.font.family
        popupSmallFont.pixelSize: 12
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        popupSecondaryBackgroundColor: theme.colors.backgroundSecondary
        popupCardColor: theme.colors.card
        popupCardBorderColor: theme.colors.cardBorder
        popupDividerColor: theme.colors.divider
        popupTertiaryTextColor: theme.colors.textTertiary
        popupHoverColor: theme.colors.hover
        popupControlColor: theme.colors.control
        popupControlHoverColor: theme.colors.controlHover
        popupControlPressedColor: theme.colors.controlPressed
        popupControlBorderColor: theme.colors.controlBorder
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        popupIcons {
            refresh: "\ue72c"
            upToDate: "\ue930"
            restart: "\ue777"
            skip: "\ued1a"
            update: "\ue896"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // Glyphs: the popup's buttons and warnings, and the one shown when everything is up to date
        popupIconSize: 14
        statusIconSize: 28
        // The message when everything is up to date, each source's name and count, each update's name, and each
        // skipped update's name
        statusFont.family: theme.popup.font.family
        statusFont.pixelSize: 14
        sectionFont.family: theme.popup.font.family
        sectionFont.pixelSize: 14
        sectionFont.weight: 600
        countFont.family: theme.popup.font.family
        countFont.pixelSize: 11
        countFont.weight: 600
        updateNameFont.family: theme.popup.font.family
        updateNameFont.pixelSize: 13
        updateNameFont.weight: 600
        skippedNameFont.family: theme.popup.font.family
        skippedNameFont.pixelSize: 14
    }

    Kit.Pill { theme: root.theme }
}
