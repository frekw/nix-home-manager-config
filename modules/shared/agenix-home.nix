# Home-manager defaults for agenix, shared by every user (see ./default.nix).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  home = config.home.homeDirectory;

  # agenix's mount script decrypts each secret with
  #   (umask u=r; age --decrypt ... -o "$path.tmp" ...); chmod; mv "$path.tmp" "$path"
  # and never removes a leftover "$path.tmp" first. If a run is killed between
  # the decrypt and the mv, that read-only .tmp stays behind and every later run
  # dies with "permission denied". On darwin, launchd then restarts the agent
  # every ~10s forever, and the secrets after the broken one are never
  # decrypted. Still unfixed upstream as of ryantm/agenix@60b6a60 (2026-11-27).
  #
  # agenix only calls age through `age.package`, so wrap it to delete the
  # -o target before decrypting.
  ageReplacingOutput = pkgs.writeShellApplication {
    name = "age";
    text = ''
      out=""
      prev=""
      for arg in "$@"; do
        case "$prev" in
          -o | --output) out="$arg" ;;
        esac
        prev="$arg"
      done
      if [ -n "$out" ]; then
        rm -f -- "$out"
      fi
      exec ${lib.getExe pkgs.age} "$@"
    '';
  };
in
{
  age.package = ageReplacingOutput;

  # Same identities as the system-level agenix (see ./default.nix).
  age.identityPaths = [
    "${home}/.config/age/identity.txt"
    "${home}/.ssh/id_ed25519"
  ];
}
