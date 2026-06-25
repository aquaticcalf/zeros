{ config, lib, ... }:

let
  cfg = config.zeros.system.services;
in
{
  options.zeros.system.services = {
    docker.enable = lib.mkEnableOption "docker";
    tailscale.enable = lib.mkEnableOption "tailscale";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.docker.enable {
      virtualisation.docker.enable = true;
    })

    (lib.mkIf cfg.tailscale.enable {
      services.tailscale = {
        enable = true;

        # openssh handles ssh, so tailscale should not start another ssh server
        extraUpFlags = [ "--ssh=false" ];
      };
    })
  ];
}
