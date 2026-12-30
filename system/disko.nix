# disko.nix
# sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- --mode destroy,format,mount ./disko.nix
{ config, lib, inputs, ... }:

{
  imports = [ inputs.disko.nixosModules.disko ];
  disko.devices = {
    disk = {
      main = {
        device = lib.mkDefault "/dev/null"; # declare in hw/device/<device>
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "2G";
              type = "EF00"; # EFI System Partition GUID
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ]; # only root can read ESP contents
              };
            };
            luks = {
              size = "100%"; # everything left after the ESP
              content = {
                type = "luks";
                name = "cryptroot"; # becomes /dev/mapper/cryptroot
                settings = {
                  allowDiscards = true; # forward TRIM to the SSD through LUKS
                  crypttabExtraOpts = [ ] ++ # Extra crypttab stuff
                    lib.optionals (config.security.tpm2.enable && config.boot.initrd.systemd.tpm2.enable) [
                      # TPM2 PCR15 extend for LUKS autounlock
                      "tpm2-device=auto"
                      "tpm2-measure-pcr=yes"
                      "token-timeout=3s"
                    ];
                };
                content = {
                  type = "btrfs";
                  extraArgs = [
                    "-L"
                    "nixos"
                    "-f"
                  ]; # -f forces format even if signatures exist
                  subvolumes = {
                    "@root" = {
                      mountpoint = "/";
                      mountOptions = [
                        "compress=zstd"
                        "noatime"
                      ];
                    };
                    "@home" = {
                      mountpoint = "/home";
                      mountOptions = [
                        "compress=zstd"
                        "noatime"
                      ];
                    };
                    "@nix" = {
                      mountpoint = "/nix";
                      mountOptions = [
                        "compress=zstd"
                        "noatime"
                      ];
                    };
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
