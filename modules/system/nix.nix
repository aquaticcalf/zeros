{
  config,
  lib,
  userSettings,
  ...
}:

let
  cfg = config.zeros.system.nix;
in
{
  options.zeros.system.nix.enable =
    lib.mkEnableOption "my nix daemon and garbage collection settings";

  config = lib.mkIf cfg.enable {
    # flakes are still experimental, so nix needs both feature flags explicitly
    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        userSettings.name
      ];
      keep-outputs = true;
      keep-derivations = true;
    };

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };
}
