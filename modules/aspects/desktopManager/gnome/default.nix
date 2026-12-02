###################################################
# GNOME desktop environment configuration for NixOS
###################################################
{ pkgs, ... }: {
  services.desktopManager.gnome = {
    enable = true;
  };

  environment.corePackages = with pkgs; [
    libnotify
    wl-clipboard
  ];
}
