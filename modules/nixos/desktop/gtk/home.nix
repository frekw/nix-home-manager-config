{ pkgs, fonts, ... }:
{
  gtk = {
    enable = true;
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
