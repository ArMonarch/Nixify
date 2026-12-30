###################################################
# macOS-style Super+C/V/X/A/Z editing shortcuts. Apps that can bind
# super natively (ghostty, zed, aseprite, scrcpy) do so themselves;
# xremap covers the rest (browsers, electron, gtk), where Ctrl+C only copies.
#
# xremap is built per compositor, since it asks the compositor which
# app has focus; the compositor aspect (wayland/niri, wayland/hyprland,
# desktopManager/plasma) sets xremap.package to its build.
###################################################
{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  # These bind every Super shortcut themselves, so xremap leaves them alone.
  # Aseprite's XWayland class is "Aseprite"; the regex spares guessing its case.
  native = [
    "com.mitchellh.ghostty"
    "dev.zed.Zed"
    "/^[Aa]seprite$/"
  ];

  # scrcpy binds Super+C/X/V to device copy/cut/paste, but Super+A/Z are its
  # own commands (Super+Z pauses the display), so those still go to Android.
  scrcpy = "scrcpy";

  browsers = [
    "google-chrome"
    "firefox"
    "firefox-nightly"
    "org.ladybird.Ladybird"
  ];

  # exact_match stops Super+Shift/Ctrl combos (compositor binds) from being eaten.
  settings = (pkgs.formats.yaml { }).generate "xremap.yaml" {
    keymap = [
      {
        name = "scrcpy: Android select all, undo and redo";
        application.only = [ scrcpy ];
        exact_match = true;
        remap = {
          "Super-a" = "C-a";
          "Super-z" = "C-z";
          "Super-Shift-z" = "C-Shift-z";
          # Ctrl+Y is not redo everywhere on Linux; Ctrl+Shift+Z is.
          "Super-y" = "C-Shift-z";
        };
      }
      {
        name = "mac shortcuts for apps without a super binding";
        application.not = native ++ [ scrcpy ];
        exact_match = true;
        remap = {
          "Super-c" = "C-c";
          "Super-v" = "C-v";
          "Super-x" = "C-x";
          "Super-a" = "C-a";
          "Super-z" = "C-z";
          "Super-Shift-z" = "C-Shift-z";
          # Ctrl+Y is not redo everywhere on Linux; Ctrl+Shift+Z is.
          "Super-y" = "C-Shift-z";
        };
      }
      {
        # Takes Super+R from the compositor (column width) while one has focus.
        name = "browsers: reload and hard reload";
        application.only = browsers;
        exact_match = true;
        remap = {
          "Super-r" = "C-r";
          "Super-Shift-r" = "C-Shift-r";
        };
      }
    ];
  };

  cfg = config.nixify.aspect.input.mac-shortcuts;
in
{
  options.nixify.aspect.input.mac-shortcuts = {
    xremap.package = lib.options.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
      description = "xremap build for the session's compositor; set by the compositor aspect";
    };
  };

  config = {
    assertions = [
      {
        assertion = cfg.xremap.package != null;
        message = "input/mac-shortcuts needs a compositor aspect (wayland/niri, wayland/hyprland or desktopManager/plasma) to set its xremap.package";
      }
    ];

    # xremap reads keyboards from /dev/input and writes a virtual one to /dev/uinput.
    hardware.uinput.enable = true;
    users.users.${username}.extraGroups = [
      "input"
      "uinput"
    ];

    # A user service: the niri build needs this session's NIRI_SOCKET, the
    # Hyprland build its HYPRLAND_INSTANCE_SIGNATURE, and the KDE build its
    # session bus, to load the KWin script that reports focus.
    systemd.user.services.xremap = {
      description = "xremap macOS-style shortcuts";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${lib.getExe cfg.xremap.package} --watch=device ${settings}";
        Restart = "on-failure";
        RestartSec = 2;
      };
    };
  };
}
