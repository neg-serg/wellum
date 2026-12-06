{
  description = "Wellum keymap for the Ferris Sweep, with its QMK toolchain";

  # Pinned to the revision /etc/nixos uses, so the devshell reuses the QMK
  # toolchain the host already built instead of compiling a second one. Bump it
  # together with the host.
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
    in
    {
      devShells = forAllSystems (pkgs: {
        # The nixpkgs QMK CLI already propagates its flashing and AVR build
        # toolchain (avrdude, dfu tools, avr-gcc, make), so only fixes belong
        # here. avrdude's default PDF docs drag in a full TeX Live, so build it
        # doc-less and hand that copy to QMK.
        qmk =
          let
            qmkPkgs = pkgs.extend (
              final: prev: {
                avrdude = prev.avrdude.override { docSupport = false; };
                qmk = prev.qmk.override { avrdude = final.avrdude; };
              }
            );
          in
          pkgs.mkShell {
            packages = [
              qmkPkgs.qmk # QMK CLI with the flashing tools
              qmkPkgs.qmk_hid # HID commands for QMK devices
              pkgs.keymapviz # keymap.c visualizer
              pkgs.git # QMK uses git for submodules and versioning
              pkgs.picotool # RP2040 BOOTSEL flashing
            ];
          };
      });
    };
}
