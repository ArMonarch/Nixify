{ ... }: {
  # fs, hardware and user are compulsory per host; every other setting here
  # is a host-specific tweak on an aspect's defaults.
  imports = [
    ./fs.nix
    ./hardware.nix
    ./user # includes the hjem home setup
  ];

  networking.firewall.enable = true;

  # what the colorScheme themes; each target is off until enabled here
  nixify.colorScheme.targets = {
    console.enable = true;
    btop.enable = true;
    fish.enable = true;
    ghostty.enable = true;
    hyprland.enable = true;
  };

  nixify.aspect.programs.ghostty.font = "jetbrains";

  # No NixOS default font set (on by default with niri); aspects add the fonts.
  fonts.enableDefaultPackages = false;

  hardware.nvidia = {
    prime.intelBusId = "PCI:0:2:0";
    prime.nvidiaBusId = "PCI:1:0:0";
  };

  hardware.enableRedistributableFirmware = true;

  time.timeZone = "Asia/Kathmandu";
  system.stateVersion = "26.11";
}
