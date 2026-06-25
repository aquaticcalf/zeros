# this is essentially a factory function to wire together different setups
#
# there are three core components -
# 1. the host machine config
# 2. the user os config
# 3. the user home config
#
# their separate config.nix files describe them and this file combines them
{
  inputs,
  nixpkgs,
  overlays,
  selection,
  hostSettings,
  userSettings,
}:

let
  inherit (hostSettings) system;

  # selection already points at the independent host and user directories
  hostConfig = selection.host;
  osUser = selection.user;
  home = selection.user + "/home.nix";
in
nixpkgs.lib.nixosSystem {
  inherit system;

  # these values are available to every nixos module
  specialArgs = {
    inherit inputs hostSettings userSettings;
    currentSystem = system;
    currentSystemName = hostSettings.name;
    currentSystemUser = userSettings.name;
  };

  modules = [
    # overlays should be available globally, including inside home-manager
    # unfree is needed for packages like jetbrains idea
    {
      nixpkgs = {
        inherit overlays;
        config.allowUnfree = true;
      };
    }

    # all reusable operating-system capabilities
    ../modules/system

    # the actual machine and os-level user account
    hostConfig
    osUser

    # i use home-manager as part of nixos
    # this means one system rebuild also updates my user environment
    inputs.home-manager.nixosModules.home-manager
    {
      home-manager = {
        # use the same package set as nixos instead of evaluating another one
        useGlobalPkgs = true;

        # put packages in the normal user profile so the path stays simple
        useUserPackages = true;

        # every user can see my reusable zeros.home options
        sharedModules = [ ../modules/home ];

        # home-manager modules receive the same central values
        extraSpecialArgs = { inherit hostSettings userSettings; };

        # finally connect the selected user's home config
        users.${userSettings.name} = import home { inherit inputs; };
      };
    }
  ];
}
