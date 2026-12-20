# gnome-desktop.nix
{
  # config,
  lib,
  pkgs,
  ...
}:

{

  # Enable GDM and GNOME
  services = {
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
  };

  # Enable ibus for IME
  i18n.inputMethod = {
    enable = true;
    type = "ibus";
  };

  # Remove some stuff
  environment.gnome.excludePackages = [
    pkgs.epiphany
    pkgs.gnome-characters
  ];

  # Install some crucial GNOME extensions
  environment.systemPackages = [
    pkgs.gnomeExtensions.alphabetical-app-grid
    pkgs.gnomeExtensions.appindicator
    pkgs.gnomeExtensions.caffeine
    pkgs.gnomeExtensions.legacy-gtk3-theme-scheme-auto-switcher
  ]

  # Extra thumbnailers (video/audio/image thumbnailing is handled by GNOME 51 defaults)
  ++ [
    pkgs.icoextract # Exe thumbnailers
    pkgs.gnome-epub-thumbnailer # Epub/Mobi thumbnailers
    pkgs.gnome-kra-ora-thumbnailer # Krita/ORA thumbnails
  ]

  # Needed for Qt app theming
  # Got this info from NixOS Matrix
  # NOTE: DO NOT replace this with NixOS's `qt = { enable = true; platformTheme = "gnome"; style = "adwaita"; };`
  # — that was tested and breaks things; the qadwaita/qgnomeplatform packages here are intentionally kept as-is and work well.
  ++ [
    # Fixes the titlebars
    pkgs.qadwaitadecorations
    pkgs.qadwaitadecorations-qt6
    # Themes the app
    pkgs.qgnomeplatform
    pkgs.qgnomeplatform-qt6
  ]

  # Add adw-gtk3 for gtk3 theming
  ++ [
    pkgs.adw-gtk3
  ]

  # Install extra apps
  ++ [
    pkgs.resources
    pkgs.refine
    pkgs.file-roller
  ];

  # Enable the GNOME extensions ootb
  programs.dconf.profiles.user.databases = [
    {
      settings = {
        # gnome-shell stuff
        "org/gnome/shell" = {
          # Show logout button at all times
          always-show-log-out = true;
          # Enable user extension support
          disable-user-extensions = false;

          # Enable the extensions via their UUIDs
          enabled-extensions = with pkgs.gnomeExtensions; [
            alphabetical-app-grid.extensionUuid
            appindicator.extensionUuid
            caffeine.extensionUuid
            legacy-gtk3-theme-scheme-auto-switcher.extensionUuid
          ];
        };

        # Enable adw-gtk3 theme
        "org/gnome/desktop/interface" = {
          gtk-theme = "adw-gtk3"; # or "adw-gtk3"
        };

        # Default settings for extensions
        "org/gnome/shell/extensions/alphabetical-app-grid" = {
          folder-order-position = lib.gvariant.mkString "start";
          sort-folder-contents = lib.gvariant.mkBoolean true;
        };

        "org/gnome/shell/extensions/appindicator" = {
          icon-opacity = lib.gvariant.mkInt32 255;
          icon-saturation = lib.gvariant.mkDouble 1.0;
        };

        # App drawer stuff
        "org/gnome/desktop/app-folders" = {
          folder-children =
            # No "Utilities" or "System" app grouping, blank list
            [ ]
            # LibreOffice group for apps
            ++ [ "LibreOffice" ];
        };

        # Defines the properties of the new LibreOffice folder
        # "org/gnome/desktop/app-folders/folders/LibreOffice" = {
        #   name = "LibreOffice";
        #   translate = false;
        #   # Groups all system-installed LibreOffice applications
        #   apps = [
        #     "startcenter.desktop"
        #     "writer.desktop"
        #     "calc.desktop"
        #     "impress.desktop"
        #     "draw.desktop"
        #     "base.desktop"
        #     "math.desktop"
        #   ];
        # };
      };
    }
  ];

}
