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
      openFirewall = lib.options.mkOption {
        type = lib.types.bool;
        default = false;
        description = "open TCP 24800 so clients can reach this machine when it is the Deskflow server";
      };
    };
  };

  config = {
    environment.systemPackages = [ pkgs.deskflow ];

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ 24800 ];
  };
}
