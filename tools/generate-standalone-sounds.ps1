param([switch] $ForceRegenerate)
$ErrorActionPreference = 'Stop'
# Copyright (C) 2026 Vasily Nishchiret
# SPDX-License-Identifier: GPL-3.0-or-later

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$directory = Join-Path $root 'mod/assets/sounds'
New-Item -ItemType Directory -Force -Path $directory | Out-Null
$rate = 11025
$sounds = @(
    @{ name='axe_swing'; duration=0.18; start=900.0; end=180.0; noise=0.70; seed=101 },
    @{ name='enemy_attack'; duration=0.16; start=280.0; end=105.0; noise=0.35; seed=102 },
    @{ name='enemy_pain'; duration=0.22; start=350.0; end=220.0; noise=0.50; seed=103 },
    @{ name='enemy_death'; duration=0.42; start=240.0; end=60.0; noise=0.45; seed=104 }
)
foreach ($spec in $sounds) {
    $path = Join-Path $directory ('arpg_sfx_' + $spec.name + '.wav')
    if ((Test-Path -LiteralPath $path -PathType Leaf) -and -not $ForceRegenerate) {
        $existing = [IO.File]::ReadAllBytes($path)
        if ($existing.Length -lt 44 -or [Text.Encoding]::ASCII.GetString($existing, 0, 4) -ne 'RIFF' -or
            [Text.Encoding]::ASCII.GetString($existing, 8, 4) -ne 'WAVE' -or
            [BitConverter]::ToInt32($existing, 4) + 8 -ne $existing.Length) {
            throw "Invalid existing sound; review it and run -ForceRegenerate if appropriate: $path"
        }
        continue
    }
    $count = [int][Math]::Round($rate * $spec.duration)
    $dataSize = $count * 2
    $temporary = $path + '.tmp'
    $stream = [IO.File]::Open($temporary, [IO.FileMode]::Create, [IO.FileAccess]::Write)
    $writer = [IO.BinaryWriter]::new($stream)
    try {
        $writer.Write([Text.Encoding]::ASCII.GetBytes('RIFF'))
        $writer.Write([int](36 + $dataSize))
        $writer.Write([Text.Encoding]::ASCII.GetBytes('WAVEfmt '))
        $writer.Write([int]16)
        $writer.Write([int16]1)
        $writer.Write([int16]1)
        $writer.Write([int]$rate)
        $writer.Write([int]($rate * 2))
        $writer.Write([int16]2)
        $writer.Write([int16]16)
        $writer.Write([Text.Encoding]::ASCII.GetBytes('data'))
        $writer.Write([int]$dataSize)
        $random = [Random]::new($spec.seed)
        $phase = 0.0
        for ($i = 0; $i -lt $count; $i++) {
            $progress = $i / [double]$count
            $frequency = $spec.start + ($spec.end - $spec.start) * $progress
            $phase += 2.0 * [Math]::PI * $frequency / $rate
            $envelope = [Math]::Sin([Math]::PI * $progress) * [Math]::Pow(1.0 - $progress, 0.35)
            $noise = 2.0 * $random.NextDouble() - 1.0
            $wave = (1.0 - $spec.noise) * [Math]::Sin($phase) + $spec.noise * $noise
            $sample = [int][Math]::Round(12000.0 * $envelope * $wave)
            $writer.Write([int16][Math]::Max(-32768, [Math]::Min(32767, $sample)))
        }
    } finally { $writer.Dispose() }
    try { Copy-Item -LiteralPath $temporary -Destination $path -Force }
    finally { Remove-Item -LiteralPath $temporary -Force -ErrorAction SilentlyContinue }
}
Write-Output $directory
