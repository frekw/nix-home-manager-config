{
  modulesPath,
  lib,
  pkgs,
  user,
  ...
}:
let
  hostname = "naus";
in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
    ../../modules/nixos
    ./backup.nix
    ./disk-config.nix
    ./dyndns.nix
    ./hardware-configuration.nix
    ./minecraft.nix
    ./samba.nix
    ./smartmon.nix
    ./users.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.zfs.forceImportRoot = false;

  nixpkgs.config.allowUnfree = true;

  networking.hostName = hostname;

  services.openssh.enable = true;

  environment.systemPackages = map lib.lowPrio [
    pkgs.curl
    pkgs.gitMinimal
  ];

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGdb2HLabEYCPyYyScJ9JHSQOAgbUy+phiTNZrRPd4qj fredrikw@um790"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFZ8YlOC8kdpHJkDP04fJW7Aly3lqCac1N3aouyilzQm" # m1
  ];

  system.stateVersion = "24.11";

  modules.profiles.server.enable = true;
  modules.programs.zsh.hostname-in-prompt = true;

  home-manager.users.${user.username} = {
    home.stateVersion = "24.11";
    home.packages = [ pkgs._1password-cli ];
  };
}
