{
  config,
  lib,
  hostSettings,
  ...
}:

let
  cfg = config.zeros.system.locale;
in
{
  options.zeros.system.locale = {
    enable = lib.mkEnableOption "my time and locale settings";
    timeZone = lib.mkOption {
      type = lib.types.str;
      default = hostSettings.locale.timeZone;
      description = "the machine time zone";
    };
    defaultLocale = lib.mkOption {
      type = lib.types.str;
      default = hostSettings.locale.defaultLocale;
      description = "the locale used by the system";
    };
  };

  config = lib.mkIf cfg.enable {
    time.timeZone = cfg.timeZone;
    i18n.defaultLocale = cfg.defaultLocale;

    # keeping every locale category together avoids mixed formatting
    i18n.extraLocaleSettings = {
      LC_ADDRESS = cfg.defaultLocale;
      LC_IDENTIFICATION = cfg.defaultLocale;
      LC_MEASUREMENT = cfg.defaultLocale;
      LC_MONETARY = cfg.defaultLocale;
      LC_NAME = cfg.defaultLocale;
      LC_NUMERIC = cfg.defaultLocale;
      LC_PAPER = cfg.defaultLocale;
      LC_TELEPHONE = cfg.defaultLocale;
      LC_TIME = cfg.defaultLocale;
    };
  };
}
