# SPDX-License-Identifier: GPL-3.0-or-later
# Declarative Flake interface for Windows 11 Theme for KDE Plasma (Windows 11 26H2),
# modeled on catppuccin/nix (https://github.com/catppuccin/nix) while preserving
# imperative ./install.sh and ./install-nixos.sh workflows.
{
  description = "Windows 11 Theme for KDE Plasma — A complete Windows 11-inspired global theme for KDE Plasma 6, based on Windows 11 26H2, with integrated light and dark modes.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      nixosMod = import ./nix/nixos-module.nix { repoRoot = self; };
      hmMod = import ./nix/hm-module.nix { repoRoot = self; };
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          built = import ./nix/packages.nix {
            inherit pkgs;
            repoRoot = self;
          };
        in
        {
          inherit (built)
            default
            suite
            theme
            applets
            icontasks
            systemtray
            contextmenu
            roundedcorners
            kvantum
            translations
            plymouth;
        }
      );

      overlays.default = final: prev: {
        windowsModern = import ./nix/packages.nix {
          pkgs = final;
          repoRoot = self;
        };
      };

      nixosModules = {
        windows-modern = nixosMod;
        default = nixosMod;
      };

      homeModules = {
        windows-modern = hmMod;
        default = hmMod;
      };

      homeManagerModules = {
        windows-modern = hmMod;
        default = hmMod;
      };
    };
}
