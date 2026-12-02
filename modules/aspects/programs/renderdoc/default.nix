###################################################
# RenderDoc graphics debugger for NixOS
###################################################
{ inputs', ... }: {
  environment.systemPackages = [ inputs'.nixpkgs-unstable.legacyPackages.renderdoc ];

  environment.pathsToLink = [ "/share/vulkan" ];
}
