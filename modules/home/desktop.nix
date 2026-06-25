{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.zeros.home.desktop.gnome.enable = lib.mkEnableOption "my gnome preferences and extensions";

  config = lib.mkIf config.zeros.home.desktop.gnome.enable {
    # home-manager writes these settings for my user instead of every user
    dconf = {
      enable = true;
      settings = {
        "org/gnome/desktop/interface".show-battery-percentage = false;
        "org/gnome/shell".enabled-extensions = [
          pkgs.gnomeExtensions.just-perfection.extensionUuid
        ];
        "org/gnome/shell/extensions/just-perfection".power-icon = false;
      };
    };
  };
}
