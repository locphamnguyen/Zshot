# Zshot for the Microsoft Store (MSIX)

x64, `runFullTrust`, version `a.b.c.0`. The Store signs the package, so the
`.msix` / `.msixupload` sent to Partner Center stay unsigned.

## Store build differences (`-DZSHOT_STORE_BUILD=ON`)

- No update announcements: the phone home still sends `{ instanceId, version }`
  (privacy policy), but announcements, which point to downloads outside the
  Store, are not shown. The GitHub update checker is already off in every
  Zshot build (`DISABLE_UPDATE_CHECKER`).
- "Launch at startup" is greyed out in Settings: a packaged app's Run key is
  virtualized. The manifest declares a `windows.startupTask` instead (off by
  default; Windows Settings > Apps > Startup).
- Built with `-DUSE_PORTABLE_CONFIG=OFF`: the package folder is read-only; the
  config goes to `%APPDATA%\zshot`, which Windows redirects into the package
  data and removes on uninstall.

## Identity

`store-identity.json` holds the identity reserved in Partner Center
(Product management > Product identity): `Zprofile.ZshotScreenCapture`,
publisher `CN=8E590A36-76A2-4A60-B044-DCBB2576729F` ("Zprofile"), Store ID
9P943VXML901, Package Family Name `Zprofile.ZshotScreenCapture_v5h70wkd8ymxr`.
`DisplayName` is "Zshot Screen Capture". It is the only file to edit if
Partner Center ever shows other values.

## Build (MSYS2 UCRT64 + PowerShell)

```sh
cmake -S . -B build-store -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -DUSE_PORTABLE_CONFIG=OFF -DZSHOT_STORE_BUILD=ON
cmake --build build-store --target flameshot
packaging/msix/stage_mingw.sh build-store <stage>
```

```powershell
# ToolsDir: makeappx/makepri/signtool, from the Windows SDK or from the NuGet
# package Microsoft.Windows.SDK.BuildTools (bin\<ver>\x64)
powershell -File packaging\msix\build_msix.ps1 -StageDir <stage> -OutDir <out> `
    -ToolsDir <tools> [-TestCertThumbprint <thumbprint>]
```

Output: `Zshot_<ver>.0_x64.msix`, `Zshot_<ver>.0_x64.msixupload` (to upload)
and, with a test certificate, `...test-signed.msix` for local tests only.

## WACK

The test certificate must have the same subject as `Publisher`. In an
**elevated** PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File packaging\msix\run_wack.ps1 `
    -Msix <out>\Zshot_<ver>.0_x64.test-signed.msix -Cer <test>.cer
```

## GPLv3

`LICENSE` and `NOTICE` (Flameshot copyright, Zshot copyright, source URL) are
in the package root; the About window and the Store description name
Flameshot and link the source code: https://github.com/locphamnguyen/Zshot

Store texts, screenshots and the privacy policy draft: `store-listing/`.
