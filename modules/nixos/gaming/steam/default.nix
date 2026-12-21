{
  lib,
  config,
  ...
}:
{
  options.modules.gaming.steam.enable = lib.mkEnableOption "Steam";

  config = lib.mkIf config.modules.gaming.steam.enable {
    programs.steam = {
      enable = true;
    };
  };
}
