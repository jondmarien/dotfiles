import Yasb.Bar

// chrono's V2 bar (style: "adaptive", .yasb-bar.adaptive in styles.css): a rail along the top with the widget groups
// on islands. Split widgets in config.yaml start a new island, the way V2's Grouper boxed wm_controls and
// hardware_widget. Both themes use it; the colours come from the theme.
IslandBar {
    color: theme.bar.background
    border.width: 1
    border.color: theme.bar.border
    railHeight: 4                       // -qproperty-railheight: 4
    radius: 12                          // -qproperty-islandradius: 12
    edgeRadius: 0
    padding: 10                         // grouppadding 6, plus room for the pills
    spacing: 14                         // .widget padding 0 10px + margin 0 2px, less what the pills reach out
}
