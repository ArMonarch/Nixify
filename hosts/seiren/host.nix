{...}: {
  # fs, hardware and user are compulsory per host; every other setting here
  # is a host-specific tweak on an aspect's defaults.
  imports = [
    ./fs.nix
    ./hardware.nix
    ./user # includes the hjem home setup
  ];

  networking.firewall.enable = true;

  # sshd for this machine only (Herdr's "add machine" over ssh to localhost):
  # it listens on loopback and the firewall stays shut, so nothing else reaches it.
  services.openssh = {
    listenAddresses = [
      {
        addr = "127.0.0.1";
        port = 22;
      }
      {
        addr = "[::1]";
        port = 22;
      }
    ];
    openFirewall = false;
  };

  # what the colorScheme themes; each target is off until enabled here
  nixify.colorScheme.targets = {
    console.enable = true;
    btop.enable = true;
    fish.enable = false;
    ghostty.enable = true;
    hyprland.enable = true;
  };

  nixify.aspect.programs.ghostty.font = "jetbrains";

  # seiren is the Deskflow server: Hyprland's portal has InputCapture (what a
  # server needs) but no RemoteDesktop (what a client needs).
  nixify.aspect.programs.deskflow.server.autoStart = true;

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
