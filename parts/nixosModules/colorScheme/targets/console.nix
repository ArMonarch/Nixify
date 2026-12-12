###################################################
# colorScheme target: the virtual console's 16 colors from the palette
###################################################
{ config, lib, ... }:
let
  cfg = config.nixify.colorScheme;
in
{
  options.nixify.colorScheme.targets.console.enable =
    lib.options.mkEnableOption "the colorScheme palette on the virtual console";

  config = lib.modules.mkIf (cfg.targets.console.enable && cfg.palette != null) {
    console.colors = with cfg.palette; [
      base00
      base08
      base0B
      base0A
      base0D
      base0E
      base0C
      base05
      base03
      base08
      base0B
      base0A
      base0D
      base0E
      base0C
      base07
    ];
  };
}
