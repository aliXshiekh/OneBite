<#
.SYNOPSIS
  Builds a dedicated (white-label) Android app for one restaurant.

.EXAMPLE
  .\tools\build_client.ps1 -Code KFC123 -Name "KFC Sahiwal" -AppId com.kfcsahiwal.app -Logo C:\logos\kfc.png

  -Code   restaurant code created in the admin panel
  -Name   app name shown under the icon
  -AppId  unique Android package id (cannot change after publishing)
  -Logo   square PNG, at least 512x512 (optional; keeps default icon if omitted)
  -Apk    build an APK instead of a Play Store bundle
#>
param(
  [Parameter(Mandatory)][string]$Code,
  [Parameter(Mandatory)][string]$Name,
  [Parameter(Mandatory)][ValidatePattern('^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$')][string]$AppId,
  [string]$Logo,
  [string]$Project = 'returant-app-008',
  [switch]$Apk
)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$gs = 'android\app\google-services.json'
$backup = "$gs.bak"
Copy-Item $gs $backup -Force

try {
  # 1. Register this package in Firebase and fetch its config
  Write-Host '1/4 Registering the app in Firebase...'
  $apps = firebase apps:list ANDROID --project $Project --json | ConvertFrom-Json
  $existing = $apps.result | Where-Object { $_.namespace -eq $AppId }
  if (-not $existing) {
    firebase apps:create ANDROID $Name --package-name $AppId --project $Project | Out-Null
    $apps = firebase apps:list ANDROID --project $Project --json | ConvertFrom-Json
    $existing = $apps.result | Where-Object { $_.namespace -eq $AppId }
  }
  firebase apps:sdkconfig ANDROID $existing.appId --project $Project --out $gs | Out-Null

  # 2. Icon
  if ($Logo) {
    Write-Host '2/4 Creating launcher icons...'
    @"
flutter_launcher_icons:
  android: true
  ios: false
  image_path: "$($Logo -replace '\','/')"
  adaptive_icon_background: "#FFFFFF"
  adaptive_icon_foreground: "$($Logo -replace '\','/')"
"@ | Set-Content -Encoding utf8 'tools\.icons.yaml'
    dart run flutter_launcher_icons -f tools\.icons.yaml
  }

  # 3. Build
  Write-Host '3/4 Building...'
  $env:APP_ID = $AppId
  $env:APP_NAME = $Name
  $kind = if ($Apk) { 'apk' } else { 'appbundle' }
  flutter build $kind --release --dart-define="RESTAURANT_CODE=$Code"

  Write-Host '4/4 Done. Output is in build\app\outputs\'
}
finally {
  Move-Item $backup $gs -Force
  Remove-Item Env:APP_ID, Env:APP_NAME -ErrorAction SilentlyContinue
  Remove-Item 'tools\.icons.yaml' -ErrorAction SilentlyContinue
  if ($Logo) { git checkout -- android/app/src/main/res 2>$null }
}
