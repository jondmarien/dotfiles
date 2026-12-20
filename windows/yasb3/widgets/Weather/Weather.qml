import QtQuick
import Yasb.Widgets

// YASB's Weather with its settings; change any value here
// Port: chrono's open_meteo: metric, no decimals, every 600 s (V2 seconds), 12-hour times
Weather {
    settings {
        // Widgets with the same id show the same saved place; give a widget its own id for another place
        locationId: "weather"
        // metric or imperial
        units: "metric"
        // Days in the popup, 1 to 14
        forecastDays: 7
        // How often the forecast is fetched, in milliseconds, from 60000 to 86400000
        updateInterval: 600000
        // Whether temperatures are rounded to whole degrees
        hideDecimal: true
        // 24h or 12h
        timeFormat: "12h"
        // Label placeholders: {temp}, {feelslike}, {min_temp}, {max_temp}, {humidity}, {pressure}, {precipitation},
        // {precipitation_probability}, {rain_chance}, {snow_chance}, {wind}, {wind_dir}, {cloud}, {uv}, {location},
        // {condition_text}, {is_day}, {sunrise} and {sunset}; empty shows only the picture
        label: "{temp}"
        alternateLabel: "{location}: Min {min_temp}, Max {max_temp}, Humidity {humidity}, Wind {wind}"
        noLocationLabel: qsTr("Set location")
        // The place, the sky and today's temperatures when the pointer rests on the widget
        tooltip: true
        // The picture, or glyph, in front of the label
        showIcon: true
        iconSize: 16
        // Pictures by condition in place of YASB's own SVGs, such as ({ sunnyDay: "sun.png", default: "sky.svg" });
        // a condition left out keeps YASB's. The conditions: sunnyDay, clearNight, cloudyDay, cloudyNight, foggyDay,
        // foggyNight, drizzleDay, drizzleNight, rainyDay, rainyNight, snowyDay, snowyNight, thunderstormDay,
        // thunderstormNight and default
        pictures: ({})
        // Glyphs drawn in iconFont on the bar instead of the pictures, by the same conditions,
        // such as ({ sunnyDay: "\ue30d", clearNight: "\ue32b", rainyDay: "\ue308", default: "\ue30d" })
        glyphs: ({ sunnyDay: "\udb81\udd99", clearNight: "\ue3c2", cloudyDay: "\ue21d", cloudyNight: "\ue226", drizzleDay: "\ue371", drizzleNight: "\ue371", rainyDay: "\ue371", rainyNight: "\ue371", snowyDay: "\udb81\udf17", snowyNight: "\udb81\udf17", foggyDay: "\ue303", foggyNight: "\ue346", thunderstormDay: "\ue30f", thunderstormNight: "\ue338", default: "\udb81\udd99" })
        // Hotkey that opens the popup, such as "alt+shift+w"
        hotkey: ""
        popupWidth: 424
        // Where the popup lines up with the widget: left, center or right; top, center or bottom on a vertical bar
        popupAlignment: "center"
        showHourly: true
        // The narrowest an hour gets; the hours share out the rest of the width
        hourWidth: 54
        // Scroll the days when they exceed this height
        maxListHeight: 320
        // The days' temperature bars run from cold to warm across the week's coldest and warmest; the hourly graph is cold
        coldColor: theme.dark ? "#2F7CF6" : "#0B3F9E"
        warmColor: theme.dark ? "#8BE0FF" : "#3AA0F0"
        // Chances of rain and snow
        rainColor: theme.colors.textTertiary
        errorColor: theme.colors.critical
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        // Glyphs take the theme's icon font, each part unless the widget file sets it
        iconFont.family: "JetBrainsMono NFP"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The mark of the temperature now on today's bar
        markerColor: theme.dark ? "#202020" : "#F3F3F3"
        // The popup: the theme's, unless set here
        popupColor: theme.popup.background
        popupBorderColor: theme.popup.border
        popupTextColor: theme.colors.text
        popupSecondaryTextColor: theme.colors.textSecondary
        popupRadius: theme.popup.radius
        popupGap: theme.popup.gap
        // Text in the popup: the theme's font family, in this widget's sizes
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 13
        popupSmallFont.family: theme.popup.font.family
        popupSmallFont.pixelSize: 12
        popupIcons {
            refresh: "\ue72c"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // Glyphs in the popup, such as the refresh button
        popupIconSize: 14
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        // The right-click menu of the place search: the theme's, unless set here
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
        popupSecondaryBackgroundColor: theme.colors.backgroundSecondary
        popupCardColor: theme.colors.card
        popupCardBorderColor: theme.colors.cardBorder
        popupDividerColor: theme.colors.divider
        popupTertiaryTextColor: theme.colors.textTertiary
        popupHoverColor: theme.colors.hover
        popupSelectedColor: theme.colors.selected
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        // The temperature now at the top; the sky, each day's name and temperatures and each hour's value; each
        // reading's value; each hour's time, and the hour now
        temperatureFont.family: theme.popup.font.family
        temperatureFont.pixelSize: 48
        temperatureFont.weight: 300
        forecastFont.family: theme.popup.font.family
        forecastFont.pixelSize: 14
        readingFont.family: theme.popup.font.family
        readingFont.pixelSize: 14
        readingFont.weight: 600
        hourFont.family: theme.popup.font.family
        hourFont.pixelSize: 12
        nowFont.family: theme.popup.font.family
        nowFont.pixelSize: 12
        nowFont.weight: 600
    }
}
