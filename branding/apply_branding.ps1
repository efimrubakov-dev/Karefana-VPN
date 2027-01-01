param([string]$ProjectPath)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path $ProjectPath).Path
$brand = Join-Path $PSScriptRoot "assets"
function Edit([string]$rel,[scriptblock]$fn) {
  $p = Join-Path $root $rel
  if (!(Test-Path $p)) { throw "Required upstream file missing: $rel" }
  $old = Get-Content -LiteralPath $p -Raw -Encoding UTF8
  $new = & $fn $old
  if ($new -ne $old) { Set-Content -LiteralPath $p -Value $new -Encoding UTF8 -NoNewline }
}
New-Item -ItemType Directory -Force -Path (Join-Path $root "assets/images"),(Join-Path $root "windows/runner/resources") | Out-Null
Copy-Item (Join-Path $brand "karefana_logo.png") (Join-Path $root "assets/images/karefana_logo.png") -Force
Copy-Item (Join-Path $brand "karefana_app.ico") (Join-Path $root "windows/runner/resources/app_icon.ico") -Force
Edit "pubspec.yaml" { param($s) if ($s -notmatch 'assets/images/karefana_logo\.png') { $s -replace '(?m)^  assets:\r?\n', "  assets:`r`n    - assets/images/karefana_logo.png`r`n" } else {$s} }
Edit "windows/CMakeLists.txt" { param($s) $s.Replace('set(BINARY_NAME "Hiddify")','set(BINARY_NAME "KarefanaVPN")') }
Edit "windows/runner/Runner.rc" { param($s) $s.Replace('"Hiddify" "`0"','"Карефана VPN" "`0"').Replace('"hiddify" "`0"','"karefana-vpn" "`0"').Replace('IDI_APP_ICON ICON "resources\\app_icon.ico"','IDI_APP_ICON ICON "resources\\app_icon.ico"') }
Edit "windows/runner/main.cpp" { param($s) $s.Replace('L"HiddifyMutex"','L"KarefanaVPNMutex"') }
Edit "lib/core/theme/app_theme.dart" { param($s) $s.Replace('0xFF293CA0','0xFF08AFC8') }
Edit "lib/features/home/widget/home_page.dart" { param($s) $s.Replace('Assets.images.logo.svg(width: 24, height: 24)',"Image.asset('assets/images/karefana_logo.png', width: 24, height: 24, fit: BoxFit.contain)") }
Edit "lib/features/about/widget/about_page.dart" { param($s) $s.Replace('Assets.images.logo.svg(width: 64, height: 64)',"Image.asset('assets/images/karefana_logo.png', width: 64, height: 64, fit: BoxFit.contain)") }
$td = Join-Path $root "assets/translations"
if (Test-Path $td) { Get-ChildItem $td -Filter "*.i18n.json" | ForEach-Object { $p=$_.FullName; $s=Get-Content $p -Raw -Encoding UTF8; $n=[regex]::Replace($s,'("appTitle"\s*:\s*")Hiddify(")', '$1Карефана VPN$2'); if($n -ne $s){Set-Content $p $n -Encoding UTF8 -NoNewline} } }
Write-Host "Karefana branding applied"
