# this is the table of contents for the operating system modules
# importing a module only defines its zeros.system option
# the selected host still has to explicitly enable the feature
{
  imports = [
    ./boot.nix
    ./desktop.nix
    ./hardware.nix
    ./networking.nix
    ./shell.nix
    ./locale.nix
    ./nix.nix
    ./packages.nix
    ./services.nix
    ./development.nix
  ];
}
