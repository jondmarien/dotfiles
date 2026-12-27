# chrono on YASB 3

A port of `windows/yasb/ilya` (YASB 2.0.9) to YASB 3.0.0 Dev, with two looks on the same widgets:

- **chrono**: your V2 bar, with islands, pills, rings, usage colours and the gradient visualizer.
- **darknet**: your Omarchy darknet colours and widget looks, on the same rounded islands. It has a `user@host:~$`
  prompt, Omarchy's `[ ddd h:mm:ss AP ]` console clock, `0x` workspaces with a sliding glowing block, and CPU,
  memory, GPU and network sparklines.

In both looks, the CPU, memory, GPU and Claude readouts are bold, and coloured by use: green up to 25%, yellow up to
50%, orange up to 90%, red above.

It runs in YASB 3. Both looks were loaded in `C:\Users\nucle\.config\yasb` and the bar logged no QML errors.

| Look | Real YASB 3 render |
| --- | --- |
| chrono | [screenshots/v3-chrono.png](screenshots/v3-chrono.png) |
| darknet | [screenshots/v3-darknet.png](screenshots/v3-darknet.png) |
| Your V2 bar | skipped; see [The V2 screenshot](#the-v2-screenshot) |

Both are screen captures of the top of the main screen, over the wallpaper.

## Switch looks

`config.yaml` starts on darknet. To switch, change one line, then save:

```yaml
theme: darknet          # or chrono
```

The theme carries a `variant` value, and the widget files read it. That's how the same Clock changes its format and
the same CPU swaps its ring for a sparkline. Both looks use `layouts/rail-islands.qml`.

## Is the port feasible?

Yes. Most of chrono carries over, and the parts you'd notice most (islands, pills, rings, usage colours, the
visualizer gradient, Quick Launch providers) all came back. That's without a single full copy of a YASB widget.

