import ../../lib/home-feature.nix {
  category = "dev";
  name = "podman";
  description = "podman with docker/docker-compose shims";
  home = ./home.nix;
}
