{
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    systems = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
  in {
    homeModules = rec {
      television-ssh = ./module.nix;
      default = television-ssh;
    };

    checks = nixpkgs.lib.genAttrs systems (
      system: import ./tests {pkgs = nixpkgs.legacyPackages.${system};}
    );
  };
}