| V2 widget on the bar | YASB 3 | Status |
| --- | --- | --- |
| bin | `RecycleBin` (this port's own widget, on V3's RecycleBin service) | Ported. Left-click opens the bin, middle-click empties it. |
| update_check | `Updates` | Ported: winget only, every 60 minutes |
| wm_controls → glazewm_workspaces | `Workspaces` (this port's own, from YASB's GlazewmWorkspaces) | Ported, on its own island. The shown workspace's highlight slides to the new one on every switch (Alt+#, click or scroll). |
| quick_launch | `QuickLaunch` | Ported, all 25 providers with V2's prefixes and order |
| window_switcher | `WindowSwitcher` | Ported: alt+w, previews |
| media_lite | `Media` | **Changed**: no Media Lite in V3. The full Media widget shows the thumbnail, title and artist. |
| audio_visualizer | `AudioVisualizer` | Ported, with the gradient |
| github | `Github` | Ported |
| clock | `Clock` | Ported. Alarms and timers are in the calendar popup (left-click), not on V2's middle and right click. **Lost**: holidays. |
| none on this bar | `Obs` | New: YASB's OBS widget, beside the clock. Faint while OBS is closed; the recording or streaming time shows while live. |
| open_meteo | `Weather` | Ported, with V2's Nerd Font weather glyphs. **Lost**: the hourly rain/snow buttons and animations. |
| pomodoro | `amnweb.pomodoro` (addon) | Ported, in the addon's own look: a ring and the accent colour, no pill |
| claude_usage | `Claude` (this port's own: the `amnweb.claudeusage` addon, wrapped) | Ported. The addon's label, `Claude {five_hour}%`, in bold and coloured by use. |
| codex_usage | none | **Lost**: no V3 widget or addon |
| hardware_widget → memory, cpu, gpu | `Memory`, `Cpu`, `Gpu` | Ported: labels, rings, usage colours, on one island |
| hardware_widget → traffic | `NetworkTraffic` | Ported. **Changed**: one colour, not V2's green down and red up. |
| hardware_widget → disk | `avodahrwx.drives` (addon) | **Changed**: one drive on the bar (C:), with all drives and their health in its popup |
| wallpapers | `Wallpapers` | Ported: folder, split transition, portrait strip |
| volume | `Volume` | Ported. **Changed**: the icon and level are one colour, not V2's blue icon. |
| notes | `amnweb.notes` (addon) | Ported, in the addon's own look |
| launchpad | `Launchpad` | Ported. **Rebuild**: your apps and groups (V2's `apps.json` doesn't import). |
| bluetooth | `Bluetooth` | Ported |
| notifications | `Notifications` | Ported |
| control_center | `amnweb.controlcenter` (addon) | Ported, in the addon's own look |
| power_menu | `amnweb.orbit` (addon) | **Changed**: the actions burst out as a ring of orbs, and you hold one to run it. The ported built-in `PowerMenu` (no Hibernate or Cancel) is kept in `widgets\PowerMenu` to swap back. |

These are lost across the whole bar:

- **Hover colour.** V2 coloured every widget in the Windows accent under the pointer (`.widget:hover`). V3's built-in
  widgets have no hover colour option.
- **Two-tone widgets.** The icon and label of a V3 widget share one `textColor`, so you lose V2's blue volume icon,
  blue CPU icon and green/red traffic.
- **CPU, memory and GPU clicks are swapped.** In V2, left-click toggled the label and right-click opened the menu. V3
  is the other way round, and a settings copy can't change its mouse handling.
- **pywal.** `inject-wal-colors.ps1` wrote CSS, and V3 has no CSS. It was already switched off. A theme can follow the
  Windows accent with `system.accent`.
- **Grouper's collapse button.** It was off in chrono anyway.

Defined in V2 but not on its bar: `glazewm_restore` and `burpcord` are ported as `GlazewmRestore` and `Burpcord`,
ready to add. `server_monitor`, `language`, `taskbar` and the Komorebi widgets are built into V3 (`ServerMonitor`,
`Language`, `Taskbar`, `KomorebiWorkspaces`) if you want them. `komorebi_control` has no V3 version.

## What's in this folder

```text
config.yaml                 the bar: layout, theme, widget names
themes/chrono.qml             your V2 palette, from styles.css
themes/darknet.qml          the Omarchy palette, from omarchy/themes/darknet
layouts/rail-islands.qml    IslandBar: 4 px rail, 12 px islands (V2 style: "adaptive"), for both themes
common/                     drawn parts the widget files share: Pill, Ring, Spark
widgets/<Builtin>/          settings copies of 18 YASB widgets, each with its manifest.json
widgets/Workspaces/         GlazeWM workspaces: chrono buttons or darknet 0x cells, each with a sliding highlight
widgets/RecycleBin/         V2's bin
widgets/Split/              ends one island and starts the next: the Grouper stand-in
widgets/Claude/             the amnweb.claudeusage addon with its % bold and coloured by use
widgets/Prompt/             darknet's user@host:~$ prompt; takes no room with chrono
widgets/GlazewmRestore/     V2's glazewm_restore custom widget (not on the bar, as in V2)
widgets/Burpcord/           V2's burpcord custom widget and its script (not on the bar, as in V2)
backup-basic-yasb3/         the live config folder as it was before this port
screenshots/                real renders of the bar
update-widgets.ps1          updates the widget copies after a YASB update and keeps their imports
wallpapers/                 the Omarchy darknet wallpaper at 2560x1440, with 100.x addresses, and its generator
```

### How the widget files work

Each `widgets/<Builtin>/<Builtin>.qml` is exactly what `yasbc addons install <Builtin>` writes. That's
`Clock { settings { ... } }`, with every option, plus the `manifest.json` that records the widget's version. Your V2
values are filled in, and each file says at the top what it ports. Some files also draw on the widget:

- **Pills** (Clock, Github, Updates, Volume, Launchpad, Media): `Kit.Pill`, a rounded rectangle behind the widget.
- **Rings** (Memory, Cpu, Gpu): the widget's icon is set to blank cells, and `Kit.Ring` draws in that room from the
  widget's own `history`. The label is bold, in the theme's `usageColor()`, with V2's 25/50/90 thresholds.
- **Gradient** (AudioVisualizer): the bars are drawn white and hidden, then used as the mask of a gradient
  (`MultiEffect`).
- **darknet** (Memory, Cpu, Gpu, NetworkTraffic): the same room holds `Kit.Spark`.

`widgets/Claude` works the same way on an addon: it uses `amnweb.claudeusage` as it is, reads the % out of its
label, and sets the label's colour and weight.

Because these are settings copies, not `--full` copies, `yasbc addons update` can still bring in YASB's changes and
keep your values. Run it through `update-widgets.ps1`, which puts back the imports `yasbc` drops. Settings that `yasbc`
doesn't write itself, such as the bold readouts, sit outside the `settings` block (`settings.font.weight`) so an update
keeps them.

## Migration checklist

### Back up

- [x] V2 config: `windows/yasb/ilya` is in git, and `C:\Users\nucle\.config\yasb\yasb2` is untouched.
- [x] The basic YASB 3 setup: copied to `backup-basic-yasb3/` before anything changed. `.env`, `yasb.log` and `yasb2\`
  were left out: `.env` holds secrets, and the other two aren't part of the setup. YASB's own backup zip is also in
  `C:\Users\nucle\.config\yasb-backups`.

To go back to the basic setup, copy `backup-basic-yasb3\config.yaml` over the live one. Then delete `themes\chrono.qml`,
`themes\darknet.qml`, `layouts\rail-islands.qml`, `common\` and this port's folders in `widgets\`, and
run `yasbc reload`.

### Install

- [x] YASB 3.0.0 Dev.
- [x] JetBrainsMono NFP, which you already use.
- [x] Addons already installed and used: `amnweb.pomodoro`, `amnweb.claudeusage`, `amnweb.controlcenter`,
  `avodahrwx.drives`.
- [x] `amnweb.notes`, installed with `yasbc addons install amnweb.notes` and on the bar.
- [x] `amnweb.orbit`, installed and on the bar as the power menu, in place of `PowerMenu`.
- [x] `avodahrwx.prefs`, installed and on the bar before the power menu. It's new in V3, not a V2 widget: a button that
  opens one settings panel for the addons that support it, such as `avodahrwx.drives`.
- [ ] Optional, for drive health in the Drives popup: LibreHardwareMonitor's web server on port 8085.
- [x] `amnweb.todo`, installed and on the bar between Github and the clock. It's new in V3, not a V2 widget.
- Installed but not used: `amnweb.hwmonitor`, `avodahrwx.displays`, `amnweb.floatingislands`,
  `amnweb.rosepine`. `amnweb.hwmonitor` is the closest addon to your hardware Grouper: CPU, memory and GPU in one
  widget, with network in its popup. This port keeps the three built-ins instead, so each keeps its own popup and
  graph.
- Don't install a config addon. It replaces the whole folder.

### Deploy

Copy everything except `README.md`, `update-widgets.ps1`, `backup-basic-yasb3/`, `screenshots/` and `wallpapers/` into
`C:\Users\nucle\.config\yasb`, then restart YASB:

```powershell
robocopy . "$env:USERPROFILE\.config\yasb" /E /XD backup-basic-yasb3 screenshots wallpapers /XF README.md update-widgets.ps1
```

```powershell
yasbc reload
```

YASB reloads a file you save. But a file that's new while YASB runs logs `File name case mismatch` until YASB
restarts.

### Rebuild by hand

- [ ] **Weather location**: open the Weather popup and set it.
- [ ] **Launchpad**: add your apps and groups. Your V2 icons are in `windows/yasb/ilya/launchpad/icons`.
- [ ] **GitHub**: sign in from the widget, or set `token: Environment.value("GITHUB_TOKEN")` with the token in `.env`
  and `import Yasb` at the top of the file.
- [ ] **OBS**: turn on the server in OBS under Tools > WebSocket Server Settings, and put its password in `.env` as
  `OBS_PASSWORD=...`. Then restart YASB.
- [ ] **Claude usage label**, if you want V2's `5h% · reset`: add a `label` line to the `settings` in
  `widgets\Claude\Claude.qml`, such as `label: "Claude {five_hour}% · {five_hour_reset}"`. That file is yours, so
  addon updates keep it.
- [ ] **Burpcord**, if you add it: put `BURP_API_KEY=...` in `.env`. Also rotate the key that's hard-coded in
  `windows/yasb/ilya/scripts/burpcord-status.ps1`, because it's committed to this repo. This port's copy of the script
  reads the key from `BURP_API_KEY` instead.
- [ ] **Codex usage**: there's no widget for it. A small `Process` widget could run the Codex CLI, as `Burpcord`
  runs its script.
- [ ] **After each YASB update**: when YASB says a copy is out of date, it shows the stock widget until the copy is
  updated. This can happen often on the Dev channel. Run `.\update-widgets.ps1`, not `yasbc addons update <Widget>`
  on its own. `yasbc` keeps your values, but rewrites each copy's header to `import Yasb.Widgets` alone. That drops
  the imports the pills, rings, sparklines and gradient need, so YASB would skip those widgets. The script runs
  `yasbc addons update` on every copy of a YASB widget, then puts each copy's own header back. Run it on the live
  folder (the default), then copy the changed `widgets\` folders back here, or run it here with
  `-ConfigDir <this folder>`. `Workspaces`, `RecycleBin`, `Split`, `Prompt`, `Claude`, `GlazewmRestore` and
  `Burpcord` are this port's own, so YASB never swaps them out.
  A Dev build can also change a widget's options without raising its version, as `Clock` did in dev-29c856c2. Then
  YASB says everything is up to date, but the widget is missing from the bar and `yasb.log` names the option. Set
  `version` to 0 in that copy's `manifest.json` and run the script again.

## Where I disagree with the reference draft

The draft's file format was right: `Clock { settings { ... } }` is exactly what `yasbc addons install` writes. Most of
its option names exist too. These are the parts I changed:

1. **No `manifest.json` in the widget copies.** YASB records a copy's version in that file. Without it, it can't tell
   a copy is out of date, and `yasbc addons update` can't refresh it. Every copy here comes from `yasbc` with its
   manifest.
2. **`iconFont` set to JetBrainsMono NFP in the theme.** That font draws every widget's icons, and V3's built-in
   glyphs are Segoe Fluent codepoints. They'd turn into other characters wherever the draft didn't override them:
   Media's controls, Notifications' do-not-disturb, Updates' status icons, the popups. Here the theme keeps Segoe
   Fluent, and only the widgets that use your Nerd Font glyphs set their own `iconFont`.
3. **"Pills, rings and usage colours need full copies."** They don't. A settings copy is a normal QML object you can
   add children to, and Cpu, Memory and Gpu expose their `history`. Pills, rings, usage colours and the gradient are
   all drawn from settings copies. Only the workspaces got a widget of their own, and only so a YASB update can't
   swap the darknet look out.
4. **"Quick Launch providers didn't carry over."** They map 1:1. V3 has the same providers, with the same prefixes and
   options. All 25 are on, in V2's order, with your VS Code (Windsurf) state path and your SSH config.
5. **Update intervals.** The draft's seconds-to-ms conversions for GitHub (300 s) and Weather (600 s) were right. It
   dropped winget's `interval: 60`, which V2 counted in **minutes**, so it's `packageInterval: 3600000` here. CPU,
   memory, GPU and traffic were already in milliseconds in V2.
6. **No groups.** The draft put the Grouper widgets inline. Here, `Split` gives wm_controls and hardware_widget an
   island each, as close as V3 gets to V2's boxes.
7. **`amnweb.notes` on the bar.** It wasn't installed then, so YASB would have alerted and left it out. It's on the
   bar now that you've installed it.
8. **darknet as a palette swap.** Your darknet look is also in its widgets: the prompt, the `0x` workspaces with a
   sliding block, and the sparklines. A recolour alone doesn't read as darknet; the first version of this port made
   the same mistake. Its background is also 0.88 opaque, not Omarchy's 0.6, because Windows' blur lets a bright
   wallpaper wash out a 0.6 bar.
9. **`layouts/islands.qml`.** The draft's layout reused the basic setup's file name, so copying it in overwrites your
   current layout. This port's layout is `rail-islands.qml`.
10. **Tight spacing.** The draft used `spacing: 4` and `padding: 6`, which would make the pills overlap. Here it's
    14 and 10, which reproduces V2's 10 px padding and 2 px margins.
11. **"Unclear whether Weather covers your options."** It covers the bar: V3's condition names are exactly V2's icon
    keys, so your Nerd Font weather glyphs carry straight over.
12. **The custom RecycleBin.** The draft drew bar text with `Text` and a hard-coded colour. YASB's rules for bar text
    are `Label` and the theme's colours.
13. **Mockups.** The draft's previews were drawn from CSS. The screenshots here are the real bar.

## Assumptions

- The bar keeps V2's values: `status-bar` on every screen, 34 px, top, `reserve_space` (V2 `windows_app_bar`),
  `always_on_top: false`, and the backdrop blur.
- chrono's colours are styles.css's fixed palette. The accent is `#89b4fa`, not the Windows accent, because V2 used the
  Windows accent only for hover, which V3 can't do.
- The left slot is three islands: [bin, updates] [workspaces] [launcher, switcher, media, visualizer]. The right slot
  is two: [hardware] [everything else].
- darknet's clock uses the format from your Omarchy console layout, `[ ddd h:mm:ss AP ]`, in place of the odometer.
- darknet uses the same rounded islands as chrono, and rounded popups and menus, as you asked.
- The Weather glyphs are used in both looks, because V2 showed glyphs, not pictures.

## Not checked yet

- **Popups and clicks.** The bar loads and draws in both looks, with no QML errors in `yasb.log`. No popup was opened
  and no widget was clicked: Quick Launch's 25 providers, the calendar, the Drives popup and the workspace clicks
  haven't been tried.
- **`Burpcord` and `GlazewmRestore`** aren't on the bar, so they have never been loaded.
- **`Claude`'s saved data.** The addon keeps its cache and token history in its data folder. I haven't checked
  whether that folder follows the wrapper's name, so its history may start over once.
- **The log.** One reload logged `RuntimeError: wrapped C/C++ object of type RecycleBinMonitor has been deleted`. It
  came from the old bar being torn down inside YASB's RecycleBin service, not from a widget file, and the bar came back
  normally.

## The V2 screenshot

Skipped on purpose. YASB 2 isn't installed any more. The newest V2 bar screenshot on disk is from January 2026, with
an older layout. If you want one later, a real V2 shot means running YASB 2.0.9 from its MSI (`yasb-2.0.9-x64.msi`, 34.7 MB, from
github.com/amnweb/yasb/releases/tag/v2.0.9). It would be unpacked with `msiexec /a` into a temp folder, not
installed. Then YASB 3 stops for a moment, and V2 runs on a temp copy of `windows/yasb/ilya`.
