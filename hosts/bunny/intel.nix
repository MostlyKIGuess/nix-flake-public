{ pkgs, ... }:
{
  hardware.cpu.intel.updateMicrocode = true;

  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver # VA-API (iHD)
    vpl-gpu-rt # oneVPL runtime, used by newer ffmpeg/OBS
    intel-compute-runtime # OpenCL / Level Zero
  ];

  environment.variables.LIBVA_DRIVER_NAME = "iHD";

  services.thermald.enable = true;

  environment.systemPackages = with pkgs; [
    intel-gpu-tools # intel_gpu_top
  ];

  # Extra boot menu entries that run the GPU on xe, for testing the xe freezes. The default entry stays
  # on i915. Both write the display driver's trail (drm.debug=0xe, Intel's bug-report setting) to the
  # kernel log, so a stream of `journalctl -k -f` to another machine can catch what came before a freeze.
  specialisation =
    let
      xeParams = [
        "i915.force_probe=!7d51"
        "xe.force_probe=7d51"
        "drm.debug=0xe"
        "log_buf_len=16M"
        "ignore_loglevel"
      ];
      xeEntry = { extraParams ? [ ], compressionOff ? false }: {
        configuration = {
          boot.kernelParams = xeParams ++ extraParams;
          # Mesa on xe gives small shared buffers a size below stride * height when compression is on,
          # and niri closes noctalia for it, so noctalia always runs with compression off on xe.
          home-manager.users.mostlyk.systemd.user.services.noctalia.Service.Environment = [ "INTEL_DEBUG=noccs" ];
          environment.variables = if compressionOff then { INTEL_DEBUG = "noccs"; } else { };
        };
      };
    in
    {
      # The setup the freezes happened on.
      xe = xeEntry { };
      # Compression off for every program, games and niri included.
      xe-no-compression = xeEntry { compressionOff = true; };
      # Display power saving off: no display C-states, PSR or Panel Replay.
      xe-no-display-power-saving = xeEntry {
        extraParams = [ "xe.enable_dc=0" "xe.enable_psr=0" "xe.enable_panel_replay=0" ];
      };
    };
}
