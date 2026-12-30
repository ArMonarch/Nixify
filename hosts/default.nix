{
  inputs,
  lib,
  nixify-lib,
  ...
}:
let
  inherit (lib) concatLists singleton;
  inherit (nixify-lib) mkNixosSystem;

  # Specify root path for the modules. The concept is similar to modulesPath
  # that is found in nixpkgs
  modulePath = ../modules;

  aspectPaths = modulePath + /aspects; # the module that define an aspect of the confuguration

  mkModulesFor =
    host:
    {
      aspects ? [ ],
      extraModules ? [ ],
    }:
    let
      normalize =
        aspect:
        if builtins.isString aspect then
          aspectPaths + /${aspect}
        else
          throw "type of aspect must be string";
    in
    concatLists [
      (singleton ./${host}/host.nix)
      (map normalize aspects)
      extraModules
    ];
in
{
  flake.nixosConfigurations = {
    base = mkNixosSystem {
      hostname = "base";
      username = "frenzfries";
      system = "x86_64-linux";
      modules = mkModulesFor "base" { };
    };

    lunar = mkNixosSystem {
      hostname = "lunar";
      username = "frenzfries";
      system = "x86_64-linux";
      modules = mkModulesFor "lunar" {
        aspects = [
          "boot-loader/systemd-boot"
          "cpu/intel"
          "colorScheme/rose-pine"
          "desktopManager/plasma"
          "desktopManager/plasma/karousel"
          "displayManager/plasma-login-manager"
          "gpu/intel-nvidia"
          "input/mac-shortcuts"
          "kernel/zen"
          "localization"
          "programs/chrome"
          "programs/essentials"
          "programs/fish"
          "programs/firefox"
          "programs/ghostty"
          "programs/ladybird"
          "programs/nix-ld"
          "programs/nixfetch"
          "programs/raddebugger"
          "programs/renderdoc"
          "programs/mpv"
          "programs/obs-studio"
          "programs/rmpc"
          "programs/zed"
          "services/bluetooth"
          "services/mpd"
          "services/pipewire"
          "services/power"
          "security"
          "system/network"

          "nix/settings"
          "nixpkgs"
        ];
        extraModules = [
          inputs.hjem.nixosModules.default
          inputs.self.nixosModules.colorScheme
        ];
      };
    };

    seiren = mkNixosSystem {
      hostname = "seiren";
      username = "frenzfries";
      system = "x86_64-linux";
      modules = mkModulesFor "seiren" {
        aspects = [
          "boot-loader/systemd-boot"
          "cpu/intel"
          "colorScheme/rose-pine"
          "displayManager/greetd/tuigreet-hyprland"
          "gpu/intel-nvidia"
          "input/mac-shortcuts"
          "kernel/zen"
          "localization"
          "programs/chrome"
          "programs/essentials"
          "programs/fish"
          "programs/firefox"
          "programs/ghostty"
          "programs/herdr"
          "programs/ladybird"
          "programs/protonvpn"
          "programs/vicinae"
          "programs/nix-ld"
          "programs/nixfetch"
          "programs/raddebugger"
          "programs/renderdoc"
          "programs/mpv"
          "programs/obs-studio"
          "programs/rmpc"
          "programs/zed"
          "services/bluetooth"
          "services/mpd"
          "services/openssh"
          "services/pipewire"
          "services/power"
          "security"
          "system/network"
          "wayland/hyprland"
          "wayland/swaybg"

          "nix/settings"
          "nixpkgs"
        ];
        extraModules = [
          inputs.hjem.nixosModules.default
          inputs.self.nixosModules.colorScheme
        ];
      };
    };

    # UTM (QEMU backend) guest on the Mac. Minimal for now; grow it toward seiren.
    maclaurin = mkNixosSystem {
      hostname = "maclaurin";
      username = "frenzfries";
      system = "aarch64-linux";
      modules = mkModulesFor "maclaurin" {
        aspects = [
          "boot-loader/systemd-boot"
          "colorScheme/rose-pine"
          "displayManager/greetd/tuigreet-hyprland"
          "gpu/virtio"
          "input/mac-shortcuts"
          "programs/essentials"
          "programs/fish"
          "programs/firefox"
          "programs/ghostty"
          "programs/ladybird"
          "programs/vicinae"
          "programs/nix-ld"
          "programs/nixfetch"
          "security"
          "system/network"
          "wayland/hyprland"
          "wayland/swaybg"

          # keep `make vm/deploy` working: flakes, unfree (claude-code), ssh
          "nix/settings"
          "nixpkgs"
          "services/openssh"
        ];
        extraModules = [
          inputs.hjem.nixosModules.default
          inputs.self.nixosModules.colorScheme
        ];
      };
    };
  };
}
