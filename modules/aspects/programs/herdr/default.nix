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
  json = pkgs.formats.json { };

  coreSettings = {
    shell = [ (lib.getExe config.users.users.${username}.shell) ];
  };

  appSettings = {
    zoom = 1.0;
    sounds.enabled = true;
    font_ligatures = true;
    minimum_contrast = 1.0;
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

    # Writable so Herdr's own settings window can save; hjem only rewrites it
    # when the settings above change.
    "herdr-app/settings.json" = {
      type = "copy";
      value = appSettings;
      generator = json.generate "settings.json";
      permissions = "0644";
      clobber = true;
    };
  };
}
