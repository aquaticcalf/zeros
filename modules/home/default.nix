# this is the table of contents for the home-manager modules
# the selected user chooses which of these to enable in their home.nix
{
  imports = [
    ./packages.nix
    ./shell.nix
    ./programs.nix
    ./apps.nix
    ./desktop.nix
    ./xdg.nix
  ];
}
