# default.nix
{ ... }:

{
  imports = [
    ./fixes/disk-writeback-fix.nix
    ./fixes/rem-drive-sync-fix.nix
    ./fixes/usr-fix.nix
    ./tweaks/karg-tweaks.nix
  ];
}
