import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's Volume with its settings; change any value here
// Port: chrono's volume: icon and level, Nerd Font icons
Volume {
    id: root

    settings {
        // Label placeholders: {level}, the volume as 30%, or mutedText while muted and noDeviceText without an output
        // device; {device}, the output device's name. Empty shows only the icon
        label: "{level}"
        mutedText: "mute"
        noDeviceText: "No Device"
        // Percentage points per wheel step
        scrollStep: 2
        invertWheel: false
        // Windows' default sound when a slider is let go, to hear the new level
        beepOnRelease: true
        popupWidth: 324
        // The speaker on the bar: the first of icons at 0%, the rest spread over 1 to 100% from quietest to loudest, the
        // last also drawn faint behind; mutedIcon while muted
        icons: ["\uf026", "\uf026", "\uf027", "\uf028"]
        mutedIcon: "\ueee8"
        iconSize: theme.bar.iconFont.pixelSize
        // Volumes of the apps playing, under the master slider; appsExpanded opens them with the popup
        showApps: true
        appsExpanded: false
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        // The faint full-volume waves behind the speaker's lit ones
        iconTrackColor: theme.colors.textDisabled
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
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
        // Popup icons; device is the speaker on each output device
        popupIcons {
            check: "\ue73e"
            open: "\ue76c"
            expand: "\ue70d"
            collapse: "\ue70e"
            device: "\ue7f5"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // Each device's glyph, the mark on the device in use, and the arrow of the settings link
        deviceIconSize: 14
        checkIconSize: 12
        footerIconSize: 10
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        popupTextColor: theme.colors.text
        popupSecondaryBackgroundColor: theme.colors.backgroundSecondary
        popupDividerColor: theme.colors.divider
        popupSecondaryTextColor: theme.colors.textSecondary
        popupTertiaryTextColor: theme.colors.textTertiary
        popupHoverColor: theme.colors.hover
        popupSelectedColor: theme.colors.selected
        popupCardColor: theme.colors.card
        popupCardBorderColor: theme.colors.cardBorder
        // Text and accent in the popup
        accentColor: theme.colors.accent
    }

    Kit.Pill { theme: root.theme }
}
