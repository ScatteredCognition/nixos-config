# default.nix
{ pkgs, lib, ... }:

let
  libfprint-cs9711 = pkgs.libfprint.overrideAttrs (oldAttrs: {
    pname = "libfprint-cs9711";
    version = "git";

    src = pkgs.fetchFromGitHub {
      owner = "danielrod36";
      repo = "libfprint-CS9711";
      rev = "e9248b7d50a3c4e80c416efe621a44783249beff";
      hash = "sha256-b7+IqGmJSC3g5FCYWbvE1DDyIBLlTQRbEN6wwOV/tVY=";
    };

    # danielrod36 fork doesn't need this
    # Set rescan delay to 1500ms from 250ms default
    # https://github.com/mmhfarooque/chipsailing-cs9711-fingerprint-linux
    # postPatch = (oldAttrs.postPatch or "") + ''
    #   sed -i 's/#define CS9711_DEFAULT_RESET_SLEEP.*/#define CS9711_DEFAULT_RESET_SLEEP  1500/' \
    #     libfprint/drivers/cs9711/cs9711.c
    # '';

    nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [
      pkgs.opencv
      pkgs.cmake
      pkgs.doctest
    ];
  });
in
{
  services.fprintd = {
    enable = lib.mkDefault true;
    package = pkgs.fprintd.override { libfprint = libfprint-cs9711; };
  };

  services.udev.packages = [ libfprint-cs9711 ];
}
