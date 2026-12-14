# Windows 11 Dotfiles Configuration

A comprehensive Windows 11 desktop environment configuration featuring tiling window management, custom terminal setup, and integrated system monitoring.

## System Overview

This repository contains configuration files for a fully customized Windows 11 development and daily-use environment. The setup prioritizes keyboard-driven workflow, visual consistency, and seamless integration between components.

<details>
<summary><strong>Core Components</strong></summary>

### Window Management
- **GlazeWM**: Primary tiling window manager with 9 workspaces across dual monitors
- **komorebi**: Alternative tiling window manager (identical workspace configuration)
- **YASB**: Custom status bar with system monitoring, workspace indicators, and media controls
- **tacky-borders**: Visual window border effects
- **whkd**: Windows hotkey daemon for global keybindings

### Terminal Environment
- **WezTerm**: GPU-accelerated terminal emulator with modular Lua configuration
- **PowerShell 7**: Primary shell with extensive customization
- **oh-my-posh**: Cross-shell prompt theme engine (Catppuccin Mocha)
- **starship**: Alternative cross-shell prompt
- **fastfetch**: System information display with custom CHRON0'S-R1G branding

### Shell Enhancement Tools
- **zoxide**: Smart directory navigation (replaces cd)
- **eza**: Modern ls replacement with icons
- **Terminal-Icons**: File and folder icons in terminal
- **posh-git**: Git status integration in prompt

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

## Architecture Highlights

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

Workspaces are distributed across two monitors for optimal workflow:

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
<summary><strong>Intelligent Window Rules</strong></summary>

Both window managers implement sophisticated rules for gaming applications:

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

This prevents window manager interference with fullscreen games while keeping launchers accessible.

</details>

<details>
<summary><h2>PowerShell Profile Features</h2></summary>

The PowerShell profile (`windows/pwsh/Microsoft.PowerShell_profile.ps1`) implements a robust initialization sequence:

1. **Path Management**: Ensures Scoop and WindowsApps are prioritized
2. **Conditional Module Loading**: Safely imports available modules (Chocolatey, gsudoModule, Terminal-Icons, posh-git)
3. **Prompt Customization**: oh-my-posh with Catppuccin theme
4. **Smart Navigation**: zoxide integration with custom aliases
5. **Visual Feedback**: Custom CHRON0'S-R1G ASCII banner and fastfetch system info

### Key Aliases and Functions

- `cd` → Smart directory jump via zoxide
- `cdi` → Interactive directory search
- `deact` → Virtual environment deactivation with profile reload
- `eza` → Enhanced file listing with icons
- `wal` → pywal color scheme management

</details>

<details>
<summary><h2>YASB Status Bar</h2></summary>

The status bar is organized into three logical groupers:

**Left Section**
- Home menu with quick access links
- Recycle bin indicator
- Windows Update check
- Window manager controls

**Center Section**
- Notification widgets (OBS, GitHub, notes)
- Application launcher
- Clock with calendar popup
- Weather widget
- Wallpaper switcher

**Right Section**
- Active taskbar with window icons
- Media player controls
- System monitor (CPU, Memory, GPU, Disk)
- Bluetooth status
- Power menu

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

Standard configuration paths follow Windows conventions:

```
C:\Users\USER\
├── .config\
│   ├── fastfetch\config.jsonc
│   ├── komorebi\komorebi.json
│   └── yasb\
│       ├── config.yaml
│       └── styles.css
├── .glzr\glazewm\config.yaml
├── .wezterm.lua (symlinked to dotfiles)
├── scoop\apps\oh-my-posh\current\themes\
└── Documents\PowerShell\Microsoft.PowerShell_profile.ps1
```

</details>

## Quick Start Commands

### Reload Configurations

```powershell
# PowerShell profile
. $PROFILE

# WezTerm (in terminal)
Ctrl+R

# GlazeWM
Alt+Shift+R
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

**Focus Workspaces**: `Alt+1` through `Alt+9`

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

### Wallpaper Management

The YASB wallpaper widget integrates with pywal for automatic color scheme generation:

```yaml
run_after:
  - "wal -i '{image}'"
  - "pwsh -File C:\Users\USER\.config\yasb\inject-wal-colors.ps1"
```

Wallpapers are loaded from: `C:\Users\USER\Downloads\wALLpapers`

### OBS Integration

YASB includes live OBS recording status:
- Host: 192.168.2.38:4455
- Shows recording/paused/stopped state
- Blinking icon during recording
- Hidden when not recording

</details>

<details>
<summary><h2>Development Notes</h2></summary>

### Safe Module Loading Pattern

The PowerShell profile uses defensive programming for module imports:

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

1. Verify GlazeWM is running: `Get-Process glazewm`
2. Check config syntax: `C:\Users\USER\.config\yasb\config.yaml`
3. Review YASB logs (if available)
4. Restart via GlazeWM startup commands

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

<details>
<summary><h2>Security Notes</h2></summary>

**API Keys and Tokens**: Several configuration files contain hardcoded credentials:
- YASB weather API key
- OBS WebSocket password
- GitHub token (currently empty)

Consider using environment variables for sensitive data in production setups.

</details>

---

## License

Personal dotfiles configuration - use and modify as needed.

## Additional Resources

For detailed architecture information and development guidance, see `chronoblaze` on discord.

