{ pkgs, fonts, ... }:
{
  # COSMIC used to provide the system-wide "default" cursor theme. Without
  # one, apps fall back to the X11 core cursors (the blocky link hand).
  # dotIcons (on by default) writes ~/.icons/default, which covers the
  # compositor and anything started outside a login shell.
  home.pointerCursor = {
    enable = true;
    # https://github.com/ful1e5/apple_cursor; "macOS-White" is the light variant.
    package = pkgs.apple-cursor;
    name = "macOS";
    size = 24;
    gtk.enable = true;
  };

  gtk = {
    enable = true;
    # Noctalia's launcher, dock and taskbar also follow this (it reads the
    # org.gnome.desktop.interface icon-theme key, then gtk settings.ini).
    iconTheme = {
      package = pkgs.colloid-icon-theme;
      name = "Colloid-Dark";
    };
    font = {
      package = fonts.packages.${pkgs.stdenv.hostPlatform.system}.berkeley-mono;
      name = "BerkeleyMono-Regular";
    };

    gtk4 = {
      theme = {
        name = "Adwaita Dark";
      };
    };
  };
}
