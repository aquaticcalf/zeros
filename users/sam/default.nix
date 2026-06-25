# this is the os half of my user
# things requiring root belong here instead of home-manager
{
  config,
  lib,
  pkgs,
  userSettings,
  ...
}:

{
  config.users.users.${userSettings.name} = {
    # this creates a real login user rather than a service account
    isNormalUser = true;
    home = userSettings.home;
    description = userSettings.identity.fullName;

    # feature-specific groups disappear when their feature is disabled
    extraGroups = [
      "wheel"
    ]
    ++ lib.optional config.zeros.system.services.docker.enable "docker"
    ++ lib.optional config.zeros.system.networking.networkmanager.enable "networkmanager"
    ++ lib.optional config.zeros.system.hardware.graphics.intel.enable "video";
  }
  // lib.optionalAttrs config.zeros.system.shell.fish.enable {
    shell = pkgs.fish;
  };
}
