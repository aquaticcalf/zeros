{ config, lib, ... }:

{
  options.zeros.system.development.nix-ld.enable =
    lib.mkEnableOption "support for ordinary dynamically linked linux binaries";

  config = lib.mkIf config.zeros.system.development.nix-ld.enable {
    # nixos does not have the usual linux dynamic linker paths
    # nix-ld lets downloaded development binaries still find their libraries
    programs.nix-ld.enable = true;
  };
}
