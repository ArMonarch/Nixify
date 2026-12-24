###################################################
# Niri Wayland compositor with portals, utilities, and user config for NixOS
###################################################
{
  lib,
  options,
  pkgs,
  username,
  ...
}:
{
  config = lib.mkMerge [
    {
      programs.niri = {
        enable = true;
        useNautilus = false;
      };

      environment.systemPackages = with pkgs; [
        brightnessctl
        playerctl
        wl-clipboard
        xkeyboard-config
        xwayland-satellite
      ];

      fonts.packages = with pkgs; [
        noto-fonts # Latin, Devanagari and the other non-CJK scripts
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        noto-fonts-color-emoji
      ];

      # Generic families resolve to Noto. The CJK entry is the JP one, so Han
      # characters shared between languages take their Japanese forms.
      fonts.fontconfig.defaultFonts = {
        sansSerif = [
          "Noto Sans"
          "Noto Sans CJK JP"
          "Noto Sans Devanagari"
        ];
        serif = [
          "Noto Serif"
          "Noto Serif CJK JP"
          "Noto Serif Devanagari"
        ];
        monospace = [
          "Noto Sans Mono"
          "Noto Sans Mono CJK JP"
        ];
        emoji = [ "Noto Color Emoji" ];
      };

      environment.sessionVariables = {
        XDG_CURRENT_DESKTOP = "niri";
        XDG_SESSION_TYPE = "wayland";
        XDG_SESSION_DESKTOP = "niri";
        QT_QPA_PLATFORMTHEME = "xdgdesktopportal";
        # nixpkgs' Chromium and Electron wrappers run natively on Wayland, not Xwayland
        NIXOS_OZONE_WL = "1";
      };

      xdg.portal = {
        enable = true;
        extraPortals = lib.mkForce (
          with pkgs;
          [
            xdg-desktop-portal-gtk
            xdg-desktop-portal-gnome
          ]
        );
        # gtk handles everything except screen capture, which needs gnome (niri
        # implements Mutter's ScreenCast API). Forced because 26.05's upstream
        # niri module defines its own defaults.
        config = {
          common.default = [ "gtk" ];
          niri = {
            default = lib.mkForce [ "gtk" ];
            "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "gtk" ];
            "org.freedesktop.impl.portal.ScreenCast" = lib.mkForce [ "gnome" ];
            "org.freedesktop.impl.portal.Screenshot" = lib.mkForce [ "gnome" ];
            "org.freedesktop.impl.portal.RemoteDesktop" = lib.mkForce [ "gnome" ];
          };
        };
      };

      hjem.users.${username}.xdg.config.files = {
        # A writable copy, so script/config-watch.sh can write edits into it
        # between rebuilds; a rebuild puts the repo's version back.
        "niri/config.kdl" = {
          type = "copy";
          source = ./niri_config.kdl;
          permissions = "0644";
          clobber = true;
        };
      };
    }

    # xremap build for input/mac-shortcuts, only on hosts that import it
    (lib.optionalAttrs (options ? nixify.aspect.input.mac-shortcuts) {
      nixify.aspect.input.mac-shortcuts.xremap.package = pkgs.xremap.niri;
    })
  ];
}
