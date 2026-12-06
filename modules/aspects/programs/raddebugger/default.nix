###################################################
# RAD Debugger for NixOS
#
# Native graphical debugger, shipped with radbin
# and radlink.
###################################################
{ self', ... }: {
  # Built in parts/pkgs/raddbg from the commit pinned in flake.nix.
  environment.systemPackages = [ self'.packages.raddebugger ];
}
