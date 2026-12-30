{
  # https://github.com/ArMonarch/Nixify
  description = "My vastly overengineered monorepo for everything NixOS";

  inputs = {
    # NixOS official source, using the nixos-26.11 branch
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    # NixOS official source, using the nixos-unstable branch
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    # defines system that this flake supports
    systems.url = "github:nix-systems/default-linux";

    # Powered by
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # for wrapping programs with their configuration
    wrappers = {
      url = "github:lassulus/wrappers";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # My neovim with wrapped configuration. Intentionally does NOT follow the
    # system nixpkgs: on nixos-26.05 neovim-unwrapped pulls an unfree build
    # input and nixvim builds its pkgs without allowUnfree, breaking eval.
    nixvim = {
      url = "github:ArMonarch/Nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nixfetch: fetch util wirtten in odin lang
    nixfetch = {
      url = "github:ArMonarch/nixfetch";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.flake-parts.follows = "flake-parts";
    };

    # home-manager alternative
    hjem = {
      url = "github:feel-co/hjem";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # firefox nightly builds flake
    firefox-nightly = {
      url = "github:nix-community/flake-firefox-nightly";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # claude code build flake
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # hyprland build flake. Intentionally does NOT follow our nixpkgs: that
    # changes the build's hash, so hyprland.cachix.org never has it and
    # Hyprland compiles locally.
    hyprland.url = "github:hyprwm/Hyprland/v0.57.2";

    # Islé: a Hyprland plugin for a floating, island-style title bar
    isle = {
      url = "github:ArMonarch/Isle";
      # the same compiler and libraries as the Hyprland that loads it
      inputs.nixpkgs.follows = "hyprland/nixpkgs";
      inputs.hyprland.follows = "hyprland";
      inputs.systems.follows = "systems";
      inputs.flake-parts.follows = "flake-parts";
    };

    # raddebugger src
    raddebugger = {
      url = "github:EpicGamesExt/raddebugger/cd41ba199bbe091d348a9b2be5a3528cb8acbff0";
      flake = false;
    };
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      # Systems for which attributes of perSystem will be built.
      systems = import inputs.systems;

      imports = [
        ./parts # Parts of the flake that are used to construct the final flake.
        ./hosts # entry point for nixos configurations for each defined hosts
      ];
    };
}
