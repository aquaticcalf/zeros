#########
# vixen #
#########

# config - this is the final, evaluated system configuration object
# pkgs - this is the repository of all available software packages from nixpkgs
# lib - this is the nixpkgs utility library
#       it contains helpful built in functions
#       for manipulating strings, lists, attribute sets,
#       and creating custom configuration options
# inputs - this contains the external dependencies that i put together
# ... - ellipsis is used to accept and safely ignore
#       any other arguments passed to this module
#       that i did not explicitly mention here
{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{

  imports = [
    # i generated this file by running
    # nixos-generate-config --show-hardware-config > hosts/vixen/hardware.nix
    # on my laptop
    ./hardware.nix
  ];

}
