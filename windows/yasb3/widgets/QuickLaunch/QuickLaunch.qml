import QtQuick
import Yasb.Widgets

// YASB's QuickLaunch with its settings; change any value here
// Port: chrono's quick_launch: all 25 V2 providers, with V2's prefixes and order
QuickLaunch {
    settings {
        // Hotkey that opens the launcher, such as "alt+space"
        hotkey: "ctrl+alt+space"
        // active, cursor or primary: which screen's widget opens on the hotkey
        hotkeyScreen: "active"
        // What each search provider does: on or off, the prefix typed before a space to use it ("*" for none),
        // its order among the others, and its own options. Apps, colour, file search and GitHub notifications are on;
        // turn another on with `settings.calculator.enabled: true`.
        apps {
            enabled: true
            prefix: "*"
            priority: 0
            options: ({ show_recent: true, max_recent: 8, show_description: true })
        }
        bookmarks {
            enabled: true
            prefix: "*"
            priority: 1
            options: ({ browser: "all", profile: "Default" })
        }
        calculator {
            enabled: true
            prefix: "="
            priority: 2
        }
        clipboardHistory {
            enabled: true
            prefix: "cb"
            priority: 3
            options: ({ max_items: 30, show_preview: true })
        }
        color {
            enabled: true
            prefix: "c:"
            priority: 4
        }
        binance {
            enabled: false
            prefix: "crypto"
            priority: 0
            options: ({ pairs: ["BTC/USDT"], round: 2, open_url: false, domain: "api-gcp.binance.com" })
        }
        currency {
            enabled: true
            prefix: "$"
            priority: 5
        }
        devTools {
            enabled: true
            prefix: "dev"
            priority: 6
        }
        emoji {
            enabled: true
            prefix: ":"
            priority: 7
        }
        fileSearch {
            enabled: true
            prefix: "/"
            priority: 8
            options: ({ backend: "disk", show_path: true, show_preview: false })
        }
        githubNotifications {
            enabled: true
            prefix: "gh"
            priority: 9
            options: ({ token: "env" })
        }
        hackerNews {
            enabled: true
            prefix: "hn"
            priority: 10
            options: ({ cache_ttl: 300, max_items: 30 })
        }
        ipInfo {
            enabled: true
            prefix: "ip"
            priority: 11
        }
        killProcess {
            enabled: true
            prefix: "!"
            priority: 12
        }
        portViewer {
            enabled: true
            prefix: "pv"
            priority: 13
            options: ({ tcp_listening_only: true, include_established: false })
        }
        windowsSettings {
            enabled: true
            prefix: "@"
            priority: 14
        }
        snippets {
            enabled: true
            prefix: ";"
            priority: 15
            options: ({ type_delay: 200 })
        }
        ssh {
            enabled: true
            prefix: "ssh"
            priority: 16
            options: ({ ssh_config_path: "~/.ssh/config" })
        }
        systemCommands {
            enabled: true
            prefix: ">"
            priority: 17
        }
        unitConverter {
            enabled: true
            prefix: "~"
            priority: 18
        }
        vscode {
            enabled: true
            prefix: "vsc"
            priority: 19
            options: ({ state_storage_path: "C:/Users/nucle/AppData/Roaming/Windsurf/User/globalStorage/state.vscdb" })
        }
        webSearch {
            enabled: true
            prefix: "?"
            priority: 20
            options: ({ engine: "google", custom_engines: [], remove_engines: [] })
        }
        windowSwitcher {
            enabled: true
            prefix: "win"
            priority: 21
        }
        windowsTerminal {
            enabled: true
            prefix: "wt"
            priority: 22
        }
        worldClock {
            enabled: true
            prefix: "tz"
            priority: 23
        }
        wsl {
            enabled: true
            prefix: "wsl"
            priority: 24
            options: ({ show_online: true })
        }
        // The most results the launcher lists, and the most each provider looks for
        maxResults: 60
        // With nothing typed, list the providers that have a prefix instead of the apps
        homePage: true
        placeholder: "Search apps, files, web, windows..."
        rememberLastQuery: true
        showIcons: true
        resultIconSize: 32
        // The popup shows only the search bar until something is typed or a prefix is picked
        compactMode: false
        // One line per result: the title on the left and the description on the right, in at most half the row
        compactText: false
        popupWidth: 720
        popupHeight: 480
        // The glyph on the bar, drawn in iconFont and the text colour
        icon: "\uf002"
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
        popupSecondaryTextColor: theme.colors.textTertiary
        popupRadius: theme.popup.radius
        // Text in the popup: the theme's font family, in this widget's sizes
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 14
        popupSmallFont.family: theme.popup.font.family
        popupSmallFont.pixelSize: 12
        // Bold text in the preview, the search field and its glyph, each group's heading in the results, and the
        // colour's code under the picker's lens
        popupStrongFont.family: theme.popup.font.family
        popupStrongFont.pixelSize: 13
        popupStrongFont.weight: 600
        searchFont.family: theme.popup.font.family
        searchFont.pixelSize: 16
        searchIconSize: 18
        sectionFont.family: theme.popup.font.family
        sectionFont.pixelSize: 12
        sectionFont.weight: 600
        colorCodeFont.family: theme.popup.font.family
        colorCodeFont.pointSize: 9
        colorCodeFont.weight: 700
        popupIcons {
            search: "\ue721"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // Emoji shown in place of a result's icon
        emojiFont.family: "Segoe UI Emoji"
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        // The right-click menu on a result: the theme's, unless set here
        menuWidth: 200
        menuColor: theme.menu.background
        menuBorderColor: theme.menu.border
        menuTextColor: theme.colors.text
        menuRadius: theme.menu.radius
        menuFont: theme.menu.font
        // Milliseconds the right-click menu takes to fade in
        menuOpenDuration: theme.menu.openDuration
        // The icons in the text fields' right-click menu
        menuIconSize: 16
        popupDividerColor: theme.colors.divider
        popupHoverColor: theme.colors.hover
        popupSelectedColor: theme.colors.selected
    }
}
