{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.zeros.home.apps;
in
{
  options.zeros.home.apps = {
    helium.enable = lib.mkEnableOption "Helium browser";
    codex.enable = lib.mkEnableOption "Codex coding agent";
    antigravity.enable = lib.mkEnableOption "Antigravity CLI";
  };

  config.home.packages =
    # optionals returns an empty list when an app is disabled
    # joining the lists keeps this module much smaller than one file per app
    lib.optionals cfg.helium.enable [ pkgs.helium ]
    ++ lib.optionals cfg.codex.enable [ pkgs.codex ]
    ++ lib.optionals cfg.antigravity.enable [ pkgs.antigravity ];
}
