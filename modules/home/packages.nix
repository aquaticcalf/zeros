{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.zeros.home.packages.enable = lib.mkEnableOption "Sam's user package set";

  config = lib.mkIf config.zeros.home.packages.enable {
    home.packages = with pkgs; [
      # basic command line tools i expect on every login
      bat
      eza
      fd
      fzf
      ripgrep
      jq
      yq
      tree
      fastfetch
      tldr
      zoxide
      nix-diff

      # languages and development tools
      git
      gh
      nodejs
      python3
      gcc
      gnumake
      starship
      opencode
      zig
      pnpm

      # wayland glue and desktop applications
      wl-clipboard
      nautilus
      mpv
      zed-editor
      jetbrains.idea
      obs-studio
    ];
  };
}
