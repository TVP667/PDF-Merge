<#
  P-MERGE installer (started by install.cmd, one folder up).

  - installs P-MERGE.ps1 (next to install.cmd) in %LOCALAPPDATA%\Programs\P-MERGE,
    replacing the version already there (kept as P-MERGE.backup-<version>.ps1);
  - keeps the settings, presets and window layout already installed;
  - closes an open P-MERGE panel first (final documents being created keep going);
  - nothing needs administrator rights and nothing asks for a confirmation: everything is
    written in your own user folders (like the previous self-installation of P-MERGE).
  - creates the "P-MERGE" icon on the desktop and in the Start menu;
  - opens P-MERGE.

  Options:  -NoLaunch   install only, do not open P-MERGE
#>
param([switch]$NoLaunch)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2

function Write-Step([string]$Text) { Write-Host ('   >  ' + $Text) -ForegroundColor Gray }
function Write-Done([string]$Text) { Write-Host ('   OK ' + $Text) -ForegroundColor Green }
function Write-Note([string]$Text) { Write-Host ('   !  ' + $Text) -ForegroundColor Yellow }

function Get-PMergeVersion([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    try {
        $text = [System.IO.File]::ReadAllText($Path)
        $m = [regex]::Match($text, '(?m)^\$script:Version\s*=\s*''([0-9]+(\.[0-9]+)+)''')
        if ($m.Success) { return $m.Groups[1].Value }
    } catch { }
    return $null
}

function Set-Shortcut([string]$LinkPath, [string]$Script, [string]$Icon, [string]$Version) {
    # Same shortcut as the one P-MERGE makes itself (it then leaves it as it is)
    $ps51 = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $shell = New-Object -ComObject WScript.Shell
    $lnk = $shell.CreateShortcut($LinkPath)
    $lnk.TargetPath = $ps51
    $lnk.Arguments = '-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "{0}"' -f $Script
    $lnk.WorkingDirectory = (Split-Path -Parent $Script)
    $lnk.IconLocation = '{0},0' -f $Icon
    $lnk.Description = ('P-MERGE {0} ' -f $Version) + [char]0x2014 + ' merge, review and comment PDF folders'
    $lnk.WindowStyle = 7
    $lnk.Save()
}

$code = 0
try {
    Write-Host ''
    Write-Host '   P-MERGE ULTIMATE  -  installation' -ForegroundColor White
    Write-Host '   ---------------------------------' -ForegroundColor DarkGray

    $pkg = Split-Path -Parent $PSScriptRoot
    $src = Join-Path $pkg 'P-MERGE.ps1'
    $icoSrc = Join-Path $PSScriptRoot 'P-MERGE.ico'
    $ps51 = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw ('P-MERGE.ps1 not found in {0}. Unzip the whole archive first, then run install again.' -f $pkg) }
    if (-not (Test-Path -LiteralPath $ps51 -PathType Leaf)) { throw 'Windows PowerShell 5.1 is required (powershell.exe not found).' }

    # 1. files of the zip: no "downloaded from the internet" block
    Get-ChildItem -LiteralPath $pkg -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { try { Unblock-File -LiteralPath $_.FullName -ErrorAction Stop } catch { } }
    $new = Get-PMergeVersion $src
    if (-not $new) { throw 'P-MERGE.ps1 of this folder is not a P-MERGE script (no version found).' }
    $head = New-Object byte[] 3
    $fs = [System.IO.File]::OpenRead($src)
    try { [void]$fs.Read($head, 0, 3) } finally { $fs.Dispose() }
    if (-not ($head[0] -eq 0xEF -and $head[1] -eq 0xBB -and $head[2] -eq 0xBF)) { Write-Note 'P-MERGE.ps1 has lost its UTF-8 signature (BOM): take it again from the original zip.' }

    $dir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Programs\P-MERGE'
    $target = Join-Path $dir 'P-MERGE.ps1'
    $old = Get-PMergeVersion $target
    if ($old) { Write-Step ('Installed: P-MERGE {0}  ->  new: P-MERGE {1}' -f $old, $new) }
    else { Write-Step ('New installation of P-MERGE {0}' -f $new) }

    # 2. an open P-MERGE panel (its window title starts with "P-MERGE") is closed, as if its
    #    close button was clicked. Background processes creating final documents have no
    #    window: they are left alone and finish normally.
    $open = @(Get-Process -Name 'powershell', 'pwsh' -ErrorAction SilentlyContinue | Where-Object {
        $_.Id -ne $PID -and [string]$_.MainWindowTitle -like 'P-MERGE*'
    })
    if ($open.Length -gt 0) {
        Write-Step 'Closing the open P-MERGE window...'
        foreach ($p in $open) { try { [void]$p.CloseMainWindow() } catch { } }
        $until = (Get-Date).AddSeconds(10)
        do {
            Start-Sleep -Milliseconds 300
            $left = @($open | Where-Object { $null -ne (Get-Process -Id $_.Id -ErrorAction SilentlyContinue) })
        } while ($left.Length -gt 0 -and (Get-Date) -lt $until)
        if ($left.Length -gt 0) { Write-Note 'A P-MERGE window is still open (a run in progress?). Close it when it is done: the new version is installed anyway.' }
        else { Write-Done 'P-MERGE window closed' }
    }

    # 3. backup of the installed version, then the new one
    [void][System.IO.Directory]::CreateDirectory($dir)
    if (Test-Path -LiteralPath $target -PathType Leaf) {
        $tag = 'old'
        if ($old) { $tag = $old }
        $bk = Join-Path $dir ('P-MERGE.backup-{0}.ps1' -f $tag)
        if (Test-Path -LiteralPath $bk) { $bk = Join-Path $dir ('P-MERGE.backup-{0}-{1}.ps1' -f $tag, (Get-Date -Format 'yyyyMMdd-HHmmss')) }
        Copy-Item -LiteralPath $target -Destination $bk -Force
        Write-Done ('Previous version kept: {0}' -f (Split-Path -Leaf $bk))
    }
    Copy-Item -LiteralPath $src -Destination $target -Force
    try { Unblock-File -LiteralPath $target -ErrorAction Stop } catch { }
    if ((Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash) { throw 'The copy of P-MERGE.ps1 is not identical to the original (disk full, antivirus?).' }
    Write-Done ('P-MERGE {0} installed in {1}' -f $new, $dir)
    # settings found next to install.cmd (if any) come along, never over the installed ones
    foreach ($n in @('P-MERGE.config.json', 'P-MERGE.layout.json', 'P-MERGE.presets.json')) {
        $s = Join-Path $pkg $n
        $d = Join-Path $dir $n
        if ((Test-Path -LiteralPath $s -PathType Leaf) -and -not (Test-Path -LiteralPath $d -PathType Leaf)) { Copy-Item -LiteralPath $s -Destination $d }
    }
    if (Test-Path -LiteralPath (Join-Path $dir 'P-MERGE.config.json') -PathType Leaf) { Write-Done 'Your settings, presets and layout are kept' }

    # 4. icon file of this version (the name P-MERGE itself expects), older ones removed
    $ico = Join-Path $dir ('P-MERGE-{0}.ico' -f $new)
    if (Test-Path -LiteralPath $icoSrc -PathType Leaf) { Copy-Item -LiteralPath $icoSrc -Destination $ico -Force }
    Get-ChildItem -LiteralPath $dir -Filter 'P-MERGE*.ico' -File -ErrorAction SilentlyContinue | Where-Object { $_.FullName -ine $ico } | ForEach-Object { try { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction Stop } catch { } }
    if (-not (Test-Path -LiteralPath $ico -PathType Leaf)) { $ico = $ps51 }

    # 5. "P-MERGE" icon on the desktop and in the Start menu
    $desk = [Environment]::GetFolderPath('Desktop')
    if ($desk) {
        Set-Shortcut -LinkPath (Join-Path $desk 'P-MERGE.lnk') -Script $target -Icon $ico -Version $new
        Write-Done 'Desktop icon "P-MERGE" created'
    }
    $progs = [Environment]::GetFolderPath('Programs')
    if ($progs) { try { Set-Shortcut -LinkPath (Join-Path $progs 'P-MERGE.lnk') -Script $target -Icon $ico -Version $new } catch { } }

    # 6. open P-MERGE (it also sets the "P-Merge" terminal command)
    if (-not $NoLaunch) {
        Start-Process -FilePath $ps51 -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "{0}"' -f $target) -WorkingDirectory $dir
        Write-Done ('P-MERGE {0} is opening...' -f $new)
    }
    Write-Host ''
    Write-Host '   Done. Next time: double-click the "P-MERGE" icon on your desktop.' -ForegroundColor White
    Write-Host ''
} catch {
    $code = 1
    Write-Host ''
    Write-Host ('   ERROR: ' + $_.Exception.Message) -ForegroundColor Red
    Write-Host '   Fix the problem above, then run install again (your settings are never touched).' -ForegroundColor Red
    Write-Host ''
}
exit $code
