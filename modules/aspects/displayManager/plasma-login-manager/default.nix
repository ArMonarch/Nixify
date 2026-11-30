###################################################
# Plasma Login Manager (KDE's display manager) for NixOS
#
# Plasma's default greeter since 6.6, in place of
# SDDM. Lists every installed session (plasma,
# niri, ...).
###################################################
{
  services.displayManager.plasma-login-manager.enable = true;
}
