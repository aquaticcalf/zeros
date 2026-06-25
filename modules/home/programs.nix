{
  config,
  lib,
  hostSettings,
  userSettings,
  ...
}:

let
  # one module keeps the small program configurations together
  # the options still let me turn each program on independently
  cfg = config.zeros.home.programs;
in
{
  options.zeros.home.programs = {
    git.enable = lib.mkEnableOption "Git";
    fish.enable = lib.mkEnableOption "Fish";
    direnv.enable = lib.mkEnableOption "direnv";
    fzf.enable = lib.mkEnableOption "fzf";
    bat.enable = lib.mkEnableOption "bat";
    zoxide.enable = lib.mkEnableOption "zoxide";
    ghostty.enable = lib.mkEnableOption "Ghostty";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.git.enable {
      # identity comes from config.nix so it is not duplicated here
      programs.git = {
        enable = true;
        settings = {
          user.name = userSettings.identity.fullName;
          user.email = userSettings.identity.email;
          init.defaultBranch = "main";
          pull.rebase = true;
          push.default = "current";
          color.ui = true;
          credential.helper = "!gh auth git-credential";
        };
      };
    })

    (lib.mkIf cfg.fish.enable {
      programs.fish = {
        enable = true;
        interactiveShellInit = ''
          set -g fish_greeting
          set -g fish_color_command green
          set -g fish_color_param normal
          set -g fish_color_error red --bold
          set -g fish_color_comment brblack
        '';
        # abbreviations expand visibly before fish runs the command
        shellAbbrs = {
          nrs = "rebuild-system";
          nrt = "test-system";
          nfu = "update-system";
        };
        # every system helper reads its path and output from config.nix
        functions = {
          rebuild-system.body = "sudo nixos-rebuild switch --flake ${userSettings.flakePath}#${hostSettings.name}";
          test-system.body = "sudo nixos-rebuild test --flake ${userSettings.flakePath}#${hostSettings.name}";
          update-system.body = "nix flake update --flake ${userSettings.flakePath}";
          clean-system.body = ''
            sudo nix-collect-garbage -d
            nix-collect-garbage -d
          '';
          edit-config.body = ''
            cd ${userSettings.flakePath}
            $EDITOR .
          '';
        };
      };
    })

    (lib.mkIf cfg.direnv.enable {
      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
      };
    })

    (lib.mkIf cfg.fzf.enable { programs.fzf.enable = true; })
    (lib.mkIf cfg.bat.enable {
      programs.bat = {
        enable = true;
        config.theme = "Dracula";
      };
    })
    (lib.mkIf cfg.zoxide.enable { programs.zoxide.enable = true; })

    (lib.mkIf cfg.ghostty.enable {
      # ghostty reads these values as its native config keys
      programs.ghostty = {
        enable = true;
        enableFishIntegration = true;
        settings = {
          font-family = "JetBrains Mono";
          font-size = 12;
          background-opacity = 0.7;
          window-padding-x = 1;
          window-padding-y = [
            1
            0
          ];
          confirm-close-surface = false;
          theme = "GitHub Dark";
        };
      };
    })
  ];
}
