# faeizmahrus.nix
{
  pkgs,
  # lib,
  # config,
  # inputs,
  ...
}:

{
  users.users.faeizmahrus = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialHashedPassword = "$6$eYzqbH8iKuFk5PMT$ZRm33dU3TxgD0IX7UcAqYuzFj3PTXLHtt9wm795gW3pkV9hhnJhvTNAhtSRtJ.REKRfeIaWOhOM9KWiK4jmch1";

    # User shell
    shell = pkgs.fish;
  };

  home-manager.users.faeizmahrus = {
    imports = [ ./zed.nix ];
    home.stateVersion = "26.05";
    home.packages = [
      pkgs.syncthing
      # pkgs.syncthingtray-minimal
    ];
    services.syncthing.enable = true;
  };
}
