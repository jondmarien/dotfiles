import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's Launchpad with its settings; change any value here
// Port: chrono's launchpad
Launchpad {
    id: root

    settings {
        // Hotkey that opens the launchpad, such as "alt+l"
        hotkey: "alt+l"
        // active, cursor or primary: which screen's widget opens on the hotkey
        hotkeyScreen: "active"
        // Pixels of the popup; it never takes more than 90% of the screen
        popupWidth: 860
        popupHeight: 600
        // Pixels of each app's icon, and of the room inside each tile around its icon and name
        appIconSize: 48
        tilePadding: 32
        // The most apps side by side in an open group
        groupColumns: 4
        searchPlaceholder: "Search apps..."
        // The glyph on the bar, drawn in iconFont and the text colour
        icon: "\udb85\udcde"
        iconSize: theme.bar.iconFont.pixelSize
        searchIconSize: 16
        popupIcons {
            search: "\ue721"
            // The mark on a hidden app's tile
            hidden: "\ued1a"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        textColor: theme.colors.text
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The popup: the theme's, unless set here
        popupColor: theme.popup.background
        popupBorderColor: theme.popup.border
        popupTextColor: theme.colors.text
        popupSecondaryTextColor: theme.colors.textSecondary
        popupHoverColor: theme.colors.hover
        popupSelectedColor: theme.colors.selected
        // Behind a group's icons on its tile
        popupCardColor: theme.colors.card
        accentColor: theme.colors.accent
        popupRadius: theme.popup.radius
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        // Milliseconds apps take to slide to their new place, and a group to open or close
        moveDuration: 220
        groupDuration: 220
        // An open group, and the shade laid over the grid behind it
        groupColor: theme.colors.background
        groupBorderColor: theme.popup.border
        smokeColor: theme.colors.smoke
        groupRadius: 12
        // Text in the popup: the theme's font family, in this widget's sizes
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 12
        searchFont.family: theme.popup.font.family
        searchFont.pixelSize: 16
        groupNameFont.family: theme.popup.font.family
        groupNameFont.pixelSize: 16
        groupNameFont.weight: 600
        // The right-click menus: the theme's, unless set here
        menuWidth: 200
        menuColor: theme.menu.background
        menuBorderColor: theme.menu.border
        menuTextColor: theme.colors.text
        menuRadius: theme.menu.radius
        menuFont: theme.menu.font
        menuOpenDuration: theme.menu.openDuration
        // The icons in the text fields' right-click menu
        menuIconSize: 16
    }

    Kit.Pill { theme: root.theme }
}
