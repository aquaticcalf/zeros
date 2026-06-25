{ config, lib, ... }:

{
  options.zeros.home.shell.enable = lib.mkEnableOption "shell aliases and environment variables";

  config = lib.mkIf config.zeros.home.shell.enable {
    # aliases are shared by shells through home-manager
    home.shellAliases = {
      ls = "eza --icons";
      ll = "eza -la --icons --group-directories-first";
      la = "eza -a --icons";
      lt = "eza --tree --icons --level=2";
      gs = "git status";
      gc = "git commit";
      ga = "git add";
      gp = "git push";
      gl = "git log --oneline --graph --decorate -20";
      gd = "git diff";
      gco = "git checkout";
      rm = "rm -i";
      cp = "cp -i";
      mv = "mv -i";
      cat = "bat";
      ".." = "cd ..";
      "..." = "cd ../..";
    };

    # these are exported once for the whole graphical and terminal session
    home.sessionVariables = {
      EDITOR = "vim";
      BROWSER = "helium";
      NIXOS_OZONE_WAYLAND = "1";
      QT_QPA_PLATFORM = "wayland";
    };
  };
}
