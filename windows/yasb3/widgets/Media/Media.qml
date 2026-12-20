import QtQuick
import Yasb.Widgets
import "../../common" as Kit

// YASB's Media with its settings; change any value here
// Port: chrono's media_lite stand-in: thumbnail, title and artist
Media {
    id: root

    settings {
        hideEmpty: true
        // The album art on the bar, in a circle; the icon glyph, in iconFont, shows while there is none
        showThumbnail: true
        thumbnailSize: 22
        icon: "\ue8d6"
        iconSize: theme.bar.iconFont.pixelSize
        showArtist: true
        showProgress: false
        // The title's widest size on the bar, in pixels
        maxLabelWidth: 150
        popupWidth: 280
        // The album art in the popup and its rounded corners
        imageSize: 160
        imageRadius: 12
        // The album art blurred behind the popup; artworkDim 0 shows it fully, 1 hides it
        artworkBackground: true
        artworkDim: 0.55
        // Shuffle and repeat while they are on
        activeColor: theme.colors.success
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: theme.bar.iconFont.family
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The glyph on the play button
        primaryGlyphColor: theme.colors.textOnAccent
        // The popup: the theme's, unless set here
        popupColor: theme.popup.background
        popupBorderColor: theme.popup.border
        popupTextColor: theme.colors.text
        popupRadius: theme.popup.radius
        popupGap: theme.popup.gap
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        // Text in the popup: the theme's font family, in this widget's sizes
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 13
        popupDividerColor: theme.colors.divider
        popupIcons {
            volume: "\ue767"
            muted: "\ue74f"
            // The player app's while it has no icon, and the album art's while there is none
            app: "\ue8d6"
            cover: "\ue8d6"
            shuffle: "\ue8b1"
            previous: "\uf8ac"
            play: "\uf5b0"
            pause: "\uf8ae"
            next: "\uf8ad"
            repeat: "\ue8ee"
            repeatOne: "\ue8ed"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // Glyphs: the play button's, the other buttons', the player app's when it has no icon, and the one shown
        // without a cover
        playIconSize: 20
        controlIconSize: 16
        appIconSize: 16
        coverIconSize: 40
        // The track's title and artist, and the times beside the timeline
        trackTitleFont.family: theme.popup.font.family
        trackTitleFont.pixelSize: 15
        trackTitleFont.weight: 600
        artistFont.family: theme.popup.font.family
        artistFont.pixelSize: 12
        artistFont.weight: 600
        timeFont.family: theme.popup.font.family
        timeFont.pixelSize: 11
        popupSecondaryTextColor: theme.colors.textSecondary
        popupTertiaryTextColor: theme.colors.textTertiary
        popupHoverColor: theme.colors.hover
        // The right-click menu: the theme's, unless set here
        menuColor: theme.menu.background
        menuBorderColor: theme.menu.border
        accentColor: theme.colors.accent
    }

    Kit.Pill { theme: root.theme }
}
