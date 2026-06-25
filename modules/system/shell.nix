{ config, lib, ... }:

{
  options.zeros.system.shell.fish.enable = lib.mkEnableOption "Fish as a system shell";

  config = lib.mkIf config.zeros.system.shell.fish.enable {
    # enabling fish here makes it legal to use as the login shell
    programs.fish.enable = true;

    # home-manager completions are linked where the system fish can find them
    environment.pathsToLink = [ "/share/fish" ];
  };
}
