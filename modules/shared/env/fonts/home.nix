{
  pkgs,
  lib,
  fonts,
  ...
}:
let
  fontPkgs = fonts.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  fonts.fontconfig.enable = true;

  home.packages =
    with pkgs;
    [
      corefonts
      vista-fonts
      fira-code
      monaspace
      nerd-fonts.fira-code
      fontPkgs.berkeley-mono
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ fontPkgs.apple-fonts ];
}
