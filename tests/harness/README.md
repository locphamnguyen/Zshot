# Offscreen harnesses

Small programs linked against the objects of the `zshot` target (all of them
but `main.cpp.obj`), so they drive the real widgets without a display:
`QT_QPA_PLATFORM=offscreen` gives a virtual screen, nothing shows on the real
one, and no running Zshot is touched.

| Harness | Checks |
|---|---|
| `help-region.cpp` | help box with a preset selection (`--region`): hidden, so it covers none of the buttons; shown without a selection and again once the selection is cleared (issue #16) |
| `ui-language.cpp` | pictures of the settings pages, Qt's buttons, the background editor, the capture overlay and the launcher in one language, and the texts that do not fit in their widget |
| `config-vi.cpp` | settings window in Vietnamese: visits every page and tab and lists the texts still shown in English (issue #15) |

Windows (MSYS2 UCRT64 shell), after building the app with
`-DUSE_PORTABLE_CONFIG=ON` in `<build>`:

```sh
bash tests/harness/make-harness.sh <build> help-region
bash tests/harness/make-harness.sh <build> config-vi
cd tests/harness
QT_QPA_PLATFORM=offscreen:configfile=offscreen-dpr1.json bin/help-region.exe out-dpr1
QT_QPA_PLATFORM=offscreen:configfile=offscreen-dpr2.json bin/help-region.exe out-dpr2
QT_QPA_PLATFORM=offscreen:configfile=offscreen-dpr1.json bin/config-vi.exe \
  <build>/src/Internationalization_vi.qm ../../data/translations/Internationalization_vi.ts
```

`ui-language` in one language (`settings` on the normal Windows platform, with
windows that are never shown on screen; `capture` offscreen only):

```sh
bash tests/harness/make-harness.sh <build> ui-language
cd tests/harness
bin/ui-language.exe settings <build>/src/translations de_DE out-lang
QT_QPA_PLATFORM=offscreen:configfile=offscreen-dpr1.json \
  bin/ui-language.exe capture <build>/src/translations de_DE out-lang
```

The `configfile` path must be relative (a `C:` breaks Qt's option parsing).
Each run prints one `ok`/`FAIL` line per case and saves a picture of the
overlay per case in the output folder. `bin/`, `out-*`, `*.obj`, `flags.txt`
and `link.txt` are build products (ignored by git).
