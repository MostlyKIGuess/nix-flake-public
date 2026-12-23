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

  specialisation.xe.configuration = {
    boot.kernelParams = [ "i915.force_probe=!7d51" "xe.force_probe=7d51" ];
    # Mesa on xe gives small shared buffers a size below stride * height when compression is on,
    # and niri closes noctalia for it.
    home-manager.users.mostlyk.systemd.user.services.noctalia.Service.Environment = [ "INTEL_DEBUG=noccs" ];
  };
}
