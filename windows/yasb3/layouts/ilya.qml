import Yasb.Bar

// ilya's V2 bar (style: "adaptive", .yasb-bar.adaptive in styles.css): a rail along the top with the widget groups
// on islands. Split widgets in config.yaml start a new island, the way V2's Grouper boxed wm_controls and
// hardware_widget. With theme: darknet the islands lose their corners and the rail thins to a line.
IslandBar {
    readonly property bool darknet: theme.variant === "darknet"

    color: theme.bar.background
    border.width: 1
    border.color: theme.bar.border
    railHeight: darknet ? 1 : 4         // -qproperty-railheight: 4
    radius: darknet ? 0 : 12            // -qproperty-islandradius: 12
    edgeRadius: 0
    padding: 10                         // grouppadding 6, plus room for the pills
    spacing: 14                         // .widget padding 0 10px + margin 0 2px, less what the pills reach out
}
