{
  description = "Backlight control utility";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, utils }:
    utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "sb";
          version = "0.1.0";

          src = ./.;

          nativeBuildInputs = with pkgs; [ gnumake gcc ];

          makeFlags = [
            "PREFIX=$(out)"
            "UDEV_RULES=$(out)/lib/udev/rules.d"
            "MANDIR=$(out)/share/man/man1"
          ];

          postInstall = ''
            mkdir -p $out/lib/udev/rules.d
            cat <<EOF > $out/lib/udev/rules.d/99-backlight.rules
            ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/backlight/%k/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/backlight/%k/brightness"
            EOF
          '';
        };

        devShells.default = pkgs.mkShell {
          nativeBuildInputs = with pkgs; [ gnumake gcc ];
        };
      });
}
