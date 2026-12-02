###################################################
# swaybg Wayland wallpaper systemd user service for NixOS
###################################################
{ pkgs, ... }: {
  systemd.user.services."swaybg" = {
    name = "swaybg.service";
    description = "Wallpaper tool for Wayland compositors";

    # Tied to the session, not a compositor: niri-session and UWSM (Hyprland)
    # both bring up graphical-session.target once the compositor is ready.
    unitConfig = {
      After = "graphical-session.target";
      PartOf = "graphical-session.target";
    };

    serviceConfig = {
      ExecStart = "${pkgs.swaybg}/bin/swaybg -m fill -i ${./wallpapers/fuji.jpg}";
      Restart = "on-failure";
    };

    wantedBy = [ "graphical-session.target" ];
  };
}
