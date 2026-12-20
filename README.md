# Dotfiles

My desktop setups: a tiling Windows 11 desktop, and a hacker-console Omarchy (Arch + Hyprland) setup that shares its darknet look.

## Windows 11

A keyboard-driven Windows 11 desktop: GlazeWM tiling, a YASB 3 status bar in two looks, WezTerm and a customised PowerShell 7.

![darknet wallpaper](windows/yasb3/wallpapers/preview.jpg)

**darknet** look (the default):

![YASB 3 bar, darknet look](windows/yasb3/screenshots/readme-darknet.png)

**chrono** look (the YASB 2 style):

![YASB 3 bar, chrono look](windows/yasb3/screenshots/readme-chrono.png)

<details>
<summary><strong>Core Components</strong></summary>

### Window Management
- **GlazeWM**: primary tiling window manager, with 9 workspaces across two monitors
- **komorebi**: alternative tiling window manager, with the same workspace layout, driven by **whkd** hotkeys
- **YASB 3**: status bar with workspaces, system monitors, media, weather and quick launch, in a darknet and a chrono look
- **tacky-borders**: borders on the focused window

### Terminal Environment
- **WezTerm**: GPU-accelerated terminal with a modular Lua configuration
- **PowerShell 7**: main shell, with a customised profile
- **oh-my-posh**: prompt theme engine (Catppuccin Mocha)
- **starship**: alternative prompt, with the jetpack preset
- **fastfetch**: system information with a custom CHRON0'S-R1G logo

### Shell Enhancement Tools
- **zoxide**: smart directory navigation, replacing `cd`
- **eza**: `ls` replacement with icons
- **Terminal-Icons**: file and folder icons in the terminal
- **posh-git**: Git status in the prompt

</details>

<details>
<summary><h2>YASB 3 Status Bar</h2></summary>

The bar lives in [`windows/yasb3/`](windows/yasb3/), a port of the YASB 2 config to YASB 3, where widgets, themes and layouts are QML files. One line in its `config.yaml` switches between two looks on the same widgets:

**darknet** (`theme: darknet`, the default): the Omarchy palette, a `user@host:~$` prompt with the active window, `0x` workspaces with a glowing block that slides on every switch, CPU, memory, GPU and network sparklines, and a `[ ddd h:mm:ss AP ]` clock.

![YASB 3 bar, darknet look](windows/yasb3/screenshots/readme-darknet.png)

**chrono** (`theme: chrono`): the YASB 2 look, with island-style groups, bordered pills, CPU, memory and GPU rings and a gradient audio visualizer.

![YASB 3 bar, chrono look](windows/yasb3/screenshots/readme-chrono.png)

In both looks:
- **Left**: recycle bin, updates, GlazeWM workspaces, Quick Launch, window switcher, media and an audio visualizer
- **Center**: GitHub, to-do list, clock, weather, Pomodoro and Claude usage
- **Right**: memory, CPU, GPU, network traffic, drives, wallpapers, volume, notes, launchpad, Bluetooth, notifications, control center, a settings panel and an Orbit power menu

The CPU, memory, GPU and Claude readouts are bold and turn green, yellow, orange or red as use rises. [`windows/yasb3/README.md`](windows/yasb3/README.md) has the install steps, the addons used, what changed from YASB 2 and how to update the widgets after a YASB update.

The YASB 2 configs in [`windows/yasb/`](windows/yasb/) are kept for reference and no longer maintained.

</details>

<details>
<summary><strong>Modular Terminal Configuration</strong></summary>

WezTerm uses a split-module architecture for maintainability:

```
wezterm/
├── wezterm.lua      # Main entry, platform detection, domain configuration
├── keys.lua         # Complete keybinding setup
├── fonts.lua        # Font configuration
├── decoration.lua   # Visual styling and tab formatting
└── work.lua         # Optional work-specific overrides (not tracked)
```

This separation allows easy customization of specific aspects without touching unrelated configuration.

</details>

<details>
<summary><strong>Dual Monitor Workspace Layout</strong></summary>

Workspaces are distributed across two monitors:

**Primary Monitor (0)**: Entertainment and gaming
- Workspace 1: Gaming
- Workspace 8: Tools
- Workspace 9: TV/Movies

**Secondary Monitor (1)**: Productivity and development
- Workspace 2: Web browsing
- Workspace 3: Code editor
- Workspace 4: Hacking/Security tools
- Workspace 5: Messaging (Discord, etc.)
- Workspace 6: Multimedia (Spotify)
- Workspace 7: Streaming/Broadcasting

</details>

<details>
<summary><strong>Window Rules for Games</strong></summary>

Both window managers have rules for gaming applications:

**Floating Windows**: Game launchers and clients
- League Client, Riot Client
- Epic Games Launcher
- Steam client
- Game library interfaces

**Ignored Windows**: Fullscreen games
- League of Legends (in-game)
- Fortnite (in-game)
- Minecraft
- Unity/Unreal Engine games
- SDL-based applications

