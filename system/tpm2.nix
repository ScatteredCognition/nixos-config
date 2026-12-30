# tpm2.nix
{ config, lib, ... }:

{
  security.tpm2 = {
    enable = lib.mkDefault true; # loads tpm2-tools and udev rules
    pkcs11.enable = lib.mkDefault true; # exposes TPM2 via PKCS#11, used by some enrollment tools
    tctiEnvironment.enable = lib.mkDefault true; # sets TPM2TOOLS_TCTI env var system-wide
  };

  # Allow systemd-cryptsetup's tpm2-measure-pcr=yes to extend PCR 15 under Limine
  # (upstream systemd-pcrextend.socket gates on ConditionSecurity=measured-os and
  # systemd-cryptsetup skips volume-key measurement without systemd-stub unless SYSTEMD_FORCE_MEASURE=1)
  boot.initrd.systemd =
    lib.mkIf (config.security.tpm2.enable && config.boot.initrd.systemd.tpm2.enable) {
      sockets."systemd-pcrextend" = {
        overrideStrategy = "asDropin";
        before = [ "cryptsetup-pre.target" ];
        unitConfig.ConditionSecurity = "";
      };
      services."systemd-pcrextend@" = {
        overrideStrategy = "asDropin";
        serviceConfig.Environment = "SYSTEMD_FORCE_MEASURE=1";
      };
      services."systemd-cryptsetup@cryptroot" = {
        overrideStrategy = "asDropin";
        serviceConfig.Environment = "SYSTEMD_FORCE_MEASURE=1";
      };
    };
}
