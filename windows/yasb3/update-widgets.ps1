# Updates this port's copies of YASB's own widgets after a YASB update, and puts back their header.
#
# `yasbc addons update <Widget>` keeps a copy's settings and its other lines, but rewrites everything above the
# widget to `import Yasb.Widgets` and YASB's own comment. That drops QtQuick, QtQuick.Effects and the "../../common"
# Kit import, which the pills, rings, sparklines, bold readouts and visualizer gradient need, so YASB would skip
# those widgets. This keeps each copy's own header and takes the rest from yasbc.
#
#   .\update-widgets.ps1                                 # the live config folder
#   .\update-widgets.ps1 -ConfigDir <this repo's windows\yasb3>
param([string]$ConfigDir = "$env:USERPROFILE\.config\yasb")

$env:YASB_CONFIG_HOME = $ConfigDir    # yasbc works on this folder
foreach ($dir in Get-ChildItem (Join-Path $ConfigDir 'widgets') -Directory) {
    $name = $dir.Name
    $manifest = Join-Path $dir.FullName 'manifest.json'
    $qml = Join-Path $dir.FullName "$name.qml"
    if (-not (Test-Path $manifest) -or -not (Test-Path $qml)) { continue }
    # Only copies of YASB's own widgets: their id is the folder name. Addons are owner.name, own widgets have none.
    if ((Get-Content -Raw $manifest | ConvertFrom-Json).id -ne $name) { continue }

    $before = @(Get-Content $qml)
    $root = [array]::FindIndex($before, [Predicate[string]] { param($line) $line -match "^$name \{" })
    yasbc addons update $name
    if ($LASTEXITCODE -ne 0) { Write-Warning "${name}: yasbc addons update failed"; continue }

    $after = @(Get-Content $qml)
    $newRoot = [array]::FindIndex($after, [Predicate[string]] { param($line) $line -match "^$name \{" })
    if ($root -lt 1 -or $newRoot -lt 0) { Write-Warning "${name}: no '$name {' line, header left as yasbc wrote it"; continue }
    $header = $before[0..($root - 1)]
    if (($header -join "`n") -ne ($after[0..([Math]::Max(0, $newRoot - 1))] -join "`n")) {
        Set-Content -Encoding utf8NoBOM $qml ($header + $after[$newRoot..($after.Count - 1)])
        "${name}: put back its header"
    }
}
