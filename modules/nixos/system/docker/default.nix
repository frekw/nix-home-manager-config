{
  lib,
  config,
  user,
  pkgs,
  ...
}:
{
  options.modules.system.docker.enable = lib.mkEnableOption "Docker";

  config = lib.mkIf config.modules.system.docker.enable {

    virtualisation.docker = {
      enable = true;
      package = pkgs.docker;
    };

    home-manager.users.${user.username} = {
      home.packages = [ pkgs.docker-compose ];
    };
  };
}
