# Headless machine I administer over SSH (naus).
{ config, lib, ... }:
let
  on = lib.mkDefault true;
in
{
  options.modules.profiles.server.enable = lib.mkEnableOption "server profile";

  config = lib.mkIf config.modules.profiles.server.enable {
    modules = {
      dev.github.enable = on;
      programs.zsh.enable = on;
    };
  };
}
