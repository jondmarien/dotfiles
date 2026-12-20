import QtQuick
import Yasb.Widgets

// YASB's Bluetooth with its settings; change any value here
// Port: chrono's bluetooth: Nerd Font icons, dimmed when off
Bluetooth {
    settings {
        // Label placeholders: {device_name} and {device_count}; empty shows only the icon
        label: ""
        alternateLabel: "{device_name}"
        noDeviceLabel: "No devices connected"
        deviceSeparator: ", "
        // Longest label in characters, 0 for no limit
        maxLength: 0
        // Names to show instead of the devices' own, such as ({ "WH-1000XM4": "Headphones" })
        deviceAliases: ({})
        // The connected devices when the pointer rests on the widget
        tooltip: true
        iconSize: theme.bar.iconFont.pixelSize
        offIcon: "\udb80\udcb2"
        onIcon: "\udb80\udcaf"
        connectedIcon: "\udb80\udcb1"
        popupWidth: 344
        // Where the popup lines up with the widget: left, center or right; top, center or bottom on a vertical bar
        popupAlignment: "center"
        // Scroll the device list when it exceeds this height
        maxListHeight: 320
        errorColor: theme.colors.critical
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        accentColor: theme.colors.accent
        // The bar icon while Bluetooth is off, on, and connected to a device
        offColor: theme.colors.textDisabled
        onColor: settings.textColor
        connectedColor: settings.accentColor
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
        popupSecondaryBackgroundColor: theme.colors.backgroundSecondary
        popupDividerColor: theme.colors.divider
        popupSecondaryTextColor: theme.colors.textSecondary
        popupTertiaryTextColor: theme.colors.textTertiary
        popupHoverColor: theme.colors.hover
        popupCardColor: theme.colors.card
        popupCardBorderColor: theme.colors.cardBorder
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        popupIcons {
            // Each kind of device
            devices: ({
                headphones: "\ue7f6",
                headset: "\ue95b",
                speaker: "\ue7f5",
                phone: "\ue8ea",
                tablet: "\ue70a",
                laptop: "\ue7f8",
                computer: "\ue950",
                keyboard: "\ue765",
                mouse: "\ue962",
                controller: "\ue7fc",
                watch: "\ue918",
                camera: "\ue722",
                generic: "\ue702"
            })
            // For up to 10, 30, 60, 90 and 100 percent
            battery: ["\ueba0", "\ueba2", "\ueba5", "\ueba8", "\uebaa"]
            refresh: "\ue72c"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // Each device's icon, its battery glyph, and the glyph that looks for devices
        deviceIconSize: 20
        batteryIconSize: 16
        popupIconSize: 14
    }
}
