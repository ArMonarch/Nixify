###################################################
# Deskflow keyboard and mouse sharing for NixOS
###################################################
{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.nixify.aspect.programs.deskflow;
in
{
  options = {
    nixify.aspect.programs.deskflow = {
      server.autoStart = lib.options.mkOption {
        type = lib.types.bool;
        default = false;
        description = "start the Deskflow server with the graphical session, as a systemd user service";
      };
    };
  };

  config = {
    environment.systemPackages = [ pkgs.deskflow ];

    # Deskflow's port, so clients can reach this machine as the server.
    networking.firewall.allowedTCPPorts = [ 24800 ];

    # The server reads what the Deskflow app saved: screen name, port, TLS and
    # the screen layout. Set those up once in the app, then quit it so its own
    # core does not race this one (only one core runs at a time).
    systemd.user.services.deskflow-server = lib.mkIf cfg.server.autoStart {
      description = "Deskflow server, sharing this machine's keyboard and mouse";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];

      # Not set up in the app yet: skip quietly rather than fail in a loop.
      unitConfig.ConditionPathExists = "%h/.config/Deskflow/Deskflow.conf";

      serviceConfig = {
        ExecStart = "${lib.getExe' pkgs.deskflow "deskflow-core"} server";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
  };
}
