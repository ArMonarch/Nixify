{ username, ... }: {
  # A UTM guest (QEMU backend) on an Apple Silicon Mac (mitchellh/nixos-config
  # style), switched from macOS with the Makefile at the repo root; see
  # `make help`. UTM itself comes from Homebrew: `brew install --cask utm`.
  imports = [
    ./clipboard.nix # Mac <-> VM copy and paste
    ./fs.nix
    ./hardware.nix
    ./user.nix # includes the hjem home setup
  ];

  # SPICE guest daemon: the host side of the clipboard agent in clipboard.nix.
  services.spice-vdagentd.enable = true;

  # QEMU guest agent: clean shutdown, guest info, fs freeze for snapshots.
  services.qemuGuest.enable = true;

  # The VM sits behind UTM's shared (NAT) network, reachable only from the Mac.
  networking.firewall.enable = false;

  # what the colorScheme themes; each target is off until enabled here
  nixify.colorScheme.targets = {
    console.enable = true;
    btop.enable = true;
    fish.enable = true;
    ghostty.enable = true;
    hyprland.enable = true;
  };

  # `make vm/deploy` runs these two over ssh with no terminal for a password
  # prompt; every other sudo still asks.
  security.sudo.extraRules = [
    {
      users = [ username ];
      commands = [
        {
          command = "/run/current-system/sw/bin/rsync";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/nixos-rebuild";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # No NixOS default font set (on by default with niri); aspects add the fonts.
  fonts.enableDefaultPackages = false;

  time.timeZone = "Asia/Kathmandu";

  # The release of the first install; leave it alone.
  system.stateVersion = "26.11";
}
