# cosmic-desktop.nix
{
  # config,
  # lib,
  # pkgs,
  ...
}:

{

  # Enable cosmic-greeter and cosmic
  services = {
    displayManager.cosmic-greeter.enable = true;
    desktopManager.cosmic.enable = true;
  };

  # Prevent conflict with COSMIC 26.11's default system76-power when nixos-hardware laptop profiles enable TLP
  services.tlp.enable = false;

  # Enable ibus for IME
  i18n.inputMethod = {
    enable = true;
    type = "ibus";
  };
}
