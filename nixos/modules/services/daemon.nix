{ pkgs, ... }:
let
  keepAwake = pkgs.writeShellScriptBin "keep-awake" ''
    set -euo pipefail
    if ${pkgs.systemd}/bin/systemctl --user is-active --quiet keep-awake.service; then
      ${pkgs.systemd}/bin/systemctl --user stop keep-awake.service
      echo "keep-awake: off"
    else
      ${pkgs.systemd}/bin/systemctl --user start keep-awake.service
      echo "keep-awake: on"
    fi
  '';
in
{
  systemd.sleep.settings.Sleep.HibernateDelaySec = "45min";

  environment.systemPackages = [ keepAwake ];

  systemd.user.services.keep-awake = {
    description = "Keep laptop awake with lid closed";
    serviceConfig.ExecStart = "${pkgs.systemd}/bin/systemd-inhibit --what=handle-lid-switch:sleep:idle --who=keep-awake --why=\"Keep laptop awake with lid closed\" --mode=block ${pkgs.coreutils}/bin/sleep infinity";
  };

  services = {
    acpid.enable = true;

    power-profiles-daemon.enable = false;
    auto-cpufreq = {
      enable = true;
      settings = {
        charger = {
          governor = "performance";
          turbo = "always";
        };
        battery = {
          governor = "powersave";
          turbo = "auto";
        };
      };
    };

    hardware.bolt.enable = true;

    logind.settings = {
      Login = {
        HandlePowerKey = "poweroff";
        HandleLidSwitch = "suspend-then-hibernate";
        HandleLidSwitchExternalPower = "suspend";
      };
    };

    upower = {
      enable = true;
      percentageLow = 20;
      percentageCritical = 10;
      percentageAction = 5;
      criticalPowerAction = "HybridSleep";
    };
  };
}
