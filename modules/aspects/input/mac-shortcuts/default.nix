###################################################
# macOS-style Super+C/V/X/A/Z editing shortcuts. Apps that can bind
# super natively (ghostty, zed, aseprite, scrcpy) do so themselves;
# xremap covers the rest (browsers, electron, gtk), where Ctrl+C only copies.
#
# Works on niri and Plasma: xremap is built per compositor, since it
# asks the compositor which app has focus.
###################################################
{
  config,
  lib,
  pkgs,
  username,
  ...
}: let
  # These bind every Super shortcut themselves, so xremap leaves them alone.
  # Aseprite's XWayland class is "Aseprite"; the regex spares guessing its case.
  native = ["com.mitchellh.ghostty" "dev.zed.Zed" "/^[Aa]seprite$/"];

  # scrcpy binds Super+C/X/V to device copy/cut/paste, but Super+A/Z are its
  # own commands (Super+Z pauses the display), so those still go to Android.
  scrcpy = "scrcpy";

  # exact_match stops Super+Shift/Ctrl combos (compositor binds) from being eaten.
  settings = (pkgs.formats.yaml {}).generate "xremap.yaml" {
    keymap = [
      {
        name = "scrcpy: Android select all, undo and redo";
        application.only = [scrcpy];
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
        application.not = native ++ [scrcpy];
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
    ];
  };

  niri = config.programs.niri.enable;
  plasma = config.services.desktopManager.plasma6.enable;

  xremap =
    if plasma
    then pkgs.xremap.kde
    else pkgs.xremap.niri;
in {
  assertions = [
    {
      assertion = niri != plasma;
      message = "input/mac-shortcuts needs exactly one of the wayland/niri and desktopManager/plasma aspects";
    }
  ];

  # xremap reads keyboards from /dev/input and writes a virtual one to /dev/uinput.
  hardware.uinput.enable = true;
  users.users.${username}.extraGroups = ["input" "uinput"];

  # A user service: the niri build needs this session's NIRI_SOCKET and the
  # KDE build its session bus, to load the KWin script that reports focus.
  systemd.user.services.xremap = {
    description = "xremap macOS-style shortcuts";
    wantedBy = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    after = ["graphical-session.target"];
    serviceConfig = {
      ExecStart = "${lib.getExe xremap} --watch=device ${settings}";
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
