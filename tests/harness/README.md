# Offscreen harnesses

Small programs linked against the objects of the `zshot` target (all of them
but `main.cpp.obj`), so they drive the real widgets without a display:
`QT_QPA_PLATFORM=offscreen` gives a virtual screen, nothing shows on the real
one, and no running Zshot is touched.

| Harness | Checks |
|---|---|
| `help-region.cpp` | help box with a preset selection (`--region`): hidden, so it covers none of the buttons; shown without a selection and again once the selection is cleared (issue #16) |

Windows (MSYS2 UCRT64 shell), after building the app with
`-DUSE_PORTABLE_CONFIG=ON` in `<build>`:

```sh
bash tests/harness/build-harness.sh <build>
cd tests/harness
QT_QPA_PLATFORM=offscreen:configfile=offscreen-dpr1.json bin/help-region.exe out-dpr1
QT_QPA_PLATFORM=offscreen:configfile=offscreen-dpr2.json bin/help-region.exe out-dpr2
```

The `configfile` path must be relative (a `C:` breaks Qt's option parsing).
Each run prints one `ok`/`FAIL` line per case and saves a picture of the
overlay per case in the output folder. `bin/`, `out-*`, `*.obj`, `flags.txt`
and `link.txt` are build products (ignored by git).
