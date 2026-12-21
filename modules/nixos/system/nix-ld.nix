{ lib, config, ... }:
{
  options.modules.system.nix-ld.enable = lib.mkEnableOption "nix-ld (needed for pants)";

  config = lib.mkIf config.modules.system.nix-ld.enable {
    # needed for pants
    programs.nix-ld.enable = true;
  };
}
