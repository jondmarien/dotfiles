import QtQuick
import Yasb.Themes

// darknet: the Omarchy palette from omarchy/themes/darknet (colors.toml, shell.bar.toml) on the same widgets.
// Rounded like chrono, green-on-black text, purple accent. Set theme: darknet in config.yaml to switch.
Theme {
    colors {
        text: "#a8e6b4"                                 // foreground
        textSecondary: "#7fcf92"                        // light_foreground
        textTertiary: "#5a4a78"                         // dark_foreground
        textDisabled: Qt.alpha("#a8e6b4", 0.35)
        textOnAccent: "#07050c"
        background: "#07050c"
        backgroundSecondary: "#050309"                  // dark_background
        card: "#120c1e"                                 // lighter_background
        cardBorder: "#2a1645"
        border: Qt.alpha("#b14bff", 0.45)
        divider: "#3a2a55"                              // muted
        hover: Qt.alpha("#b14bff", 0.18)
        pressed: Qt.alpha("#b14bff", 0.12)
        selected: "#2a1645"                             // selection
        control: Qt.alpha("#b14bff", 0.08)
        controlHover: Qt.alpha("#b14bff", 0.16)
        controlPressed: Qt.alpha("#b14bff", 0.06)
        controlBorder: Qt.alpha("#b14bff", 0.30)
        smoke: Qt.alpha("#000000", 0.5)
        accent: "#b14bff"
        success: "#00ff41"
        warning: "#ffb000"
        critical: "#ff3b5c"
    }

    bar {
        background: Qt.alpha("#07050c", 0.88)           // Omarchy uses 0.6 over Hyprland blur; Windows' blur lets bright wallpapers through, so denser
        border: Qt.alpha("#b14bff", 0.45)
        font.family: "JetBrainsMono NFP"
        font.pixelSize: 12
        font.weight: Font.DemiBold
        iconFont.family: "Segoe Fluent Icons"
        iconFont.pixelSize: 16
    }

    popup {
        background: Qt.alpha("#07050c", 0.92)
        border: Qt.alpha("#b14bff", 0.45)
        radius: 8
        gap: 6
        openDuration: 160
        closeDuration: 120
        font.family: "JetBrainsMono NFP"
        iconFont.family: "Segoe Fluent Icons"
    }

    menu {
        background: "#0b0814"
        border: Qt.alpha("#b14bff", 0.45)
        radius: 8
        font.family: "JetBrainsMono NFP"
        font.pixelSize: 12
        openDuration: 120
    }

    // This port's own values, read by the widget copies
    property string variant: "darknet"
    property color pill: "transparent"
    property color pillBorder: "transparent"
    property real pillRadius: 5
    property real pillHeight: 24
    property list<color> visualizer: ["#00ff41", "#00e5c0", "#b14bff"]
    property color ringColor: "#b14bff"
    property color ringTrack: "#2a1645"

    // Readouts and sparklines from green to red as load rises, at chrono's 25/50/90 thresholds
    function usageColor(percent: real): color {
        if (percent <= 25) return "#00ff41"     // green
        if (percent <= 50) return "#ffd25a"     // bright_yellow
        if (percent <= 90) return "#ff7a1a"     // orange
        return "#ff3b5c"                        // red
    }
}
