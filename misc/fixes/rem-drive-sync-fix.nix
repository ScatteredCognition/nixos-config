# rem-drive-sync-fix.nix

{
  services.udisks2.enable = true;

  services.udev.extraRules = ''
    # Match USB storage (covers thumb drives and external USB HDDs/SSDs where removable=0)
    SUBSYSTEM=="block", SUBSYSTEMS=="usb", ENV{ID_FS_USAGE}=="filesystem", ENV{UDISKS_MOUNT_OPTIONS_DEFAULTS}="sync,noatime"

    # Match non-USB removable media (e.g., built-in PCIe/MMC SD card readers)
    SUBSYSTEM=="block", ATTRS{removable}=="1", ENV{ID_FS_USAGE}=="filesystem", ENV{UDISKS_MOUNT_OPTIONS_DEFAULTS}="sync,noatime"
  '';
}
