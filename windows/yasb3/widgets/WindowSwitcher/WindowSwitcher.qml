import QtQuick
import Yasb.Widgets

// YASB's WindowSwitcher with its settings; change any value here
// Port: chrono's window_switcher: alt+w on the screen under the pointer, with previews
WindowSwitcher {
    settings {
        // Hotkey that opens the switcher, such as "alt+w". With a modifier it works like Alt+Tab: hold alt and press w
        // to move on, let go of alt to switch
        hotkey: "alt+w"
        // active, cursor or primary: which screen's widget opens on the hotkey
        hotkeyScreen: "cursor"
        // Pixels of each window's icon; with previews a small one sits beside the title instead
        appIconSize: 48
        previewIconSize: 16
        // The most windows side by side before the row scrolls, 1 or more; the row never takes more than 90% of the screen
        maxVisibleApps: 5
        // The selected window's title under the row
        showTitle: true
        // A live picture of each window under its title
        preview: true
        // Pixels of each picture's width, 100 to 360; its height is 9/16 of it
        previewWidth: 240
        // The glyph on the bar, drawn in iconFont and the text colour
        icon: "\uf2d2"
        iconSize: theme.bar.iconFont.pixelSize
        textColor: theme.colors.text
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The popup: the theme's, unless set here
        popupColor: theme.popup.background
        popupBorderColor: theme.popup.border
        popupTextColor: theme.colors.text
        popupDividerColor: theme.colors.divider
        popupSelectedColor: theme.colors.selected
        accentColor: theme.colors.accent
        popupRadius: theme.popup.radius
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        // Pixels around the row, around each window and inside it, and of the selected window's border
        popupPadding: 10
        itemSpacing: 5
        itemPadding: 10
        itemRadius: 8
        selectionBorderWidth: 2
        // Each window's title beside its icon when previews show, in the theme's font family
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 13
        // The selected window's title under the row
        windowTitleFont.family: theme.popup.font.family
        windowTitleFont.pixelSize: 12
        windowTitleFont.weight: 600
    }
}
