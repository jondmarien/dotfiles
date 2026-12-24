import QtQuick
import QtQuick.Effects
import Yasb.Widgets

// YASB's AudioVisualizer with its settings; change any value here
// Port: chrono's audio_visualizer, with V2's gradient fill
AudioVisualizer {
    id: root
    // The theme's colours, bottom to top; the theme's text colour without them
    readonly property var stops: theme.visualizer ?? [theme.colors.text, theme.colors.text, theme.colors.text]

    settings {
        // "auto" follows the Windows default output device, or a device's full name like "Speakers (Realtek(R) Audio)"
        source: "SteelSeries Sonar - Media (SteelSeries Sonar Virtual Audio Device)"
        // bars, dots or waves
        style: "waves"
        // Height of the drawing in pixels
        graphHeight: 16
        // 0 to 100: higher is smoother and slower
        smoothness: 55
        // 0 to 100. With autoGain it sets how hard the loudest bands push to the top, otherwise 50 is 1x and 100 is 2x
        sensitivity: 50
        // Levels quiet and loud music to look the same
        autoGain: true
        // Most updates per second
        framerate: 60
        // Frequency range in Hz
        freqMin: 50
        freqMax: 12000
        // Hide while nothing plays, hideIdleAfter milliseconds after the audio stops
        hideIdle: true
        hideIdleAfter: 2000
        // mono or stereo. monoChannel is what mono shows: average, left or right
        channels: "stereo"
        monoChannel: "average"
        // Mono: high to low frequencies. Stereo: bass on the outside edges instead of the middle
        reverse: false
        // Grow from the middle instead of the bottom
        mirror: true
        // Fade at the ends in pixels: one number for both, or [left, right]
        edgeFade: [1, 1]
        // Bars style
        barCount: 16
        barWidth: 4
        barGap: 2
        // Dots style
        dotCount: 12
        dotSize: 2
        dotGap: 4
        // Waves style: its width in pixels
        waveWidth: 80
        // Takes the theme's text colour unless the widget file sets it
        color: "#ffffff"
    }

    // V3 draws the bars in one colour. Here they are drawn white and hidden, and mask a gradient, as V2's
    // -qproperty-fillbrush: linear-gradient(to top, #74c7ec, #89b4fa 50%, #cba6f7) filled them.
    ShaderEffectSource {
        id: bars
        anchors.fill: parent
        sourceItem: root.children[0]    // the widget's graph, its first item
        hideSource: true
        visible: false
    }

    Rectangle {
        id: fill
        anchors.fill: parent
        visible: false
        layer.enabled: true
        gradient: Gradient {
            GradientStop { position: 0; color: root.stops[2] }
            GradientStop { position: 0.5; color: root.stops[1] }
            GradientStop { position: 1; color: root.stops[0] }
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: fill
        maskEnabled: true
        maskSource: bars
    }
}
