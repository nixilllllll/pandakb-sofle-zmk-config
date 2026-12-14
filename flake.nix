{
  description = "PandaKB Sofle ZMK development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.05";

    zephyr = {
      url = "github:zmkfirmware/zephyr/v3.5.0+zmk-fixes";
      flake = false;
    };

    zephyr-nix = {
      url = "github:urob/zephyr-nix";
      inputs.zephyr.follows = "zephyr";
    };
  };

  outputs = { nixpkgs, zephyr-nix, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      zephyr = zephyr-nix.packages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        name = "zmk-dev";

        packages = with pkgs; [
          zephyr.pythonEnv

          (zephyr.sdk.override {
            targets = [ "arm-zephyr-eabi" ];
          })

          git
          cmake
          ninja
          dtc
          ccache
          just
          tio
          usbutils
          evtest
        ];

        shellHook = ''
          echo "ZMK development environment"
          echo "Run 'just' to list available commands."
        '';
      };
    };
}
