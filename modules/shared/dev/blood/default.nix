{
  pkgs,
  config,
  lib,
  user,
  options,
  ...
}:
let
  cfg = config.modules.dev.blood;
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
in
{
  options.modules.dev.blood = {
    enable = lib.mkEnableOption "Blood language compiler, editor support, and agent skill";
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      # The prebuilt Linux `blood` binary must stay unmodified so its image hash
      # matches the bundled `std-store/sysroot.k2`; nix-ld runs it directly.
      (lib.optionalAttrs (options.programs ? nix-ld) {
        programs.nix-ld.enable = true;
      })

      {
        home-manager.users.${user.username} = lib.mkMerge [
          {
            home.packages = [ pkgs.blood ];
          }

          (lib.mkIf config.modules.programs.vscode.enable {
            programs.vscode.profiles.default.extensions = [ pkgs.blood.vscodeExtension ];
          })

          (lib.mkIf config.modules.programs.neovim.enable {
            programs.neovim.plugins = [ pkgs.blood.nvimPlugin ];
          })

          (lib.mkIf config.modules.dev.zed.enable (
            lib.mkMerge [
              {
                programs.zed-editor.extraPackages = [ pkgs.blood ];
              }
              (lib.optionalAttrs isDarwin {
                home.file."Library/Application Support/Zed/extensions/installed/blood".source =
                  pkgs.blood.zedExtension;
              })
              (lib.optionalAttrs isLinux {
                xdg.dataFile."zed/extensions/installed/blood".source = pkgs.blood.zedExtension;
              })
            ]
          ))

          (lib.mkIf config.modules.env.ai.enable {
            programs.claude-code.skills.blood = pkgs.blood.skill;
            home.file.".config/opencode/skills/blood".source = pkgs.blood.skill;
            home.file.".pi/agent/skills/blood".source = pkgs.blood.skill;
          })
        ];
      }
    ]
  );
}
