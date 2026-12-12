###################################################
# colorScheme target: fish's syntax highlighting and pager colors from the
# palette. Fish ships no theme for most schemes (Rosé Pine among them), so the
# colors are mapped from base16 rather than picked by name.
###################################################
{ config, lib, ... }:
let
  cfg = config.nixify.colorScheme;

  # fish variable -> color, in fish's `set_color` syntax
  colors = with cfg.palette; {
    fish_color_normal = base05;
    fish_color_command = base0D;
    fish_color_keyword = base0E;
    fish_color_param = base05;
    fish_color_option = base0C;
    fish_color_quote = base0B;
    fish_color_redirection = base0C;
    fish_color_operator = base0C;
    fish_color_escape = base0C;
    fish_color_end = base09;
    fish_color_error = base08;
    fish_color_comment = base03;
    fish_color_autosuggestion = base03;
    fish_color_selection = "--background=${base02}";
    fish_color_search_match = "--background=${base02}";
    fish_color_history_current = "--bold";
    fish_color_valid_path = "--underline";
    fish_color_cancel = "-r";
    fish_color_cwd = base0B;
    fish_color_cwd_root = base08;
    fish_color_user = base0B;
    fish_color_host = base0D;
    fish_color_host_remote = base0A;
    fish_color_status = base08;
    fish_pager_color_prefix = "${base0D} --bold";
    fish_pager_color_completion = base05;
    fish_pager_color_description = base03;
    fish_pager_color_progress = base03;
    fish_pager_color_selected_background = "--background=${base02}";
  };
in
{
  options.nixify.colorScheme.targets.fish.enable =
    lib.options.mkEnableOption "the colorScheme palette as fish's colors";

  # /etc/fish/config.fish runs after fish's default theme and after the user's
  # conf.d, so these globals win over both, fish_frozen_theme.fish included.
  config = lib.modules.mkIf (cfg.targets.fish.enable && cfg.palette != null) {
    programs.fish.interactiveShellInit = lib.concatStrings (
      lib.mapAttrsToList (name: value: "set --global ${name} ${value}\n") colors
    );
  };
}
