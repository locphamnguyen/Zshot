# Self-hosted runners of Zshot CI

GitHub-hosted runners are locked (billing) and `actions/upload-artifact` is a
paid service, so every job runs on our own machines, like ZProfile. Each
runner takes one job at a time and is registered to locphamnguyen/Zshot only,
with its own label, user and folder: it never takes jobs of zcrm, zprofile or
An Định, and their runners never take Zshot jobs.

| Label | Machine | User | Folder | Jobs |
|---|---|---|---|---|
| `zshot-ci` | gdata (`zshot-nguyentin`) | `ghrunner-zshot` | `/home/ghrunner-zshot/actions-runner` | Linux: clang-format, .deb, AppImage (Docker) |
| `zshot-ci` | zcrm1 (`zshot-zcrm01`) | `ghrunner-zshot` | `/home/ghrunner-zshot/actions-runner` | same |
| `zshot-win` | anh Lộc's Windows PC | his user, normal rights | `D:\zshot-runner` (+ `D:\zshot-runner-tools`) | .msi, .zip, MSIX |
| `zshot-mac` | anh Lộc's MacBook Pro (`zshot-mac-locs`) | `martin` (LaunchAgent) | `~/actions-runner-zshot` (+ `~/actions-runner-zshot-tools`) | signed + notarized .dmg arm64 / intel |

## Linux (gdata, zcrm1)

`dung-runner-linux.sh`, run as root with the registration token on stdin:

```powershell
gh api -X POST repos/locphamnguyen/Zshot/actions/runners/registration-token --jq .token |
  ssh -o BatchMode=yes <host> /usr/local/sbin/dung-runner-zshot.sh
```

It backs up the systemd folder listing to `/root/backups/zshot-runner-<time>`,
creates `ghrunner-zshot` (group docker, like the other runner users), its own
`zshotci.slice` (2 CPUs, 4 GB, low CPU/IO weight; NOT the `zcrmci.slice` of
zcrm) and a drop-in with `Nice=15`, `IOSchedulingClass=idle`,
`KillMode=mixed` and `runner-chan-trung.sh` (zcrm#514). The job container is
named `zshot-ci-*` (not `ci-*`, which `ci-docker-tran` on gdata resizes) and
gets `--cpus 2 --memory 4g`. Disk: ccache capped at 1.5 GB in
`~ghrunner-zshot/cache`, packages of the last 3 commits in
`~ghrunner-zshot/zshot-ci-out`, only `zshot-ci-linux:*` images are removed by
the job; gdata's `gdata-don-dia` also drops idle `_work` folders over 2 GB.

Remove: `systemctl disable --now actions.runner.locphamnguyen-Zshot.zshot-<host>.service`,
`cd ~ghrunner-zshot/actions-runner && sudo -u ghrunner-zshot ./config.sh remove --token <removal token>`.

## Windows (`zshot-win`)

`D:\zshot-runner` (actions/runner 2.338.2), started at logon by the scheduled
task «Zshot CI runner (zshot-win)» with *Limited* rights through
`chay-runner-windows.cmd` (below-normal priority, log in
`D:\zshot-runner-tools\runner.log`). Tools, listed in `D:\zshot-runner\.env`:
MSYS2 UCRT64 (`D:\msys64`), WiX 3.14 binaries, makeappx/makepri/signtool from
the NuGet package Microsoft.Windows.SDK.BuildTools, a Python with Pillow. The
build folder `D:\zshot-runner-tools\build\win` is kept between runs
(incremental); packages of the last 3 commits in `D:\zshot-ci-out\<sha>`.
WACK needs admin and is run by hand: `packaging/msix/run_wack.ps1`.

## Mac (`zshot-mac`)

`~/actions-runner-zshot` next to the `zprofile-mac` runner, LaunchAgent
`actions.runner.locphamnguyen-Zshot.zshot-mac-locs`. Tools in
`~/actions-runner-zshot-tools`: Qt 6.9.3 universal from aqtinstall, cmake and
ninja in a venv (no Homebrew). Every job imports the Developer ID .p12 of the
repo secrets into a temporary keychain and deletes it at the end, notarizes
with the App Store Connect API key of the secrets. DMGs of the last 3 commits
in `~/zshot-ci-out/<sha>`. Pull requests build the Mac only with the label
`ci-mac`.
