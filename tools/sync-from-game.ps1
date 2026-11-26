# Kopiuje aktualne pliki moda z folderu gry do repozytorium (mod jest rozwijany bezpośrednio w grze).
# Użycie: powershell -File tools\sync-from-game.ps1 [-Game "<folder gry>"]
param(
  [string]$Game = "C:\Program Files (x86)\GOG Galaxy\Games\Cyberpunk 2077"
)
$repo = Split-Path -Parent $PSScriptRoot
$scripts = Join-Path $repo "r6\scripts\Kalibracja"
if (Test-Path $scripts) { Remove-Item -Recurse -Force $scripts -Confirm:$false }
New-Item -ItemType Directory -Force (Join-Path $repo "r6\scripts") | Out-Null
Copy-Item -Recurse -Force (Join-Path $Game "r6\scripts\Kalibracja") (Join-Path $repo "r6\scripts\")
$cet = "bin\x64\plugins\cyber_engine_tweaks\mods\KalibracjaDebug"
New-Item -ItemType Directory -Force (Join-Path $repo $cet) | Out-Null
Copy-Item -Force (Join-Path $Game "$cet\init.lua") (Join-Path $repo "$cet\")
Write-Host "Skopiowano pliki moda z $Game"
