{
  config,
  lib,
  pkgs,
  ...
}:

let
  # cfg is just a shorter name for the option the host sets
  cfg = config.zeros.system.boot;
in
{
  options.zeros.system.boot.enable = lib.mkEnableOption "systemd-boot and the latest kernel";

  config = lib.mkIf cfg.enable {
    # systemd-boot is simple and works directly with the host's efi partition
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # i prefer current hardware support over an older long-term kernel
    boot.kernelPackages = pkgs.linuxPackages_latest;
  };
}
