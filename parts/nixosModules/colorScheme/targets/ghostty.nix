###################################################
# colorScheme target: Ghostty's built-in theme named by the scheme
###################################################
{
  lib,
  config,
  options,
  ...
}:
let
  cfg = config.nixify.colorScheme;
  enable = cfg.targets.ghostty.enable;
in
{
  options.nixify.colorScheme.targets.ghostty.enable =
    lib.options.mkEnableOption "the colorScheme's matching built-in theme in Ghostty";

  # the ghostty aspect may not be imported on this host, in which case its
  # option is undeclared and there is nothing to theme
  config = lib.mkMerge [
    (lib.optionalAttrs (options ? nixify.aspect.programs.ghostty) {
      nixify.aspect.programs.ghostty.settings = lib.modules.mkIf (enable && cfg.ghosttyTheme != null) {
        theme = cfg.ghosttyTheme;
      };
    })

    {
      warnings = lib.optional (enable && cfg.palette != null && cfg.ghosttyTheme == null) "nixify.colorScheme.targets.ghostty: this colorScheme names no Ghostty theme, so Ghostty keeps its own.";
    }
  ];
}
