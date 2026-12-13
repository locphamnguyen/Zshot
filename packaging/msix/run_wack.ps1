# SPDX-License-Identifier: GPL-3.0-or-later
# Run the Windows App Certification Kit on the test-signed Zshot MSIX.
# Needs an ELEVATED PowerShell (WACK refuses to run otherwise):
#
#   powershell -ExecutionPolicy Bypass -File run_wack.ps1 -Msix D:\zshot-store\Zshot_1.1.2.0_x64.test-signed.msix -Cer D:\zshot-store\zshot-msix-test.cer
#
# Trusts the test certificate for the run (LocalMachine\TrustedPeople), runs
# WACK, then removes the certificate again. Report: <msix folder>\wack-report.xml
param(
    [Parameter(Mandatory = $true)][string]$Msix,
    [Parameter(Mandatory = $true)][string]$Cer
)
$ErrorActionPreference = "Stop"
$appcert = "${env:ProgramFiles(x86)}\Windows Kits\10\App Certification Kit\appcert.exe"
$report = Join-Path (Split-Path -Parent $Msix) "wack-report.xml"
Remove-Item $report -ErrorAction SilentlyContinue

$cert = Import-Certificate -FilePath $Cer -CertStoreLocation Cert:\LocalMachine\TrustedPeople
try {
    & $appcert reset
    & $appcert test -appxpackagepath $Msix -reportoutputpath $report
    Write-Host "exit code: $LASTEXITCODE"
} finally {
    Remove-Item "Cert:\LocalMachine\TrustedPeople\$($cert.Thumbprint)"
}

if (Test-Path $report) {
    [xml]$x = Get-Content $report
    Write-Host "OVERALL_RESULT: $($x.REPORT.OVERALL_RESULT)"
    $x.SelectNodes("//TEST[RESULT!='PASS']") | ForEach-Object {
        Write-Host ("  {0}: {1}" -f $_.RESULT.'#cdata-section', $_.NAME)
    }
}
