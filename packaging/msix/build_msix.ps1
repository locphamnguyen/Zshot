# SPDX-License-Identifier: GPL-3.0-or-later
# Build the Microsoft Store package of Zshot (MSIX, x64, runFullTrust).
#
#   powershell -File packaging\msix\build_msix.ps1 -StageDir <stage> -OutDir <out> -ToolsDir <dir>
#
# -StageDir  files laid out by stage_mingw.sh (bin\zshot.exe ...)
# -ToolsDir  folder holding makeappx.exe and makepri.exe (Windows SDK, or the
#            NuGet package Microsoft.Windows.SDK.BuildTools, bin\<ver>\x64)
# -Version   a.b.c; default: FLAMESHOT_VERSION of CMakeLists.txt. The package
#            version is a.b.c.0 (the Store needs the last field to be 0)
# -TestPfx / -TestCertThumbprint
#            optional: also write a copy signed with this test certificate
#            (a .pfx file, or a certificate in Cert:\CurrentUser\My),
#            for installing and running WACK on this machine. The Store copy
#            (.msix and .msixupload) stays unsigned: the Store signs it.
#
# Identity comes from store-identity.json (Partner Center > Product identity).
param(
    [Parameter(Mandatory = $true)][string]$StageDir,
    [Parameter(Mandatory = $true)][string]$OutDir,
    [Parameter(Mandatory = $true)][string]$ToolsDir,
    [string]$Version,
    [string]$TestPfx,
    [string]$TestPfxPassword,
    [string]$TestCertThumbprint,
    [string]$Python = "python"
)
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Resolve-Path "$here\..\.."

if (-not $Version) {
    $m = Select-String -Path "$root\CMakeLists.txt" -Pattern 'set\(FLAMESHOT_VERSION ([0-9]+\.[0-9]+\.[0-9]+)\)'
    $Version = $m.Matches[0].Groups[1].Value
}
if ($Version -notmatch '^[0-9]+\.[0-9]+\.[0-9]+$') { throw "Version must be a.b.c, got '$Version'" }
$pkgVersion = "$Version.0"

$id = Get-Content -Raw -Encoding UTF8 "$here\store-identity.json" | ConvertFrom-Json
if ($id.Name -like "PLACEHOLDER*") {
    Write-Warning "store-identity.json still holds placeholders: this package is for local tests only, not for the Store."
}

function Escape-Xml([string]$s) { [System.Security.SecurityElement]::Escape($s) }

$manifest = Get-Content -Raw -Encoding UTF8 "$here\AppxManifest.xml.in"
$manifest = $manifest.Replace("@NAME@", (Escape-Xml $id.Name)).
    Replace("@PUBLISHER@", (Escape-Xml $id.Publisher)).
    Replace("@PUBLISHER_DISPLAY_NAME@", (Escape-Xml $id.PublisherDisplayName)).
    Replace("@DISPLAY_NAME@", (Escape-Xml $id.DisplayName)).
    Replace("@VERSION@", $pkgVersion)

# Package layout: a copy of the stage plus manifest, assets and resources.pri
$work = Join-Path $OutDir "msix-layout"
if (Test-Path $work) { Remove-Item -Recurse -Force $work }
New-Item -ItemType Directory -Force $work | Out-Null
Copy-Item -Recurse "$StageDir\*" $work
[System.IO.File]::WriteAllText("$work\AppxManifest.xml", $manifest, (New-Object System.Text.UTF8Encoding $false))
& $Python "$here\make_assets.py" "$root\data\img\app\zshot-1024.png" "$work\Assets"
if ($LASTEXITCODE) { throw "make_assets.py failed" }

$makepri = Join-Path $ToolsDir "makepri.exe"
$makeappx = Join-Path $ToolsDir "makeappx.exe"
$priconfig = Join-Path $OutDir "priconfig.xml"
& $makepri createconfig /cf $priconfig /dq en-US /pv 10.0.0 /o | Out-Null
if ($LASTEXITCODE) { throw "makepri createconfig failed" }
& $makepri new /pr $work /cf $priconfig /mn "$work\AppxManifest.xml" /of "$work\resources.pri" /o | Out-Null
if ($LASTEXITCODE) { throw "makepri new failed" }

$base = "Zshot_${pkgVersion}_x64"
$msix = Join-Path $OutDir "$base.msix"
& $makeappx pack /d $work /p $msix /o | Out-Null
if ($LASTEXITCODE) { throw "makeappx pack failed" }

# .msixupload = zip holding the .msix (what Partner Center takes)
$upload = Join-Path $OutDir "$base.msixupload"
$zip = "$upload.zip"
Remove-Item $zip, $upload -ErrorAction SilentlyContinue
Compress-Archive -Path $msix -DestinationPath $zip
Move-Item $zip $upload
Write-Host "Store package: $msix"
Write-Host "Store upload : $upload"

if ($TestPfx -or $TestCertThumbprint) {
    # signtool of the same SDK as makeappx: an older one may not know MSIX
    $signtool = Join-Path $ToolsDir "signtool.exe"
    $test = Join-Path $OutDir "$base.test-signed.msix"
    Copy-Item $msix $test -Force
    if ($TestCertThumbprint) {
        $signArgs = @("sign", "/fd", "SHA256", "/s", "My", "/sha1", $TestCertThumbprint)
    } else {
        $signArgs = @("sign", "/fd", "SHA256", "/f", $TestPfx)
        if ($TestPfxPassword) { $signArgs += @("/p", $TestPfxPassword) }
    }
    & $signtool @signArgs $test | Out-Null
    if ($LASTEXITCODE) { throw "signtool failed" }
    Write-Host "Test copy    : $test (test certificate, NOT for the Store)"
}
