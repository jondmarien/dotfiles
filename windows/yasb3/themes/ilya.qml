import QtQuick
import Yasb.Themes

// ilya: the look of windows/yasb/ilya (YASB 2) in YASB 3. Colours come from ilya's styles.css, which hard-codes a
// Catppuccin Mocha style palette; the V2 hover colour came from the Windows accent (yasb_colors.css).
// The properties and function after the four groups are this port's own: the widget copies in widgets\ and
// layouts\ilya.qml read them, so the same widgets draw the ilya or the darknet look from the theme alone.
Theme {
    colors {
        text: "#ffffff"                                 // styles.css * { color: #ffffff }
        textSecondary: Qt.alpha("#cdd6f4", 0.75)
        textTertiary: "#a2b1c7"
        textDisabled: Qt.alpha("#cdd6f4", 0.35)
        textOnAccent: "#11111b"
        background: "#14141e"                           // rgba(20, 20, 30)
        backgroundSecondary: Qt.alpha("#11111b", 0.4)
        card: Qt.alpha("#89b4fa", 0.04)                 // .cpu-popup .stat-item
        cardBorder: Qt.alpha("#89b4fa", 0.08)
        border: Qt.alpha("#89b4fa", 0.16)               // island and pill outline
        divider: Qt.alpha("#89b4fa", 0.12)
        hover: Qt.alpha("#89b4fa", 0.14)                // .ws-btn:hover
        pressed: Qt.alpha("#89b4fa", 0.10)
        selected: Qt.alpha("#89b4fa", 0.20)             // .ws-btn.focused_*
        control: Qt.alpha("#ffffff", 0.06)
        controlHover: Qt.alpha("#ffffff", 0.10)
        controlPressed: Qt.alpha("#ffffff", 0.04)
        controlBorder: Qt.alpha("#89b4fa", 0.16)
        smoke: Qt.alpha("#000000", 0.3)
        accent: "#89b4fa"                               // the icon blue all over styles.css
        success: "#a6e3a1"
        warning: "#f9e2af"
        critical: "#f38ba8"
    }

    bar {
        background: Qt.alpha("#14141e", 0.85)           // .yasb-bar.adaptive
        border: Qt.alpha("#89b4fa", 0.16)
        font.family: "JetBrainsMono NFP"
        font.pixelSize: 12
        font.weight: Font.DemiBold
        // Kept on Segoe Fluent Icons so the built-in glyphs still draw; the widget copies that use Nerd Font
        // glyphs set their own iconFont.
        iconFont.family: "Segoe Fluent Icons"
        iconFont.pixelSize: 16
    }

    popup {
        background: Qt.alpha("#14141e", 0.92)
        border: Qt.alpha("#89b4fa", 0.16)
        radius: 8                                       // round_corners_type: "normal"
        gap: 6                                          // offset_top: 6
        openDuration: 180
        closeDuration: 140
        font.family: "Segoe UI"                         // ilya's popups used Segoe UI
        iconFont.family: "Segoe Fluent Icons"
    }

    menu {
        background: "#1e1e2e"
        border: Qt.alpha("#89b4fa", 0.16)
        radius: 8
        font.family: "Segoe UI"
        font.pixelSize: 13
        openDuration: 150
    }

    // This port's own values
    property string variant: "ilya"
    // The small bordered pill V2 drew around the clock, volume, launchpad, github, updates and media
    property color pill: Qt.alpha("#14141e", 0.5)
    property color pillBorder: Qt.alpha("#89b4fa", 0.16)
    property real pillRadius: 5
    property real pillHeight: 24
    // The audio visualizer's fill, bottom to top (V2 -qproperty-fillbrush)
    property list<color> visualizer: ["#74c7ec", "#89b4fa", "#cba6f7"]
    // The ring behind the CPU, memory and GPU labels (V2 progress_bar)
    property color ringColor: "#91d7e3"
    property color ringTrack: "#242739"

    // V2's status-low/medium/high/critical label colours, thresholds 25/50/90
    function usageColor(percent: real): color {
        if (percent <= 25) return "#a6e3a1"
        if (percent <= 50) return "#f9e2af"
        if (percent <= 90) return "#fab387"
        return "#f38ba8"
    }
}
