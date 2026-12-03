###################################################
# swaybg Wayland wallpaper systemd user service for NixOS
###################################################
{ pkgs, username, ... }: {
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
      ExecStart = pkgs.writeShellScript "swaybg" ''
        for f in /home/${username}/Pictures/Wallpapers/default.{png,jpg,jpeg}; do
          [ -e "$f" ] && ${pkgs.swaybg}/bin/swaybg -m fill -i "$f"
        done
        echo "no default.png/jpg/jpeg in /home/${username}/Pictures/Wallpapers" >&2
        exit 1
      '';
      Restart = "on-failure";
    };

    wantedBy = [ "graphical-session.target" ];
  };
}
