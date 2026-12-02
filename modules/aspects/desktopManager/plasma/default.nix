###################################################
# KDE Plasma 6 desktop environment configuration for NixOS
#
# Stripped to the shell plus Dolphin, Spectacle,
# Okular and Ark. Only the module's optional
# packages can be excluded; its required set
# (kwin, plasma-workspace, baloo, ...) always ships.
###################################################
{
  lib,
  options,
  pkgs,
  ...
}: {
  config = lib.mkMerge [
    {
      services.desktopManager.plasma6 = {
        enable = true;

        # Pure Qt 6: drops the Qt 5 breeze/integration/KIO shims.
        enableQt5Integration = false;
      };

      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        # apps covered elsewhere (ghostty, zed, mpv, browsers) or unused
        konsole
        kate
        ktexteditor
        elisa
        gwenview
        khelpcenter
        krdp
        qrca # QR scanner, pulled in by networkmanager

        # dolphin extras: baloo info panel, git/svn/dropbox plugins
        baloo-widgets
        dolphin-plugins

        # shell extras
        aurorae # classic window decoration engine, breeze doesn't need it
        plasma-browser-integration
        plasma-workspace-wallpapers
        plasma-keyboard # touch keyboard
        qtvirtualkeyboard
        qttools # only exposes qdbus on PATH
        discover

        # X11 session. Its "Plasma (X11)" entry stays in the session
        # list (plasma-workspace ships it) but won't start; use Wayland.
        kwin-x11
      ];

      environment.corePackages = with pkgs; [
        libnotify
        wl-clipboard
      ];

      # Services the module turns on with mkDefault.
      programs.kde-pim.enable = false; # akonadi, kmail, kontact
      services.orca.enable = false; # screen reader
      services.geoclue2.enable = false; # night light then needs manual times
      services.fwupd.enable = false; # firmware updates; also keeps discover out

      # Dr. Konqi hooks every coredump; coredumpctl is enough.
      systemd.services."drkonqi-coredump-processor@".wantedBy = lib.mkForce [];

      # Baloo is in the required set, so it can't be excluded; switch its
      # indexer off by default instead. /etc/xdg is the system-wide KConfig
      # layer, so ~/.config/baloofilerc still wins if it's turned back on.
      environment.etc."xdg/baloofilerc".text = ''
        [Basic Settings]
        Indexing-Enabled=false
      '';
    }

    # xremap build for input/mac-shortcuts, only on hosts that import it
    (lib.optionalAttrs (options ? nixify.aspect.input.mac-shortcuts) {
      nixify.aspect.input.mac-shortcuts.xremap.package = pkgs.xremap.kde;
    })
  ];
}
