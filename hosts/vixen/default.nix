# this file answers one question - what does this host enable?
# the implementation of each feature stays in modules/system
{ hostSettings, ... }:

{
  # disk ids and detected kernel modules belong only to this machine
  imports = [ ./hardware.nix ];

  # this is the high level view of my complete operating system
  zeros.system = {
    boot.enable = true;
    locale.enable = true;
    nix.enable = true;
    packages.enable = true;
    shell.fish.enable = true;
    development.nix-ld.enable = true;
    desktop = {
      gnome.enable = true;
      fonts.enable = true;
    };
    hardware = {
      audio.enable = true;
      graphics.intel.enable = true;
    };
    networking = {
      networkmanager.enable = true;
      ssh.enable = true;
      bluetooth.enable = true;
      firewall.enable = true;
    };
    services = {
      docker.enable = true;
      tailscale.enable = true;
    };
  };

  # this value is identity rather than an optional feature
  networking.hostName = hostSettings.name;

  # this is a compatibility version, not the nixos version i am currently on
  # i should not bump it during normal updates
  system.stateVersion = hostSettings.stateVersion;
}
