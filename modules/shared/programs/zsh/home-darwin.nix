{
  pkgs,
  lib,
  ...
}:
{
  home.sessionVariables.SHELL = "$HOME/.nix-profile/bin/zsh";

  programs.zsh = {
    # Keep brew first in .zshrc and the macos plugin first in the plugin list.
    initContent = lib.mkOrder 999 ''
      eval $(brew shellenv)
    '';
    plugins = lib.mkBefore [
      {
        name = "macos";
        src = pkgs.fetchFromGitHub {
          owner = "joow";
          repo = "macos";
          rev = "76bb298dc0ff5c5a1c640fe8f33f09c68b9af239";
          sha256 = "13mq0dq2y7d4m5cxxj13mbplk53kgg3j3f2id89klaw28kh9jrvs";
        };
      }
    ];
  };
}
