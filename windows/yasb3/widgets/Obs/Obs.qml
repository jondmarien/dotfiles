import QtQuick
import Yasb
import Yasb.Widgets
import "../../common" as Kit

// YASB's Obs with its settings; change any value here
// Port: always on the bar, faint while OBS is closed; the password comes from OBS_PASSWORD
Obs {
    id: root

    settings {
        // obs-websocket's server, in OBS under Tools > WebSocket Server Settings
        host: "localhost"
        port: 4455
        // Its password; it can come from an environment variable, such as Environment.value("OBS_PASSWORD")
        password: Environment.value("OBS_PASSWORD")
        // Hides the widget while OBS is not running or its server is off
        hideWhenDisconnected: false
        // Hides the widget while nothing is recorded or streamed and the replay buffer is off
        hideWhenIdle: false
        blinkingIcon: true
        showRecordTime: true
        showStreamTime: true
        showSceneName: false
        // Shows a glyph on the bar while the replay buffer, the virtual camera or studio mode is on
        showReplayBuffer: true
        showVirtualCam: false
        showStudioMode: false
        tooltip: true
        // Glyphs on the bar; icon is OBS's record glyph, shown while idle
        icon: "\ue7c8"
        pausedIcon: "\ue769"
        streamIcon: "\ue93e"
        replayBufferIcon: "\ue81c"
        virtualCamIcon: "\ue714"
        studioModeIcon: "\ue7f4"
        // Hotkey that opens the popup, such as "alt+shift+o"
        hotkey: ""
        // Hotkey that starts or stops recording
        recordHotkey: ""
        // Hotkey that pauses or resumes recording
        pauseHotkey: ""
        // Hotkey that starts or stops streaming
        streamHotkey: ""
        // Hotkey that starts or stops the replay buffer
        replayBufferHotkey: ""
        // Hotkey that saves the replay buffer to a file
        saveReplayHotkey: ""
        // Hotkey that turns the virtual camera on or off
        virtualCamHotkey: ""
        // Hotkey that turns studio mode on or off
        studioModeHotkey: ""
        popupWidth: 324
        // Where the popup lines up with the widget: left, center or right; top, center or bottom on a vertical bar
        popupAlignment: "center"
        liveColor: theme.colors.critical
        pausedColor: theme.colors.warning
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconSize: theme.bar.iconFont.pixelSize
        iconFont.family: theme.bar.iconFont.family
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The text of a button that starts or stops something
        strongTextColor: theme.colors.textOnAccent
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
        popupCardColor: theme.colors.card
        popupCardBorderColor: theme.colors.cardBorder
        popupDividerColor: theme.colors.divider
        popupTertiaryTextColor: theme.colors.textTertiary
        popupControlColor: theme.colors.control
        popupControlHoverColor: theme.colors.controlHover
        popupControlPressedColor: theme.colors.controlPressed
        popupControlBorderColor: theme.colors.controlBorder
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        popupIcons {
            record: "\ue7c8"
            paused: "\ue769"
            stream: "\ue93e"
            replayBuffer: "\ue81c"
            virtualCam: "\ue714"
            studioMode: "\ue7f4"
            scene: "\ue8b9"
            microphone: "\ue720"
            desktopAudio: "\ue767"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // The glyphs beside the recording, streaming and other rows
        popupIconSize: 15
    }

    Kit.Pill { theme: root.theme }
}
