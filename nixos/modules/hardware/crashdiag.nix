{ ... }:
{
  boot.kernel.sysctl = {
    "kernel.panic_on_oops" = 1;
    "kernel.panic" = 20;
    # A silent hard freeze then panics, efi_pstore keeps the kernel log, and
    # systemd-pstore saves it to /var/lib/systemd/pstore on the next boot.
    "kernel.hardlockup_panic" = 1;
    "kernel.softlockup_panic" = 1;
  };

  services.journald.settings.Journal = {
    SyncIntervalSec = "20s";
  };
}
