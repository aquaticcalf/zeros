{ inputs, ... }:
{ userSettings, ... }:

{
  # just like the system state version, this protects old home-manager behavior
  home.stateVersion = userSettings.stateVersion;

  # this is the high level view of everything in my home environment
  zeros.home = {
    xdg.enable = true;
    packages.enable = true;
    shell.enable = true;
    desktop.gnome.enable = true;
    programs = {
      git.enable = true;
      fish.enable = true;
      direnv.enable = true;
      fzf.enable = true;
      bat.enable = true;
      zoxide.enable = true;
      ghostty.enable = true;
    };
    apps = {
      helium.enable = true;
      codex.enable = true;
      antigravity.enable = true;
    };
  };
}
