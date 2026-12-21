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

  # The agenix CLI with this repo's defaults:
  # - decrypts with the host's post-quantum identity unless -i/--identity is
  #   given (upstream only falls back to ~/.ssh/id_{rsa,ed25519});
  # - finds secrets/agenix-rules.nix from anywhere in the repo, not only from
  #   secrets/ and below. Secret paths stay relative to secrets/
  #   (agenix -e cf-tf/api-key.age).
  agenixCli = pkgs.writeShellApplication {
    name = "agenix";
    runtimeInputs = [ pkgs.git ];
    text = ''
      identity="$HOME/.config/age/identity.txt"
      has_identity=0
      for arg in "$@"; do
        case "$arg" in
          -i | --identity) has_identity=1 ;;
        esac
      done
      if [ "$has_identity" = 0 ] && [ -r "$identity" ]; then
        set -- -i "$identity" "$@"
      fi

      if [ -z "''${AGENIX_RULES:-}" ]; then
        top=$(git rev-parse --show-toplevel 2>/dev/null || true)
        if [ -n "$top" ] && [ -f "$top/secrets/agenix-rules.nix" ]; then
          export AGENIX_RULES="$top/secrets/agenix-rules.nix"
        fi
      fi

      exec ${agenix.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/agenix "$@"
    '';
  };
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
  # secrets/recipients/<host>.txt. Secrets are encrypted only to those keys
  # (and the recovery key in 1Password), never to SSH keys: age can't mix
  # post-quantum and classic recipients in one file.
  age.identityPaths = [ "${homeDirectory}/.config/age/identity.txt" ];

  home-manager.users.${user.username}.home = {
    inherit (user) username;
    inherit homeDirectory;
    stateVersion = lib.mkDefault "23.11";
    sessionVariables.EDITOR = "nvim";
  };

  environment.systemPackages = with pkgs; [
    agenixCli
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
