# this is essentially a factory function to wire together different setups
#
# factory function : https://refactoring.guru/design-patterns/factory-method
# setup inspired from : https://github.com/mitchellh/nixos-config/blob/main/lib/mksystem.nix
#
# there are three core components -
# 1. host machine config
# 2. user os config
# 3. user home config
#
# so we can mix match these three components as we wish

# these are the arguments that we provide when importing this function
# nixpkgs - official software catalog of nixos
# overlays - mechanisms that are used to modify, patch, or add custom packages
#            to the central nixpkgs repository
#            these allow me to "lay" my own custom package configurations,
#            versions, or patches over the standard distribution
#            without having to fork or rewrite the upstream package definitions
#            so, http://npmjs.com/package/patch-package basically
# inputs - external dependencies
{
  nixpkgs,
  overlays,
  inputs,
}:

# these are the arguments that we provide when calling this function
# example call - wire "..." { system = ...; user = ...; }
# name - the name of the host machine
# system - the system architecture ( x86_64-linux )
# user - the user's name
name:
{ system, user }:

let
  hostConfig = "../host/${name}";
  userOSConfig = "../user/${user}";
  userHomeConfig = "../user/${user}/home.nix";
in
nixpkgs.lib.nixosSystem {
  inherit system;
  specialArgs = { inherit inputs; };

  # modules that make up this setup
  # these are merged together by nixos
  # so, the order doesn't matter
  # but i like to keep them organized
  modules = [
    # i want overlays to be available globally
    { nixpkgs.overlays = overlays; }

    # unfree packages - non opensource software like chrome, vs code etc.
    # nix refuses to install them by default ( interesting quirk )
    { nixpkgs.config.allowUnfree = true; }

    # my core components
    hostConfig
    userOSConfig

    # for home config, i am extending the home-manager
    inputs.home-manager.nixosModules.home-manager
    {
      home-manager = {
        # just use global packages instead of making copies
        useGlobalPkgs = true;

        # install user packages into the user profile
        # rather than maintaining a seperate home manager profile
        useUserPackages = true;

        # finally, hook up the user's home config
        # along with inputs, so as to
        # give it access to any external dependencies needed
        users.${user} = import userHomeConfig {
          inherit inputs;
        };
      };
    }

    # pass down the config arguments
    # this allows me to do fun stuff
    # like making configs that change based on the machine / user
    {
      config._module.args = {
        currentSystem = system;
        currentSystemName = name;
        currentSystemUser = user;
      };
    }
  ];
}
