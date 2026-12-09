###################################################
# Hyprland Wayland compositor from the hyprland flake input (the version
# pinned in flake.nix), started through UWSM, with portals, utilities,
# and user config for NixOS
###################################################
{
  config,
  lib,
  pkgs,
  options,
  username,
  inputs',
  ...
}:
let
  hyprland-session = pkgs.writeShellApplication {
    name = "hyprland-session";
    runtimeInputs = [ config.programs.uwsm.package ];
    text = ''
      exec uwsm start -e -D Hyprland hyprland.desktop
    '';
  };
in
{
  config = lib.mkMerge [
    {
      # Hyprland and its portal from the hyprland flake input, kept in step
      programs.hyprland = {
        enable = true;
        withUWSM = true;
        package = inputs'.hyprland.packages.hyprland;
        portalPackage = inputs'.hyprland.packages.xdg-desktop-portal-hyprland;
      };

      # Prebuilt Hyprland for the flake input's package, instead of compiling it
      nix.settings = {
        substituters = [ "https://hyprland.cachix.org" ];
        trusted-substituters = [ "https://hyprland.cachix.org" ];
        trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
      };

      environment.systemPackages = with pkgs; [
        hyprland-session
        brightnessctl
        playerctl
        wl-clipboard
        xkeyboard-config
      ];

      fonts.packages = with pkgs; [
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
      ];

      environment.sessionVariables = {
        NIXOS_OZONE_WL = "1";
        QT_QPA_PLATFORMTHEME = "xdgdesktopportal";
      };

      # Hyprland's portal has no file chooser; its portals.conf falls back to gtk.
      # Not forced, so the hyprland portal the module adds stays.
      xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
      services.gnome.gnome-keyring.enable = true;

      # hyprland-portals.conf lists only hyprland and gtk, and neither serves
      # the Secret portal. Defining this replaces that file for the session.
      xdg.portal.config.hyprland = {
        default = [
          "hyprland"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
      };

      hjem.users.${username}.xdg.config.files = {
        # A writable copy, so script/config-watch.sh can write edits into it
        # between rebuilds; a rebuild puts the repo's version back.
        "hypr/hyprland.lua" = {
          type = "copy";
          source = ./hyprland.lua;
          permissions = "0644";
          clobber = true;
        };
      };
    }

    # xremap build for input/mac-shortcuts, only on hosts that import it
    (lib.optionalAttrs (options ? nixify.aspect.input.mac-shortcuts) {
      nixify.aspect.input.mac-shortcuts.xremap.package = pkgs.xremap.hyprland;
    })
  ];
}
