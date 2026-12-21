# Linux machine with a screen and speakers (um790). The desktop environment
# itself (umbriel) is picked per host.
{ config, lib, ... }:
let
  on = lib.mkDefault true;
in
{
  options.modules.profiles.desktop.enable = lib.mkEnableOption "Linux desktop profile";

  config = lib.mkIf config.modules.profiles.desktop.enable {
    modules = {
      system = {
        audio.enable = on;
        docker.enable = on;
        dropbox.enable = on;
        locale.enable = on;
        nix-ld.enable = on;
        vpn.enable = on;
      };
      desktop.gtk.enable = on;
      gaming.steam.enable = on;
    };
  };
}
