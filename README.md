# Wellum

The [Wellum](https://github.com/braindefender/wellum) 34-key layout for the Ferris Sweep, as QMK
keymap sources, plus the toolchain that installs, builds and flashes them.

```bash
./wellum.sh          # build and flash both halves (RP2040 by default)
./wellum.sh build    # stop after compiling
```

The pinned flake runs the same flasher from anywhere, without a checkout:

```bash
nix run github:neg-serg/wellum -- build
```

`/etc/nixos` keeps the QMK udev rules and the `plugdev` group, and its `just wellum`,
`just wellum-build` and `just wellum-avr` recipes run the live checkout of this repository.

## Layout

| Path        | What it is                                                                 |
| ----------- | -------------------------------------------------------------------------- |
| `wellum.sh` | installs `keymap/` into `$QMK_HOME`, compiles, flashes both halves          |
| `keymap/`   | the firmware sources QMK sees; provenance in `keymap/README.md`             |
| `flake.nix` | the `qmk` devshell and the `wellum` package: QMK CLI, AVR/RP2040 toolchain, keymapviz, picotool |

`QMK_HOME` defaults to `~/src/qmk_firmware` and is cloned on first use. `WELLUM_CONVERT` selects the
controller family: `rp2040_ce` (default), `sparkfun_pm2040`, or empty for an AVR Pro Micro/Elite-C
build; `WELLUM_BOOTLOADER` passes `-bl` for the latter (e.g. `dfu`).

The flake pins nixpkgs to the revision the host already has, so the devshell reuses the toolchain
`/etc/nixos` built instead of compiling a second one.
