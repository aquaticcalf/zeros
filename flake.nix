# i assume this is very similar to package.json
# or maybe more of a build.zig,
# as there is a concept of inputs and outputs
{

  description = "zeros nixos config";

  inputs = {
    # i like bleeding edge - coming from arch linux
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    # to manage user level env, dotfile and applications using nix
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      # read - lib/wire.nix
      overlays = [ ];

      # read - lib/wire.nix
      wire = import ./lib/wire.nix {
        inherit overlays nixpkgs inputs;
      };
    in
    {
      # read - lib/wire.nix
      nixosConfigurations.desktop = wire "vixen" {
        system = "x86_64-linux";
        user = "sam";
      };

      # setting up a formating system for the nix files,
      # for when i write ugly code
      formatter = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
        system: nixpkgs.legacyPackages.${system}.nixfmt
      );
    };
}
