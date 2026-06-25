{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.zeros.system.packages.enable = lib.mkEnableOption "the system rescue and hardware toolbox";

  config = lib.mkIf config.zeros.system.packages.enable {
    # these should exist even if my home-manager config fails
    environment.localBinInPath = true;
    environment.systemPackages = with pkgs; [
      git
      curl
      wget
      killall
      usbutils
      pciutils
      file
    ];
  };
}
