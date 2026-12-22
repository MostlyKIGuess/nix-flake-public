# bunny: HP laptop, Intel Core Ultra 7 255H (Arrow Lake-H) + Arc 140T iGPU.
# No discrete GPU, no AMD anything: none of og's nvidia/pstate/zenpower apply.
#
# Both hosts set networking.hostName = "mostlyk", so hostname-based resolution
# is ambiguous. Rebuild with an explicit host:
#   nh os switch /home/mostlyk/.dotfiles -H bunny
{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./intel.nix
  ];

  boot.initrd.luks.devices."luks-7b86fea6-f837-47c3-a2f3-15ba444bbf69".device =
    "/dev/disk/by-uuid/7b86fea6-f837-47c3-a2f3-15ba444bbf69";

  boot.resumeDevice = "/dev/mapper/luks-7b86fea6-f837-47c3-a2f3-15ba444bbf69";

  boot.zswap.enable = true;

  # The WD SN5000S stops answering for about a minute at times. Deep sleep is the suspect.
  boot.kernelParams = [ "nvme_core.default_ps_max_latency_us=0" ];

  networking.networkmanager.connectionConfig = {
    "ipv4.dhcp-send-hostname" = false;
    "ipv6.dhcp-send-hostname" = false;
  };

  services.tailscale.extraSetFlags = [ "--hostname=bunny" ];

  # local-ai (home-manager/modules/programs/local-ai) for the phone, reachable over Tailscale only.
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 4210 ];

  environment.shellAliases.rebuild = "nh os switch /home/mostlyk/.dotfiles -H bunny";

  system.stateVersion = "26.05";
}
