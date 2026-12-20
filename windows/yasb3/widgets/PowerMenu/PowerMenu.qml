import QtQuick
import Yasb.Widgets

// YASB's PowerMenu with its settings; change any value here
// Port: chrono's power_menu: with your user and the uptime
PowerMenu {
    settings {
        // The glyph on the bar, drawn in iconFont and the text colour
        icon: "\uf011"
        iconSize: theme.bar.iconFont.pixelSize
        // The buttons, in order, each with its action's icon from popupIcons. Actions: lock, signout, sleep, hibernate,
        // restart, shutdown, force_restart, force_shutdown
        buttons: [
            { action: "lock", label: qsTr("Lock") },
            { action: "signout", label: qsTr("Sign out") },
            { action: "sleep", label: qsTr("Sleep") },
            { action: "restart", label: qsTr("Restart") },
            { action: "shutdown", label: qsTr("Shut down") }
        ]
        // Your picture, name, email and account type above the buttons
        showUser: true
        avatarSize: 96
        showUptime: true
        // How dark the screen gets behind the menu, 0 to 1; it is also blurred when the bar has a backdrop
        dim: 0.4
        // Fade in and out, in milliseconds
        animationDuration: 200
        // The icon on the bar takes the theme's text colour unless the widget file sets it
        textColor: theme.colors.text
        // Text and icons on the full-screen menu, which is always over a darkened screen
        menuColor: "#ffffff"
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The popup: the theme's, unless set here
        // The user's name, email and account type, each button's glyph and text, and the uptime, in the theme's
        // popup font family
        userNameFont.family: theme.popup.font.family
        userNameFont.pixelSize: 32
        userNameFont.weight: 600
        emailFont.family: theme.popup.font.family
        emailFont.pixelSize: 13
        emailFont.weight: 600
        accountTypeFont.family: theme.popup.font.family
        accountTypeFont.pixelSize: 11
        accountTypeFont.weight: 600
        buttonIconSize: 24
        buttonFont.family: theme.popup.font.family
        buttonFont.pixelSize: 13
        buttonFont.weight: 600
        uptimeFont.family: theme.popup.font.family
        uptimeFont.pixelSize: 12
        popupIcons {
            // In place of your picture while there is none
            user: "\ue77b"
            lock: "\ue72e"
            signout: "\uf3b1"
            sleep: "\ue708"
            restart: "\ue777"
            shutdown: "\ue7e8"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
    }
}
