{ pkgs, ... }:
{
  home.packages = with pkgs; [
    bash
    fd
    graphviz
    grpcurl
    httpie
    jq
    kube-context-switch
    nixfmt
    ripgrep
    syb-cli
    tree
    yarn
    yq-go
  ];
}
