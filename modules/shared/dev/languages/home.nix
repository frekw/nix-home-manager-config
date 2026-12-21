{ config, pkgs, ... }:
{
  programs.go = {
    enable = true;
  };

  programs.java = {
    enable = true;
  };
  # Fix JAVA_HOME for zsh
  programs.zsh = {
    initContent = ''
      export JAVA_HOME="${config.home.sessionVariables.JAVA_HOME}"
    '';
  };

  programs.sbt = {
    enable = true;
  };

  home.packages = with pkgs; [
    beamPackages.elixir
    clang-tools
    ginkgo
    go-outline
    gopls
    python3
    ruby
    scala
    zlib
  ];
}
