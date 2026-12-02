###################################################
# Karousel: scrollable (niri-style) tiling for KWin
#
# Add-on to `desktopManager/plasma`. A KWin script,
# so no extra daemon; its shortcuts appear under
# KWin in System Settings.
###################################################
{ pkgs, ... }: {
  environment.systemPackages = [ pkgs.kdePackages.karousel ];

  # Enabled through the system-wide KConfig layer, since KWin keeps
  # rewriting ~/.config/kwinrc; a user kwinrc entry still wins.
  environment.etc."xdg/kwinrc".text = ''
    [Plugins]
    karouselEnabled=true
  '';
}
