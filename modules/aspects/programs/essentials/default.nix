###################################################
# Essential command-line utilities and tools for NixOS
# (btop's theme is the colorScheme btop target)
###################################################
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    btop
    curl
    fd
    file
    ripgrep
    tldr
    wget
    yazi
    unzip
  ];
}
