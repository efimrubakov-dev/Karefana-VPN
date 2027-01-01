param([Parameter(Mandatory=$true)][string]$ProjectPath)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path $ProjectPath).Path
function Edit([string]$rel,[scriptblock]$fn) {
  $p = Join-Path $root $rel
  if (!(Test-Path $p)) { throw "Required upstream file missing: $rel" }
  $old = Get-Content -LiteralPath $p -Raw -Encoding UTF8
  $new = & $fn $old
  if ($new -ne $old) { Set-Content -LiteralPath $p -Value $new -Encoding UTF8 -NoNewline }
}
# Change the Windows executable and its displayed product metadata.
Edit "windows/CMakeLists.txt" { param($s) $s.Replace('set(BINARY_NAME "Hiddify")','set(BINARY_NAME "KarefanaVPN")') }
Edit "windows/runner/Runner.rc" { param($s)
  $s.Replace('"CompanyName", "Hiddify"','"CompanyName", "Karefana VPN"').
     Replace('"FileDescription", "Hiddify"','"FileDescription", "Карефана VPN"').
     Replace('"InternalName", "hiddify"','"InternalName", "KarefanaVPN"').
     Replace('"OriginalFilename", "Hiddify.exe"','"OriginalFilename", "KarefanaVPN.exe"').
     Replace('"ProductName", "hiddify"','"ProductName", "Karefana VPN"')
}
Edit "windows/runner/main.cpp" { param($s) $s.Replace('L"HiddifyMutex"','L"KarefanaVPNMutex"') }
# Replace the visible app title in translation files without changing translation structure.
$td = Join-Path $root "assets/translations"
if (Test-Path $td) {
  Get-ChildItem $td -Filter "*.i18n.json" -Recurse | ForEach-Object {
    $p=$_.FullName; $s=Get-Content $p -Raw -Encoding UTF8
    $n=[regex]::Replace($s,'("appTitle"\s*:\s*")Hiddify(")', '$1Карефана VPN$2')
    if($n -ne $s){Set-Content $p $n -Encoding UTF8 -NoNewline}
  }
}
Write-Host "Karefana Windows product branding applied. Custom logo/icon assets are pending integration."
