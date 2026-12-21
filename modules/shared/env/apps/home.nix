{
  pkgs,
  lib,
  claude-desktop,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin system;
in
{
  home.packages =
    with pkgs;
    [
      keybase
      unstable.ladybird
      unstable.slack
    ]
    ++ lib.optionals isLinux [
      unstable._1password-cli
      unstable._1password-gui
      obsidian
      spotify
      claude-desktop.packages.${system}.default
    ]
    ++ lib.optionals isDarwin [
      app-launcher
      darwinPackages.obsidian
      darwinPackages.vlc
      darwinPackages.wombat
      rectangle
    ];
}
