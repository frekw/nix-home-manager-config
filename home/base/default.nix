{
  config,
  pkgs,
  agenix,
  ...
}:
{
  imports = [
    ./neovim
    ./tmux
    ./vscode
    ./alacritty.nix
    ./build-tools.nix
    ./cloud.nix
    ./firefox.nix
    ./fonts.nix
    ./git.nix
    ./js.nix
    ./kitty.nix
    ./rio.nix
    ./ssh.nix
    ./wezterm.nix
  ];

  xdg = {
    enable = true;
  };

  programs.direnv = {
    enable = true;
    package = pkgs.unstable.direnv;

    nix-direnv = {
      enable = true;
      package = pkgs.unstable.nix-direnv;
    };
  };

  programs.go = {
    enable = true;
  };

  # programs.gpg = { enable = true; };

  programs.java = {
    enable = true;
  };
  # Fix JAVA_HOME for zsh
  programs.zsh = {
    initContent = ''
      export JAVA_HOME="${config.home.sessionVariables.JAVA_HOME}"
    '';
  };

  programs.ncspot = {
    enable = true;
  };

  programs.opam = {
    enable = false;
    enableZshIntegration = true;
    package = pkgs.opam;
  };

  programs.sbt = {
    enable = true;
  };

  home.packages = with pkgs; [
    audacity
    bash
    clang-tools
    elixir
    fd
    ffmpeg
    gopls
    go-outline
    ginkgo
    graphviz
    grpcurl
    httpie
    jq
    keybase
    unstable.ladybird
    nixfmt
    python3
    ripgrep
    ruby
    scala
    unstable.slack
    syb-cli
    kube-context-switch
    tree
    yarn
    yq-go
    yt-dlp
    zlib
  ];
}
