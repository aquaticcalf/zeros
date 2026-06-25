# i assume this is very similar to package.json
# or maybe more of a build.zig
# inputs are the dependencies and outputs are the things i can build
{
  description = "zeros — Sam's NixOS configuration";

  inputs = {
    # i like bleeding edge - coming from arch linux
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    # this handles my user packages, dotfiles, and program settings
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      # selection chooses paths while each path owns its separate config
      selection = import ./selection.nix;
      hostSettings = import (selection.host + "/config.nix");
      userSettings = import (selection.user + "/config.nix");

      # overlays let my own packages appear inside the normal pkgs set
      overlays = [ (import ./pkgs) ];

      # read lib/wire.nix - this joins the machine and user configs
      wire = import ./lib/wire.nix {
        inherit
          inputs
          nixpkgs
          overlays
          selection
          hostSettings
          userSettings
          ;
      };
    in
    {
      # the output name follows the selected host config automatically
      nixosConfigurations.${hostSettings.name} = wire;

      # nix fmt needs a formatter package for every architecture i support
      formatter = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ] (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