This keeps the window manager away from fullscreen games while launchers stay reachable.

</details>

<details>
<summary><h2>PowerShell Profile Features</h2></summary>

The PowerShell profile (`windows/pwsh/Microsoft.PowerShell_profile.ps1`) starts up in this order:

1. **Path Management**: Scoop and WindowsApps come first on the path
2. **Conditional Module Loading**: imports the modules that are installed (Chocolatey, gsudoModule, Terminal-Icons, posh-git)
3. **Prompt**: oh-my-posh with the Catppuccin Mocha theme
4. **Smart Navigation**: zoxide, with `cd` and `cdi` aliases
5. **Banner**: the CHRON0'S-R1G ASCII banner and fastfetch system info

### Key Aliases and Functions

- `cd` → Smart directory jump via zoxide
- `cdi` → Interactive directory search
- `deact` → Virtual environment deactivation with profile reload
- `eza` → File listing with icons
- `wal` → pywal colour schemes

</details>

<details>
<summary><h2>WezTerm Keybinding Philosophy</h2></summary>

Custom keybindings designed to minimize conflicts with PowerShell and other applications:

**Tab Management**
- `Ctrl+1-5`: Direct tab switching
- `Ctrl+Tab` / `Ctrl+Shift+Tab`: Navigate tabs sequentially
- `Ctrl+W`: Close current tab

**Pane Management**
- `Ctrl+Shift+Alt+H`: Split pane horizontally
- `Ctrl+Shift+Alt+X`: Close current pane
- `Ctrl+Z`: Toggle pane zoom

**Terminal Features**
- `Ctrl+F`: Search in scrollback
- `Ctrl+K`: Clear scrollback
- `Ctrl+Alt+O`: Toggle opacity (1.0 ↔ 0.5)
- `Ctrl+Up/Down`: Navigate between prompts (VSCode-style)

**Disabled Keybindings**
- `Shift+Ctrl+Left/Right`: Preserved for PowerShell word navigation

</details>

<details>
<summary><h2>Configuration Locations</h2></summary>

Where each config goes on Windows:

```
C:\Users\USER\
├── .config\
│   ├── fastfetch\config.jsonc
│   ├── komorebi\komorebi.json
│   └── yasb\                      # from windows/yasb3
│       ├── config.yaml
│       ├── themes\                # chrono.qml, darknet.qml
│       ├── layouts\               # rail-islands.qml
│       ├── common\                # shared drawing parts
│       └── widgets\
├── .glzr\glazewm\config.yaml
├── .wezterm.lua (symlinked to dotfiles)
├── scoop\apps\oh-my-posh\current\themes\
└── Documents\PowerShell\Microsoft.PowerShell_profile.ps1
```

</details>

### Reload Configurations

```powershell
# PowerShell profile
. $PROFILE

# WezTerm (in terminal)
Ctrl+R

# GlazeWM
Alt+Shift+R

# YASB (needed after adding a file; saved edits reload on their own)
yasbc reload
```

### Query Window Manager State

```powershell
# GlazeWM window information
glazewm.exe command "query windows"

# komorebi window information
komorebic query windows
```

### Verify Tool Installation

```powershell
# Check essential tools
Get-Command oh-my-posh, fastfetch, zoxide, eza | Format-Table Name, Source

# Check loaded PowerShell modules
Get-Module
```

<details>
<summary><h2>Workspace Navigation</h2></summary>

### GlazeWM Shortcuts

**Focus Workspaces**: `Alt+1` through `Alt+9`, or click a workspace or scroll over it on the bar

**Move Windows**: `Alt+Shift+1` through `Alt+Shift+9` (moves and follows)

**Window States**
- `Alt+Shift+Space`: Toggle floating
- `Alt+Shift+T`: Toggle tiling
- `Alt+Shift+F`: Toggle fullscreen
- `Alt+Shift+Q`: Close window

**Window Movement**
- `Alt+H/J/K/L`: Move focus (Vim-style)
- `Alt+Shift+H/J/K/L`: Move window

**Resize Mode**: `Alt+Shift+R` (then use H/J/K/L or arrow keys)

</details>

<details>
<summary><h2>Integration Features</h2></summary>

### WSL Support

WezTerm includes configured WSL domains:
- `WSL:Ubuntu`: Ubuntu distribution
- `WSL:Kali`: Kali Linux distribution

To default to WSL on startup, uncomment in `wezterm.lua`:
```lua
config.default_domain = 'WSL:Kali'
```

### Wallpapers

YASB's Wallpapers widget shows a gallery of the folders set in `widgets\Wallpapers\Wallpapers.qml`, with their subfolders, and plays a split transition when you pick one.

[`windows/yasb3/wallpapers/`](windows/yasb3/wallpapers/) has the darknet wallpaper at 2560x1440, re-rendered from the Omarchy one, and `netscape_hq.py`, which generates it.

</details>

<details>
<summary><h2>Development Notes</h2></summary>

### Safe Module Loading Pattern

The PowerShell profile imports a module only when it's installed:

