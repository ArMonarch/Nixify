###################################################
# Base16 colorScheme for NixOS: a host picks a palette (a colorScheme/<name>
# aspect) and turns on the targets it wants themed; every target starts off
###################################################
{ config, lib, ... }:
let
  inherit (lib.options) mkOption;
  inherit (lib.types) attrsOf nullOr str strMatching;
  inherit (lib.attrsets) attrNames filterAttrs;
  inherit (lib.strings) concatStringsSep;

  cfg = config.nixify.colorScheme;
  enabledTargets = attrNames (filterAttrs (_: target: target.enable) cfg.targets);
in
{
  imports = [
    ./targets/btop.nix
    ./targets/console.nix
    ./targets/fish.nix
    ./targets/ghostty.nix
    ./targets/hyprland.nix
  ];

  options.nixify.colorScheme.palette = mkOption {
    type = nullOr (attrsOf (strMatching "[0-9a-fA-F]{6}"));
    default = null;
    example = {
      # Tokyo Night Moon theme
      base00 = "222436";
      base01 = "1e2030";
      base02 = "2d3f76";
      base03 = "3b4261";
      base04 = "636da6";
      base05 = "828bb8";
      base06 = "aeb4d1";
      base07 = "c8d3f5";
      base08 = "ff757f";
      base09 = "ffc777";
      base0A = "ffdf77";
      base0B = "c3e88d";
      base0C = "86e1fc";
      base0D = "82aaff";
      base0E = "fca7ea";
      base0F = "c53b53";
    };
    description = "The base16 palette, base00 to base0F as rrggbb hex; a colorScheme/<name> aspect sets it.";
  };

  options.nixify.colorScheme.ghosttyTheme = mkOption {
    type = nullOr str;
    default = null;
    example = "Rose Pine";
    description = "The name of Ghostty's built-in theme that matches the palette, or null when none does.";
  };

  config.assertions = [
    {
      assertion = cfg.palette != null || enabledTargets == [ ];
      message = "nixify.colorScheme.targets (${concatStringsSep ", " enabledTargets}) need a palette: import a colorScheme/<name> aspect.";
    }
  ];
}
