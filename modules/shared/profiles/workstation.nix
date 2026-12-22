# Interactive machine I develop on (um790, m1).
{ config, lib, ... }:
let
  on = lib.mkDefault true;
in
{
  options.modules.profiles.workstation.enable = lib.mkEnableOption "workstation profile";

  config = lib.mkIf config.modules.profiles.workstation.enable {
    modules = {
      programs = {
        cloudflare-warp.enable = on;
        direnv.enable = on;
        firefox.enable = on;
        ghostty.enable = on;
        git.enable = on;
        media.enable = on;
        ncspot.enable = on;
        neovim.enable = on;
        nushell.enable = on;
        ssh.enable = on;
        tmux.enable = on;
        vscode.enable = on;
        zsh.enable = on;
        zsh.rebuild-aliases = on;
      };
      dev = {
        blood.enable = on;
        build-tools.enable = on;
        cloud.enable = on;
        github.enable = on;
        js.enable = on;
        languages.enable = on;
        melon-dance.enable = on;
      };
      env = {
        ai.enable = on;
        apps.enable = on;
        cli.enable = on;
        fonts.enable = on;
        work.enable = on;
        xdg.enable = on;
      };
    };
  };
}
