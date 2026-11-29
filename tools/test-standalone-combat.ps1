param([string] $UZDoom)
$ErrorActionPreference = 'Stop'
# Copyright (C) 2026 Vasily Nishchiret
# SPDX-License-Identifier: GPL-3.0-or-later
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$package = Join-Path $root 'build/standalone/HEXEN-ARPG-Standalone.ipk3'
if (-not (Test-Path -LiteralPath $package -PathType Leaf)) { throw 'Build standalone first.' }
if (-not $UZDoom) {
    $command = Get-Command uzdoom.exe -ErrorAction SilentlyContinue
    $candidates = @(
        $(if ($command) { $command.Source }),
        (Join-Path $root 'UZDoom/uzdoom.exe'),
        (Join-Path $root '../UZDoom/uzdoom.exe'),
        (Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'UZDoom/uzdoom.exe'),
        'C:\Games\UZDoom\uzdoom.exe'
    )
    $UZDoom = $candidates | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
}
if (-not $UZDoom -or -not (Test-Path -LiteralPath $UZDoom -PathType Leaf)) {
    throw 'UZDoom not found. Pass -UZDoom <path> to run the combat smoke test.'
}
$work = Join-Path $env:TEMP 'hexen-arpg-standalone-combat-smoke'
New-Item -ItemType Directory -Force -Path $work | Out-Null
$overlay = Join-Path $work 'combat-smoke.pk3'
if (Test-Path -LiteralPath $overlay) { Remove-Item -LiteralPath $overlay -Force }
$zip = [IO.Compression.ZipFile]::Open($overlay, [IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($pair in @(
        @('zscript.txt', (Join-Path $PSScriptRoot 'standalone-progression-smoke.zs')),
        @('MAPINFO', $null)
    )) {
        $entry = $zip.CreateEntry($pair[0])
        $stream = $entry.Open()
        try {
            $bytes = if ($pair[1]) { [IO.File]::ReadAllBytes($pair[1]) }
                     else { [Text.Encoding]::UTF8.GetBytes('GameInfo { AddEventHandlers = "ARPGStandaloneCombatSmoke" }') }
            $stream.Write($bytes, 0, $bytes.Length)
        } finally { $stream.Dispose() }
    }
} finally { $zip.Dispose() }
$stdout = Join-Path $work 'stdout.log'
$stderr = Join-Path $work 'stderr.log'
$arguments = @('-noautoload','-iwad',('"' + $package + '"'),'-file',('"' + $overlay + '"'),
    '-config',('"' + (Join-Path $work 'uzdoom.ini') + '"'),'-savedir',('"' + (Join-Path $work 'saves') + '"'),
    '+developer','1','+map','MAP01')
$process = Start-Process -FilePath $UZDoom -ArgumentList $arguments -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru
try {
    for ($i = 0; $i -lt 15; $i++) {
        Start-Sleep -Seconds 1
        if ((Test-Path -LiteralPath $stdout) -and ((Get-Content -LiteralPath $stdout -Raw) -match 'COMBAT_SMOKE_(PASS|FAIL)')) { break }
        if ($process.HasExited) { break }
    }
} finally {
    if (-not $process.HasExited) { Stop-Process -Id $process.Id -Force }
}
$log = if (Test-Path -LiteralPath $stdout) { Get-Content -LiteralPath $stdout -Raw } else { '' }
if ($log -match 'COMBAT_SMOKE_FAIL[^\r\n]*') { throw $Matches[0] }
if ($log -match 'COMBAT_SMOKE_PASS[^\r\n]*') { Write-Output $Matches[0]; exit 0 }
$errorText = if (Test-Path -LiteralPath $stderr) { Get-Content -LiteralPath $stderr -Raw } else { '' }
throw "No combat smoke result. See $stdout and $stderr. $($log.Substring([Math]::Max(0, $log.Length - 1500))) $errorText"
