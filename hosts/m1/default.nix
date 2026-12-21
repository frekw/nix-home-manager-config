_:
let
  hostname = "m1";
in
{
  networking.hostName = hostname;
  networking.computerName = hostname;
  system.defaults.smb.NetBIOSName = hostname;

  nixpkgs.config.allowUnfree = true;

  home-manager.backupFileExtension = "bak";

  modules.profiles.workstation.enable = true;
  modules.dev.podman.enable = true;
}
