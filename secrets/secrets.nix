let
  # Post-quantum age recipients (age-keygen -pq), one per file in ./recipients.
  # Each host's private key is ~/.config/age/identity.txt on that host; the
  # recovery key's is only in 1Password.
  recipient =
    name: builtins.head (builtins.match "([^\n]+)\n*" (builtins.readFile ./recipients/${name}.txt));

  m1 = recipient "m1";
  um790 = recipient "um790";
  naus = recipient "naus";

  # On every secret, so any secret can be decrypted, edited or re-encrypted
  # with it if a host is lost.
  recovery = recipient "recovery";

  workHosts = [
    m1
    um790
    recovery
  ];

  allHosts = [
    m1
    um790
    naus
    recovery
  ];

  homeHosts = [
    um790
    naus
    recovery
  ];
in
{
  "github-token.age".publicKeys = allHosts;
  "terraformrc.age".publicKeys = workHosts;
  "npmrc.age".publicKeys = workHosts;
  "grafana-token.age".publicKeys = workHosts;

  "restic/env.age".publicKeys = homeHosts;
  "restic/repo.age".publicKeys = homeHosts;
  "restic/password.age".publicKeys = homeHosts;

  "cf-tf/api-key.age".publicKeys = allHosts;
  "cf-tf/backend-config.age".publicKeys = allHosts;
  "cf-tf/zone-id.age".publicKeys = allHosts;

  "minecraft/rcon.age".publicKeys = homeHosts;

  "ai/gemini.age".publicKeys = workHosts;
}
