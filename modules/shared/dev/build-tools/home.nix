{ pkgs, lib, ... }:
{
  home.packages =
    with pkgs;
    [
      cmake
      gnumake
      ninja
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pants ];
}
