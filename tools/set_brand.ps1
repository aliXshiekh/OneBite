<#
.SYNOPSIS
  One-click switch between product brands: niwala (default) or onebite (old).
  .\tools\set_brand.ps1 onebite
  .\tools\set_brand.ps1 niwala
#>
param([Parameter(Mandatory)][ValidateSet('niwala', 'onebite')][string]$Brand)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

(Get-Content lib\core\brand\app_brand.dart -Raw) -replace 'preset = BrandPreset\.\w+;', "preset = BrandPreset.$Brand;" |
  Set-Content lib\core\brand\app_brand.dart -Encoding utf8
$label = if ($Brand -eq 'niwala') { 'Niwala' } else { 'OneBite' }
(Get-Content android\app\build.gradle.kts -Raw) -replace '\?: "(Niwala|OneBite)"', "?: `"$label`"" |
  Set-Content android\app\build.gradle.kts -Encoding utf8

$bg = if ($Brand -eq 'niwala') { '#E4572E' } else { '#0D9488' }
(Get-Content pubspec.yaml -Raw) -replace 'adaptive_icon_background: "#\w+"', "adaptive_icon_background: `"$bg`"" | Set-Content pubspec.yaml -Encoding utf8

if ($Brand -eq 'onebite') {
  python tools\make_logo.py --onebite
} else {
  python tools\make_logo.py
}
python toolsmake_splash.py
dart run flutter_launcher_icons
dart run flutter_native_splash:create
Write-Host "Brand is now $label. Rebuild the app."
