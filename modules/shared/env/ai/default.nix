{
  pkgs,
  lib,
  config,
  user,
  ...
}:
let
  # Skills vendored from github.com/cursor/plugins (pstack). See claude-skills/VENDOR.md.
  claudeSkills = ./claude-skills;
  vendoredSkills = lib.mapAttrs (name: _: claudeSkills + "/${name}") (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir claudeSkills)
  );
in
{
  imports = [ ./ollama.nix ];

  options.modules.env = {
    ai = {
      enable = lib.mkEnableOption "AI tools";
      ollama.enable = lib.mkEnableOption "Local Ollama";
      skills = lib.mkOption {
        type = lib.types.attrsOf lib.types.path;
        default = { };
        description = "Skill directories shared across Claude Code, OpenCode, and Pi.";
      };
    };
  };

  config = lib.mkIf config.modules.env.ai.enable {
    modules.env.ai.skills = vendoredSkills;

    environment.systemPackages = with pkgs.unstable; [
      antigravity-ide
      opencode
      pi-coding-agent
    ];

    home-manager.users.${user.username} = {
      imports = [
        ./claude.nix
        ./opencode.nix
        ./pi.nix
      ];
    };
  };
}
