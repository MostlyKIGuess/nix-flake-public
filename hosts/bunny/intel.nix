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

  systemd.services.game-mode = {
    description = "Keep the GPU awake and use the performance profile";
    script = ''
      echo performance > /sys/firmware/acpi/platform_profile
      # Games freeze the laptop on xe when the GPU goes in and out of sleep. The driver keeps it
      # awake for as long as this file is open. i915 does not have the file.
      for file in /sys/kernel/debug/dri/*/forcewake_all; do
        [ -e "$file" ] || continue
        exec 3< "$file"
        break
      done
      exec sleep infinity
    '';
    postStop = "echo balanced > /sys/firmware/acpi/platform_profile";
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "game-mode.service" &&
          (action.lookup("verb") == "start" || action.lookup("verb") == "stop") &&
          subject.user == "mostlyk") {
        return polkit.Result.YES;
      }
    });
  '';

  specialisation.xe.configuration = {
    boot.kernelParams = [ "i915.force_probe=!7d51" "xe.force_probe=7d51" ];
    # Mesa on xe gives small shared buffers a size below stride * height when compression is on,
    # and niri closes noctalia for it.
    home-manager.users.mostlyk.systemd.user.services.noctalia.Service.Environment = [ "INTEL_DEBUG=noccs" ];
  };
}
