###################################################
# Ghostty Terminal Emulator configuration for NixOs
###################################################
{
  lib,
  pkgs,
  config,
  username,
  ...
}: let
  cfg = config.nixify.aspect.programs.ghostty;

  # the nixfetch aspect may not be imported on this host, in which case its
  # option is undeclared and the fallback applies
  nixfetch = config.nixify.aspect.programs.nixfetch.enabled or false;

  keyValueSettings = {
    listsAsDuplicateKeys = true;
    mkKeyValue = lib.generators.mkKeyValueDefault {} " = ";
  };
  keyValue = pkgs.formats.keyValue keyValueSettings;
in {
  options.nixify.aspect.programs.ghostty = {
    systemWide = lib.options.mkOption {
      type = lib.types.bool;
      default = false;
      description = "install ghostty terminal emulator system wide instead as user package";
    };

    package = lib.options.mkPackageOption pkgs "ghostty" {};

    font = lib.options.mkOption {
      type = lib.types.enum [
        "jetbrains"
        "jetbrains-mono"
        "iosevka"
        "iosevka-mono"
        "mononoki"
        "mononoki-mono"
      ];
      default = "jetbrains";
      description = "font the ghostty will use by default";
    };

    settings = lib.options.mkOption {
      inherit (keyValue) type;
      default = {};
      description = "configuration for ghostty that will be written to all users {file} `$XDG_CONFIG_HOME/ghostty/config`";
    };
  };

  config = lib.mkMerge [
    (lib.modules.mkIf (cfg.systemWide) {
      environment.corePackages = [cfg.package];
    })

    (lib.modules.mkIf (!cfg.systemWide) {
      users.users.${username}.packages = [cfg.package];
    })

    (lib.modules.mkIf (cfg.font == "jetbrains" || cfg.font == "jetbrains-mono") {
      fonts.packages = [pkgs.nerd-fonts.jetbrains-mono];
    })

    (lib.modules.mkIf (cfg.font == "iosevka" || cfg.font == "iosevka-mono") {
      fonts.packages = [pkgs.nerd-fonts.iosevka];
    })

    (lib.modules.mkIf (cfg.font == "mononoki" || cfg.font == "mononoki-mono") {
      fonts.packages = [pkgs.nerd-fonts.mononoki];
    })

    # defines the default configuration for the ghostty terminal emulator
    {
      nixify.aspect.programs.ghostty.settings = lib.modules.mkMerge [
        {
          # Window Padding
          window-padding-x = 0;
          window-padding-y = 0;
          window-padding-balance = true;
          window-padding-color = "extend";
          window-vsync = true;

          # working directory
          working-directory = "home";
          window-inherit-working-directory = true;

          # window property
          window-width = 132;
          window-height = 38;
          window-decoration = "none";
          window-theme = "system";

          # shell integration features
          shell-integration = "detect";
          shell-integration-features = "no-cursor, title, ssh-terminfo, ssh-env";

          # Cursor Customization
          cursor-style = "block";
          cursor-style-blink = false;
          mouse-hide-while-typing = true;

          # window transparency customization
          background-opacity = 0.94;
          background-blur-radius = 20;

          # Resize Configuration
          resize-overlay = "always";
          resize-overlay-position = "bottom-right";

          # Key Bindings
          keybind = [
            "ctrl+shift+|=new_split:right"
            "ctrl+shift+-=new_split:down"

            "ctrl+j=goto_split:bottom"
            "ctrl+k=goto_split:top"
            "ctrl+h=goto_split:left"
            "ctrl+l=goto_split:right"

            "ctrl+shift+n=new_window"
            "ctrl+shift+t=new_tab"

            "ctrl+q=close_surface"
            "alt+g=toggle_window_decorations"

            "ctrl+shift+c=copy_to_clipboard"
            "ctrl+shift+v=paste_from_clipboard"

            # macOS-style Super (Cmd) shortcuts, after mitchellh/nixos-config.
            # niri owns Super+Q, K, W, Minus, Equal, [ and ], plus Super+Shift+C
            # and V, so quit, clear_screen, font size, close_surface, split
            # navigation and the shift clipboard variants are not bound here.
            # Ctrl+L clears in the shell.
            "super+c=copy_to_clipboard"
            "super+v=paste_from_clipboard"

            "super+zero=reset_font_size"

            "super+shift+comma=reload_config"

            "super+n=new_window"
            "super+shift+w=close_window"

            "super+t=new_tab"
            "super+shift+left_bracket=previous_tab"
            "super+shift+right_bracket=next_tab"

            "super+d=new_split:right"
            "super+shift+d=new_split:down"
          ];
        }

        # run nixfetch first, then hand off to the interactive shell. `command`
        # applies to every surface, matching the old interactiveShellInit hook
        (lib.modules.mkIf nixfetch {
          command = "fish --init-command=nixfetch";
        })

        # Configure the font family for ghostty
        (lib.modules.mkIf (cfg.font == "jetbrains") {
          font-family = "JetbrainsMono Nerd Font";
          font-style = "Medium";
          font-variation = "wght=500";
          font-size = 12.5;
        })

        (lib.modules.mkIf (cfg.font == "jetbrains-mono") {
          font-family = "JetbrainsMono Nerd Font Mono";
          font-style = "Medium";
          font-variation = "wght=500";
          font-size = 12.5;
        })

        (lib.modules.mkIf (cfg.font == "iosevka") {
          font-family = "Iosevka Nerd Font";
          font-size = 13.5;
        })

        (lib.modules.mkIf (cfg.font == "iosevka-mono") {
          font-family = "Iosevka Nerd Font Mono";
          font-size = 13.5;
        })

        (lib.modules.mkIf (cfg.font == "mononoki") {
          font-family = "Mononoki Nerd Font";
          font-style = "Regular";
          font-size = 13.5;
        })

        (lib.modules.mkIf (cfg.font == "mononoki-mono") {
          font-family = "Mononoki Nerd Font Mono";
          font-style = "Regular";
          font-size = 13.5;
        })
      ];
    }

    {
      hjem.users.${username}.xdg.config.files = {
        "ghostty/config" = {
          type = "copy";
          value = cfg.settings;
          generator = keyValue.generate "config";
        };
      };
    }
  ];
}