```powershell
foreach ($m in 'gsudoModule', 'Terminal-Icons', 'posh-git') {
    if (Get-Module -ListAvailable -Name $m) {
        Import-Module $m -ErrorAction SilentlyContinue
    }
}
```

This ensures the profile loads successfully even when modules are missing.

### zoxide Initialization

Custom initialization to support aliasing:

```powershell
Invoke-Expression (& { (zoxide init powershell --no-cmd | Out-String) })
Set-Alias -Name cd -Value __zoxide_z -Option AllScope -Scope Global -Force
Set-Alias -Name cdi -Value __zoxide_zi -Option AllScope -Scope Global -Force
```

### WezTerm Platform Detection

The configuration detects Windows 11 vs. other platforms:

```lua
local _, stdout, _ = wezterm.run_child_process({ "cmd.exe", "ver" })
local _, _, build, _ = stdout:match("Version ([0-9]+)%.([0-9]+)%.([0-9]+)%.([0-9]+)")
is_windows_11 = tonumber(build) >= 22000
```

This enables Windows 11-specific features like acrylic effects and modern window decorations.

</details>

<details>
<summary><h2>Troubleshooting</h2></summary>

### Window Manager Conflicts

GlazeWM and komorebi cannot run simultaneously:

```powershell
# Stop komorebi before starting GlazeWM
Get-Process komorebi -ErrorAction SilentlyContinue | Stop-Process
glazewm.exe start
```

### Terminal Icons Missing

Verify Nerd Font installation and tool availability:

```powershell
Get-Command oh-my-posh, fastfetch | Format-Table Name, Source
```

Font used: **CaskaydiaMono Nerd Font** at 18pt

### zoxide Not Working

Check if zoxide is in PATH and properly initialized:

```powershell
Get-Command zoxide
zoxide query --list  # Should show tracked directories
```

### YASB Status Bar Issues

1. Read `%USERPROFILE%\.config\yasb\yasb.log`, or follow it with `yasbc log`. A QML error names the file it's in.
2. After adding a file, run `yasbc reload`. A new file logs `File name case mismatch` until YASB restarts.
3. If a widget turns back to YASB's stock look after an update, run `windows\yasb3\update-widgets.ps1`.
4. The workspaces widget needs GlazeWM running: `Get-Process glazewm`

</details>

## Omarchy (Linux)

The [`omarchy/`](omarchy/) folder holds a hacker-console setup for [Omarchy](https://omarchy.org/) (Arch + Hyprland + Quickshell), tested on Omarchy 4.6.1.

![darknet wallpaper](omarchy/themes/darknet/backgrounds/1-netscape.jpg)

<details>
<summary><strong>What's included</strong></summary>

- **darknet theme**: purple `#b14bff` accent, phosphor-green text, purple-black background, purple Yaru icons and the netscape wallpaper
- **Custom top bar**: console layout with hex workspace labels, a `user@host` prompt showing the focused window, CPU/MEM/NET sparklines, a VPN status indicator and a centered clock, world clock and weather
- **Bar shapes**: a frosted-glass plate behind the bar (`cyber`, `pill`, `tab` or `flat`)
- **See-through terminals**: foot, kitty, ghostty and alacritty at 0.6 opacity
- **Hyprland tweaks**: rounded window corners and blur under the bar plate
- **Screensaver**: hides the bar so the screensaver covers the whole screen

</details>

<details>
<summary><strong>Quick start</strong></summary>

```bash
cd omarchy
cp -r themes/darknet ~/.config/omarchy/themes/
cp -r plugins/* ~/.config/omarchy/plugins/
cp -r darknet-bar ~/.config/omarchy/
ln -sf ~/.config/omarchy/darknet-bar/darknet-bar ~/.local/bin/darknet-bar
darknet-bar snapshot          # save your current bar first

# Back up first: these replace your own files
cp shell.json shell.toml ~/.config/omarchy/
cp hypr/looknfeel.lua hypr/hyprland.lua ~/.config/hypr/

omarchy theme set darknet
omarchy restart shell
```

Switch layouts and shapes afterwards with `darknet-bar console top` (`console`, `zephyr` or `original`) and `darknet-bar shape cyber` (`cyber`, `pill`, `tab` or `flat`).

See [`omarchy/README.md`](omarchy/README.md) for the full install, including the `shell.json`, `shell.toml` and Hyprland files, plus notes on third-party plugins and the lock screen.

</details>

<details>
<summary><h2>Version Control</h2></summary>

This repository uses conventional commits for clear history:

```powershell
# Feature addition
git commit -m "feat(glazewm): add gaming window ignore rules"

# Configuration update
git commit -m "config(yasb): update system monitor layout"

# Breaking change
git commit -m "feat(wezterm)!: restructure keybindings

BREAKING CHANGE: Ctrl+Shift arrow keys now reserved for pane navigation"
```

</details>

---

## License

Personal dotfiles configuration - use and modify as needed.

## Additional Resources

For detailed architecture information and development guidance, see `chronoblaze` on discord.
