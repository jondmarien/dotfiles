import QtQuick
import Yasb.Themes

// Rosé Pine when Windows is dark, Rosé Pine Dawn when it is light
Theme {
    id: rosePine

    component Palette: QtObject {
        property color accent
        property color onAccent
        property color red
        property color yellow
        property color green
        property color text
        property color subtext
        property color overlay1
        property color overlay0
        property color surface2
        property color surface1
        property color surface0
        property color base
        property color mantle
        property color crust
    }

    // Iris is the accent, love the red, gold the yellow and leaf the green
    readonly property Palette main: Palette {
        accent: "#C4A7E7"
        onAccent: "#191724"
        red: "#EB6F92"
        yellow: "#F6C177"
        green: "#95B1AC"
        text: "#E0DEF4"
        subtext: "#908CAA"
        overlay1: "#6E6A86"
        overlay0: "#524F67"
        surface2: "#524F67"
        surface1: "#403D52"
        surface0: "#26233A"
        base: "#191724"
        mantle: "#16141F"
        crust: Qt.darker("#191724", 1.35)
    }

    readonly property Palette dawn: Palette {
        accent: "#907AA9"
        onAccent: "#FAF4ED"
        red: "#B4637A"
        yellow: "#EA9D34"
        green: "#6D8F89"
        text: "#464261"
        subtext: "#797593"
        overlay1: "#9893A5"
        overlay0: Qt.alpha("#9893A5", 0.7)
        surface2: "#CECACD"
        surface1: "#DFDAD9"
        surface0: "#F2E9E1"
        base: "#FAF4ED"
        mantle: "#F8F0E7"
        crust: "#DFDAD9"
    }

    readonly property Palette palette: dark ? main : dawn

    colors {
        text: palette.text
        textSecondary: palette.subtext
        textTertiary: palette.overlay1
        textDisabled: palette.overlay0
        textOnAccent: palette.onAccent
        background: palette.base
        backgroundSecondary: palette.mantle
        card: Qt.alpha(palette.surface0, 0.5)
        cardBorder: Qt.alpha(palette.crust, 0.5)
        border: palette.surface1
        divider: Qt.alpha(palette.surface1, 0.6)
        hover: Qt.alpha(palette.surface1, 0.5)
        pressed: Qt.alpha(palette.surface1, 0.3)
        selected: Qt.alpha(palette.surface1, 0.5)
        control: Qt.alpha(palette.surface0, 0.8)
        controlHover: Qt.alpha(palette.surface1, 0.8)
        controlPressed: Qt.alpha(palette.surface0, 0.5)
        controlBorder: Qt.alpha(palette.surface2, 0.4)
        smoke: Qt.alpha(palette.crust, 0.4)
        accent: palette.accent
        success: palette.green
        warning: palette.yellow
        critical: palette.red
    }

    menu.background: palette.mantle
}
