{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.zeros.system.desktop;
in
{
  options.zeros.system.desktop = {
    gnome.enable = lib.mkEnableOption "GNOME desktop";
    fonts.enable = lib.mkEnableOption "desktop fonts";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.gnome.enable {
      # gdm starts the graphical login and gnome owns the actual session
      services.xserver = {
        enable = true;
        desktopManager.xterm.enable = false;
        excludePackages = [ pkgs.xterm ];
      };
      services.displayManager.gdm.enable = true;
      services.desktopManager.gnome.enable = true;

      # accountsservice otherwise makes root appear as a desktop login
      systemd.tmpfiles.settings."10-accounts-service"."/var/lib/AccountsService/users/root"."f+" = {
        argument = "[User]\nSystemAccount=true";
      };

      environment.systemPackages = with pkgs; [
        gnomeExtensions.just-perfection
        nautilus
        snapshot
      ];

      # these are defaults for users before their own home config takes over
      programs.dconf.profiles.user.databases = [
        {
          settings."org/gnome/desktop/interface".show-battery-percentage = false;
          settings."org/gnome/shell".enabled-extensions = [
            pkgs.gnomeExtensions.just-perfection.extensionUuid
          ];
          settings."org/gnome/shell/extensions/just-perfection".power-icon = false;
        }
      ];

      # gnome installs extensions but does not always enable them automatically
      systemd.user.services.just-perfection-enable = {
        description = "Enable Just Perfection for GNOME Shell";
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.gnome-shell}/bin/gnome-extensions enable just-perfection-desktop@just-perfection";
          RemainAfterExit = true;
        };
      };

      # i want the desktop shell, not the full bundle of gnome applications
      services.gnome = {
        core-apps.enable = false;
        games.enable = false;
      };
      environment.gnome.excludePackages = with pkgs; [
        gnome-tour
        gnome-user-docs
        gnome-backgrounds
      ];

      # portals let sandboxed and wayland apps use file pickers and screen share
      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gnome ];
        config.common.default = [ "gnome" ];
      };
    })

    (lib.mkIf cfg.fonts.enable {
      # fontconfig picks these names whenever an app asks for a generic font
      fonts = {
        fontDir.enable = true;
        packages = with pkgs; [
          fira-code
          jetbrains-mono
          inter
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-color-emoji
          font-awesome
        ];
        fontconfig.defaultFonts = {
          sansSerif = [
            "Inter"
            "Noto Sans"
          ];
          serif = [ "Noto Serif" ];
          monospace = [
            "JetBrains Mono"
            "Fira Code"
          ];
          emoji = [ "Noto Color Emoji" ];
        };
      };
    })
  ];
}
