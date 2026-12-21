{
  pkgs,
  lib,
  user,
  agenix,
  ...
}:
let
  homeDirectory =
    if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${user.username}" else "/home/${user.username}";
in
{
  imports = [
    ./dev
    ./env
    ./profiles
    ./programs
  ];

  home-manager.sharedModules = [
    agenix.homeManagerModules.default
    ./agenix-home.nix
  ];

  # Each host has its own post-quantum age identity (age-keygen -pq), made on
  # that host and never copied off it; its public key is in
  # secrets/recipients/<host>.txt. The SSH key is only here until every secret
  # is re-encrypted to the post-quantum keys. agenix skips paths that don't
  # exist, so a host without its identity yet still decrypts with the SSH key.
  # (age can't encrypt one file to both kinds of key, so each secret is
  # readable by one kind or the other, never both.)
  age.identityPaths = [
    "${homeDirectory}/.config/age/identity.txt"
    "${homeDirectory}/.ssh/id_ed25519"
  ];

  home-manager.users.${user.username}.home = {
    inherit (user) username;
    inherit homeDirectory;
    stateVersion = lib.mkDefault "23.11";
    sessionVariables.EDITOR = "nvim";
  };

  environment.systemPackages = with pkgs; [
    agenix.packages."${pkgs.stdenv.hostPlatform.system}".default
    backblaze-b2

    colmena

    git
    neovim

    # archives
    zip
    xz
    zstd
    unzip
    p7zip
    gnutar

    # Text Processing
    # Docs: https://github.com/learnbyexample/Command-line-text-processing
    gnugrep # GNU grep, provides `grep`/`egrep`/`fgrep`
    gnused # GNU sed, very powerful(mainly for replacing text in files)
    gawk # GNU awk, a pattern scanning and processing language
    jq # A lightweight and flexible command-line JSON processor
    yq

    # networking
    wget
    curl

    # misc
    which
    tree
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ user.username ];
  };

  nix.optimise = {
    # Manual optimise storage: nix-store --optimise
    # https://nixos.org/manual/nix/stable/command-ref/conf-file.html#conf-auto-optimise-store
    automatic = true;
  };

  nix.gc = {
    automatic = lib.mkDefault true;
    options = lib.mkDefault "--delete-older-than 7d";
  };
}
