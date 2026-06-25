{ config, lib, ... }:

{
  options.zeros.home.xdg.enable = lib.mkEnableOption "xdg base directories";

  config = lib.mkIf config.zeros.home.xdg.enable {
    # this gives applications consistent config, data, cache, and state paths
    xdg.enable = true;
  };
}
