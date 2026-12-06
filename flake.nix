{
  description = "Wellum keymap for the Ferris Sweep, with its QMK toolchain";

  # Pinned to the revision /etc/nixos uses, so the devshell and the package reuse
  # the QMK toolchain the host already built instead of compiling a second one.
  # Bump it together with the host.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/c5688f72f465acd2dc53167e410f19fd599a9533";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems =
        f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      # The nixpkgs QMK CLI already propagates its flashing and AVR build
      # toolchain (avrdude, dfu tools, avr-gcc, make), so only fixes belong here.
      # avrdude's default PDF docs drag in a full TeX Live, so build it doc-less
      # and hand that copy to QMK.
      qmkPkgs =
        pkgs:
        pkgs.extend (
          final: prev: {
            avrdude = prev.avrdude.override { docSupport = false; };
            qmk = prev.qmk.override { avrdude = final.avrdude; };
          }
        );
    in
    {
      # `nix run github:neg-serg/wellum` — the flasher with the toolchain in PATH
      # and the keymap taken from the store, so no checkout is needed.
      packages = forAllSystems (pkgs: {
        default = pkgs.runCommandLocal "wellum" { nativeBuildInputs = [ pkgs.makeWrapper ]; } ''
          mkdir -p $out/bin
          cp ${./wellum.sh} $out/bin/wellum
          patchShebangs $out/bin
          wrapProgram $out/bin/wellum \
            --prefix PATH : ${
              pkgs.lib.makeBinPath [
                (qmkPkgs pkgs).qmk
                pkgs.bash
                pkgs.coreutils
                pkgs.findutils
                pkgs.git
                pkgs.picotool
              ]
            } \
            --set WELLUM_QMK_IN_PATH 1 \
            --set WELLUM_KEYMAP_SRC ${./keymap}
        '';
      });

      devShells = forAllSystems (pkgs: {
        qmk = pkgs.mkShell {
          packages = [
            (qmkPkgs pkgs).qmk # QMK CLI with the flashing tools
            (qmkPkgs pkgs).qmk_hid # HID commands for QMK devices
            pkgs.keymapviz # keymap.c visualizer
            pkgs.git # QMK uses git for submodules and versioning
            pkgs.picotool # RP2040 BOOTSEL flashing
          ];
        };
      });
    };
}
