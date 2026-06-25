{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.zeros.system.hardware;
in
{
  options.zeros.system.hardware = {
    audio.enable = lib.mkEnableOption "PipeWire audio";
    graphics.intel.enable = lib.mkEnableOption "Intel graphics acceleration";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.audio.enable {
      # pipewire replaces pulseaudio but still exposes a pulse-compatible api
      services.pulseaudio.enable = false;
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };
    })

    (lib.mkIf cfg.graphics.intel.enable {
      # 32-bit support matters for applications and games that are not 64-bit
      hardware.graphics = {
        enable = true;
        enable32Bit = true;
        extraPackages = with pkgs; [
          intel-media-driver
          intel-vaapi-driver
          libva-vdpau-driver
          libvdpau-va-gl
        ];
      };
    })
  ];
}
