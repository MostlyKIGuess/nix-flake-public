{ pkgs, ... }:
{
  imports = [
    ./crashdiag.nix
    ./nvme.nix
  ];

  boot.loader.systemd-boot.enable = true;
  # With the editor on, anyone at the keyboard can boot into a root shell.
  boot.loader.systemd-boot.editor = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  hardware = {
    enableAllFirmware = true;
    enableRedistributableFirmware = true;
    graphics = {
      enable = true;
      enable32Bit = true;
    };
  };
}
