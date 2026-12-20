import QtQuick
import Yasb.Widgets

// YASB's Wallpapers with its settings; change any value here
// Port: chrono's wallpapers: one folder, the split transition, a portrait strip
Wallpapers {
    settings {
        // Folders searched for wallpapers, subfolders included; empty for your Pictures folder
        folders: ["E:/-- DESKTOP -- MOVE LATER/wALLpapers"]
        // Transition before a wallpaper is set on every screen, one the Wallpapers service docs list, or "" for none
        transition: "split"
        // How long that transition plays, in milliseconds; 0 sets the wallpaper without one
        transitionDuration: 800
        // Commands run through cmd.exe, out of sight, once a wallpaper is set, after its transition. {image} becomes
        // the image's path, so 'matugen image "{image}"' themes the bar from it. A command still running from the last
        // wallpaper is not run again.
        runAfter: []
        icon: "\udb83\ude09"
        iconSize: theme.bar.iconFont.pixelSize
        // Hotkey that opens the gallery, such as "alt+w", and its screen: active, cursor or primary
        hotkey: ""
        hotkeyScreen: "active"
        thumbnailWidth: 220
        // landscape or portrait
        orientation: "portrait"
        selectedScale: 1.4
        spacing: 6
        cornerRadius: 20
        accentColor: theme.colors.accent
        animationDuration: 120
        // How long the thumbnails take to fan out from behind the current wallpaper when the gallery opens
        openDuration: 450
        slideSpeed: 8
        textColor: theme.colors.text
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // A thumbnail still loading, and the gallery's message while there are none
        placeholderColor: Qt.alpha("#808080", 0.3)
        galleryTextColor: "#ffffff"
        // The popup: the theme's, unless set here
        // Text in the popup: the theme's font family, in this widget's sizes
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 13
        // The right-click menu: its width, and a look that is the theme's unless set here
        menuWidth: 200
        menuColor: theme.menu.background
        menuBorderColor: theme.menu.border
        menuTextColor: theme.colors.text
        menuRadius: theme.menu.radius
        menuFont: theme.menu.font
        // Milliseconds the right-click menu takes to fade in
        menuOpenDuration: theme.menu.openDuration
    }
}
