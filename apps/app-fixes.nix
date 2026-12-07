# app-fixes.nix

{
  nixpkgs.overlays = [
    # fix for Kdenlive crash under GNOME
    # ## https://github.com/NixOS/nixpkgs/issues/469503
    (final: prev: {
      kdePackages = prev.kdePackages.overrideScope (
        kfinal: kprev: {
          kdenlive = prev.symlinkJoin {
            inherit (kprev.kdenlive)
              pname
              version
              meta
              passthru
              ;
            name = "kdenlive-crashfix";
            paths = [ kprev.kdenlive ];
            nativeBuildInputs = [ prev.makeWrapper ];
            postBuild = ''
              wrapProgram $out/bin/kdenlive \
                --prefix XDG_DATA_DIRS : "${prev.gtk3}/share/gsettings-schemas/${prev.gtk3.name}"
            '';
          };
        }
      );
    })

    # OnlyOffice font fix
    (final: prev: {
      onlyoffice-desktopeditors = prev.buildFHSEnv (
        prev.onlyoffice-desktopeditors.passthru.args
        // {
          extraBuildCommands =
            (prev.onlyoffice-desktopeditors.passthru.args.extraBuildCommands or "")
            + ''
              rm -rf "$out/usr/share/fonts"
              mkdir -p "$out/usr/share/fonts"
            '';
          extraBwrapArgs = (prev.onlyoffice-desktopeditors.passthru.args.extraBwrapArgs or [ ]) ++ [
            "--ro-bind"
            "/usr/share/fonts" # If you only enabled fontDir.enable = true; add /run/current-system/sw/share/X11/fonts instead
            "/usr/share/fonts"
          ];
        }
      );
    })

    # Fix vmware-modules missing kmodigest .ko.cer certificates in NixOS 26.11
    # nixpkgs aggregateModules merges <module>.ko.cer into modules.cer, but vmware-modules
    # installs vmmon.ko / vmnet.ko directly without invoking Kbuild's cmd_sign (kmodigest).
    (final: prev: {
      kernelPackagesExtensions = (prev.kernelPackagesExtensions or [ ]) ++ [
        (kfinal: kprev: {
          vmware = kprev.vmware.overrideAttrs (old: {
            postFixup = (old.postFixup or "") + ''
              for mod in "$out"/lib/modules/*/misc/*.ko; do
                if [ ! -e "$mod.cer" ]; then
                  ${final.lib.getExe final.buildPackages.kmodigest} "$mod"
                fi
              done
            '';
          });
        })
      ];
    })
  ];
}
