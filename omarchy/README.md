# Omarchy — darknet

Hacker-console setup for [Omarchy](https://omarchy.org/) (Arch + Hyprland + Quickshell): a purple/green `darknet` theme, a custom top bar, see-through terminals and rounded windows.

![wallpaper](themes/darknet/backgrounds/1-netscape.jpg)

## What's here

| Path | Goes to | What it is |
|---|---|---|
| `themes/darknet/` | `~/.config/omarchy/themes/darknet/` | Palette (purple `#b14bff` accent, phosphor-green text), purple Yaru icons, netscape wallpaper, 0.6 see-through terminal configs (foot, kitty, ghostty, alacritty), bar size tokens |
| `plugins/` | `~/.config/omarchy/plugins/` | Quickshell bar widgets and services (below) |
| `darknet-bar/` | `~/.config/omarchy/darknet-bar/` | `darknet-bar` layout/shape switcher + layouts |
| `shell.json` | `~/.config/omarchy/shell.json` | Bar layout (console, top) and enabled plugins |
| `shell.toml` | `~/.config/omarchy/shell.toml` | Machine-level font size (`base-size = 14`, bigger bar on a laptop panel) |
| `hypr/` | `~/.config/hypr/` | Rounded corners (`looknfeel.lua`); no title bar on Grok Bot + blur under the bar plate (`hyprland.lua`) |
| `wallpapers/` | — | Wallpaper generator script and the alternate deep-rain wallpaper |

### Plugins

| Plugin | Kind | Does |
|---|---|---|
| `chrono.workspaces` | bar widget | Clone of `omarchy.workspaces`: `0x1…0xA` labels, solid sliding block on the active one; `"style": "word"` setting for a single spelled-out workspace |
| `darknet.prompt` | bar widget | `user@host:~$` + focused window title, typed out on focus change |
| `darknet.sparks` | bar widget | CPU / MEM / NET sparklines from `/proc`, red under load; click opens btop |
| `darknet.netsec` | bar widget | `◆ SECURE` when a VPN/Tailscale interface is up, `◇ EXPOSED` otherwise; click shows/hides the LAN IP |
| `darknet.sep` | bar widget | Thin accent divider |
| `darknet.clock` | bar widget | Rolling-digit odometer clock (used by the zephyr layout) |
| `darknet.rope` | bar widget | Static line between two nodes (zephyr layout) |
| `darknet.plate` | service | Frosted-glass shape drawn behind a clear bar: `cyber`, `pill`, `tab` |
| `darknet.saverbar` | service | Hides the bar while the screensaver runs so it covers the whole screen |

## Install

```bash
cp -r themes/darknet ~/.config/omarchy/themes/
cp -r plugins/* ~/.config/omarchy/plugins/
cp -r darknet-bar ~/.config/omarchy/
ln -sf ~/.config/omarchy/darknet-bar/darknet-bar ~/.local/bin/darknet-bar
darknet-bar snapshot   # save your current bar so `darknet-bar original` can restore it

# Back up first — these replace your own files
cp shell.json shell.toml ~/.config/omarchy/
cp hypr/looknfeel.lua hypr/hyprland.lua ~/.config/hypr/

omarchy theme set darknet
omarchy hyprland window transparency glassy   # see-through terminals
omarchy restart shell
```

`shell.json` references some third-party plugins (Spotify, cava, plugin drawer, AI usage bar, disk space, …). Install them with `omarchy plugin add <git-url>` or remove their entries.

`shell.json` keeps Omarchy's stock lock screen (`omarchy.lock`) on. To use a third-party lock plugin instead, install it first, then disable `omarchy.lock`. Disabling it with nothing installed in its place leaves idle and manual locking with no lock screen.

Tested on Omarchy 4.6.1.

## Usage

```bash
darknet-bar shape cyber      # cyber | pill | tab | flat
darknet-bar console top      # console | zephyr | original, optional position
darknet-bar original         # restore the bar saved by `darknet-bar snapshot`
```

The first layout switch also saves a snapshot if none exists. The snapshot holds the whole bar (layout, background, position) and is never overwritten.

Notes:

- Re-applying the theme you're already on cycles to the next wallpaper in its folder, so the theme ships only `1-netscape.jpg`. The alternate is in `wallpapers/`.
- The machine-level `~/.config/omarchy/shell.toml` overrides a theme's `[font]`, which is why the font size lives there.
- `wallpapers/make-wallpapers.py <out-dir>` regenerates both wallpapers at 2560x1440 (needs Pillow, numpy and JetBrains Mono in `~/.local/share/fonts`).
