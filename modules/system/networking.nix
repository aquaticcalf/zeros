{ config, lib, ... }:

let
  cfg = config.zeros.system.networking;
in
{
  options.zeros.system.networking = {
    networkmanager.enable = lib.mkEnableOption "NetworkManager";
    firewall.enable = lib.mkEnableOption "the firewall";
    ssh.enable = lib.mkEnableOption "OpenSSH";
    bluetooth.enable = lib.mkEnableOption "Bluetooth";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.networkmanager.enable {
      # networkmanager gives gnome and nmtui one shared network state
      networking.networkmanager.enable = true;
    })

    (lib.mkIf cfg.firewall.enable {
      # tailscale is trusted, and its udp port only opens when tailscale is on
      networking.firewall = {
        enable = true;
        trustedInterfaces = [ "tailscale0" ];
        allowedUDPPorts = lib.optionals config.services.tailscale.enable [
          config.services.tailscale.port
        ];
      };
    })

    (lib.mkIf cfg.ssh.enable {
      # password login is allowed for my user but root can never log in directly
      services.openssh = {
        enable = true;
        openFirewall = true;
        settings = {
          PasswordAuthentication = true;
          PermitRootLogin = "no";
        };
      };
    })

    (lib.mkIf cfg.bluetooth.enable {
      # the reconnect policy helps headphones recover after sleep or power loss
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
        settings = {
          General = {
            Enable = "Source,Sink,Media,Socket";
            Experimental = true;
          };
          Policy = {
            ReconnectAttempts = 7;
            ReconnectIntervals = "1,2,4,8,16,32,64";
          };
        };
      };
    })
  ];
}
