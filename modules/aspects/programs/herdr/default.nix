###################################################
# Herdr desktop app for NixOS
###################################################
{
  lib,
  pkgs,
  config,
  username,
  ...
}:
let
  toml = pkgs.formats.toml { };

  coreSettings = {
    shell = [ (lib.getExe config.users.users.${username}.shell) ];
  };
in
{
  environment.systemPackages = [
    pkgs.herdr-desktop
  ];

  hjem.users.${username}.xdg.config.files = {
    "herdr-core/config.toml" = {
      type = "copy";
      value = coreSettings;
      generator = toml.generate "config.toml";
    };
  };
}
