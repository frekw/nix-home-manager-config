# A feature that is only home-manager config: an enable option under
# modules.<category>.<name> that imports `home` into the user's home-manager.
{
  category,
  name,
  home,
  description ? name,
}:
{
  config,
  lib,
  user,
  ...
}:
{
  options.modules.${category}.${name}.enable = lib.mkEnableOption description;

  config = lib.mkIf config.modules.${category}.${name}.enable {
    home-manager.users.${user.username}.imports = [ home ];
  };
}
