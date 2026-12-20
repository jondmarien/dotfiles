import QtQuick
import "../amnweb.claudeusage" as Addon

// The amnweb.claudeusage addon, used as it is, with its bar label in bold and coloured by the % it shows, on the
// theme's usage scale (green, yellow, orange, red), like CPU, memory and GPU. The addon's own file is untouched, so
// `yasbc addons update amnweb.claudeusage` still updates it.
Addon.ClaudeUsage {
    id: root

    // The first number before a % in the label: the 5-hour use, or the 7-day use after a right-click
    readonly property real percent: Number((text.match(/(\d+(?:\.\d+)?)%/) ?? [])[1] ?? NaN)

    settings {
        textColor: isNaN(root.percent) || !root.theme.usageColor ? root.theme.colors.text
                                                                 : root.theme.usageColor(root.percent)
        font.weight: Font.Bold
    }
}
