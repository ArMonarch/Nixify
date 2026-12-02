###################################################
# Zed Editor configuration for NixOs
###################################################
{
  lib,
  pkgs,
  config,
  username,
  ...
}:
let
  cfg = config.nixify.aspect.programs.zed;

  # Nix language servers the nix extension finds on PATH.
  packages = [
    cfg.package
    pkgs.nil
    pkgs.nixd
  ];

  json = pkgs.formats.json { };

  # Spawned from keymap.json with `reveal_target = "center"` so lazygit takes
  # the editor pane. The binary comes from the host package set.
  tasks = [
    {
      label = "lazygit";
      command = "lazygit";
      hide = "always";
      allow_concurrent_runs = false;
      use_new_terminal = true;
    }
  ];
in
{
  options.nixify.aspect.programs.zed = {
    systemWide = lib.options.mkOption {
      type = lib.types.bool;
      default = false;
      description = "install the zed editor system wide instead as user package";
    };

    package = lib.options.mkPackageOption pkgs "zed-editor" { };

    settings = lib.options.mkOption {
      inherit (json) type;
      default = { };
      description = "configuration for zed that will be written to {file} `$XDG_CONFIG_HOME/zed/settings.json`";
    };

    keymap = lib.options.mkOption {
      inherit (json) type;
      default = [ ];
      description = "key bindings for zed that will be written to {file} `$XDG_CONFIG_HOME/zed/keymap.json`";
    };
  };

  config = lib.mkMerge [
    (lib.modules.mkIf (cfg.systemWide) {
      environment.systemPackages = packages;
    })

    (lib.modules.mkIf (!cfg.systemWide) {
      users.users.${username}.packages = packages;
    })

    {
      fonts.packages = [ pkgs.nerd-fonts.iosevka ];
    }

    # defines the default configuration for the zed editor
    {
      nixify.aspect.programs.zed.settings = {
        ###############################################################
        # Appearance
        ###############################################################
        theme = "Rosé Pine Moon";
        icon_theme = "Catppuccin Latte";

        buffer_font_family = "Iosevka Nerd Font Mono";
        buffer_font_size = 16.0;
        buffer_line_height = "comfortable";
        ui_font_size = 16.0;

        ###############################################################
        # Editing
        ###############################################################
        autosave = "off";
        hard_tabs = false;
        tab_size = 2;
        relative_line_numbers = "enabled";
        show_whitespaces = "none";
        cli_default_open_behavior = "new_window";

        vim_mode = true;
        base_keymap = "Atom";

        # The leader groups below need the hint popup; 1000ms upstream default
        # is a long wait once the chords are known.
        which_key = {
          enabled = true;
          delay_ms = 300;
        };

        # no model ever gets to see this editor
        disable_ai = true;
        show_edit_predictions = false;

        ###############################################################
        # Language servers
        ###############################################################
        enable_language_server = true;
        inlay_hints.enabled = true;
        diagnostics.inline = {
          enabled = true;
          max_severity = "error";
        };

        # Signature help after completions and opening brackets only, the
        # moment arguments get typed. `ctrl-s` in insert mode asks by hand.
        auto_signature_help = false;
        show_signature_help_after_edits = true;

        # The default `formatter = "auto"` prefers prettier when a project
        # carries one; the server is the formatter here, always.
        format_on_save = "on";
        formatter = "language_server";
        remove_trailing_whitespace_on_save = true;
        ensure_final_newline_on_save = false;

        # A server zed downloads itself would not run on nixos: every server
        # comes from the flake, never from a runtime fetch.
        lsp = {
          # shipped with zed
          rust-analyzer.binary.ignore_system_version = false;
          clangd.binary.ignore_system_version = false;
          gopls.binary.ignore_system_version = false;
          json-language-server.binary.ignore_system_version = false;
          package-version-server.binary.ignore_system_version = false;
          yaml-language-server.binary.ignore_system_version = false;
          vscode-css-language-server.binary.ignore_system_version = false;
          tailwindcss-language-server.binary.ignore_system_version = false;
          vtsls.binary.ignore_system_version = false;
          typescript-language-server.binary.ignore_system_version = false;
          eslint.binary.ignore_system_version = false;
          basedpyright.binary.ignore_system_version = false;
          pyright.binary.ignore_system_version = false;
          pylsp.binary.ignore_system_version = false;
          ruff.binary.ignore_system_version = false;
          ty.binary.ignore_system_version = false;

          # contributed by the extensions below
          vscode-html-language-server.binary.ignore_system_version = false;
          ols.binary.ignore_system_version = false;
          slangd.binary.ignore_system_version = false;
        };

        languages = {
          # C/C++ projects here run their own tooling; clangd fights it. No
          # server means no formatter, so save must leave the buffer alone.
          "C++" = {
            enable_language_server = false;
            completions.lsp = false;
            format_on_save = "off";
          };
          "C" = {
            enable_language_server = false;
            completions.lsp = false;
            format_on_save = "off";
          };
        };

        # the icon theme set above, and nix support backed by nil and nixd
        auto_install_extensions = {
          catppuccin-icons = true;
          nix = true;
        };

        ###############################################################
        # Panels, every dock lives on the right hand side
        ###############################################################
        agent.dock = "right";
        collaboration_panel.dock = "right";
        git_panel.dock = "right";
        outline_panel.dock = "right";

        project_panel = {
          dock = "right";
          git_status = true;
          file_icons = true;
          hide_gitignore = false;
        };

        ###############################################################
        # Window chrome
        ###############################################################
        tab_bar.show = true;
        tabs = {
          file_icons = false;
          git_status = true;
        };

        title_bar = {
          show_menus = false;
          show_user_picture = true;
          show_user_menu = true;
          show_sign_in = false;
          show_onboarding_banner = true;
          show_project_items = true;
          show_branch_name = true;
        };

        ###############################################################
        # Tooling
        ###############################################################
        git = {
          branch_picker.show_author_name = true;
          inline_blame.padding = 8;
        };

        terminal.shell.program = "fish";

        debugger.save_breakpoints = false;
        session.trust_all_worktrees = false;
      };
    }

    # defines the default key bindings for the zed editor
    {
      nixify.aspect.programs.zed.keymap = [
        # Every chord below is spelled the way the nvim config in ../NixVim
        # spells it, mapped to the nearest zed action. Chords nvim binds to
        # something zed has no equivalent for are left out rather than guessed.
        # Anything vim.json already binds the same way (`[b`/`]b`, `[d`/`]d`,
        # `gd`, `gD`, `gy`, `gI`, `K`) is left to the base keymap.
        {
          context = "vim_mode == normal";
          bindings = {
            # Leader with no timeout. zed drops a pending chord after a fixed
            # 1s once its prefix has a binding of its own, and vim.json binds
            # a bare `space` to WrappingRight; the which-key popup went with
            # it. Unbound, a leader chord waits for its next key, as in nvim.
            "space" = null;

            # buffers; vim.json puts WindowTop/WindowBottom here
            "shift-h" = "pane::ActivatePreviousItem";
            "shift-l" = "pane::ActivateNextItem";
            "space b d" = "pane::CloseActiveItem";
            "space b o" = "pane::CloseOtherItems";
            "space b a" = "pane::CloseAllItems";

            # references. A user `g r` outranks vim.json's `g r n`/`g r r`/
            # `g r i`/`g r a`, so it fires without waiting, and those four go
            # away in normal mode, as nvim deletes them too.
            "g r" = "editor::FindAllReferences";

            # hunks, gitsigns' `]h`/`[h`; vim.json's `]c`/`[c` stay too
            "] h" = "editor::GoToHunk";
            "[ h" = "editor::GoToPreviousHunk";

            # Diagnostics by severity. `]e`/`[e` are line moves in vim.json;
            # nvim spends them on errors, and `alt-j`/`alt-k` move lines here.
            "] e" = [
              "editor::GoToDiagnostic"
              { severity = "error"; }
            ];
            "[ e" = [
              "editor::GoToPreviousDiagnostic"
              { severity = "error"; }
            ];
            "] w" = [
              "editor::GoToDiagnostic"
              { severity = "warning"; }
            ];
            "[ w" = [
              "editor::GoToPreviousDiagnostic"
              { severity = "warning"; }
            ];

            # files; zed's file finder lists recently opened files first, the
            # closest it has to a recent-files picker
            "space space" = "file_finder::Toggle";
            "space f f" = "file_finder::Toggle";
            "space f g" = "file_finder::Toggle";
            "space f r" = "file_finder::Toggle";
            "space f b" = "tab_switcher::Toggle";
            "space f p" = "projects::OpenRecent";
            "space f o" = "editor::ToggleFold";

            # explorer
            "space e" = "project_panel::ToggleFocus";
            "space E" = "project_panel::ToggleFocus";
            "space f e" = "project_panel::ToggleFocus";

            # search; `DeploySearch` is the project-wide grep, seeded with the
            # word under the cursor
            "space /" = "pane::DeploySearch";
            "space s g" = "pane::DeploySearch";
            "space s w" = "pane::DeploySearch";
            "space s R" = [
              "pane::DeploySearch"
              { replace_enabled = true; }
            ];
            "space s b" = "buffer_search::Deploy";
            "space s f" = "file_finder::Toggle";
            "space s s" = "outline::Toggle";
            "space s S" = "project_symbols::Toggle";
            "space s c" = "command_palette::Toggle";
            "space s d" = "diagnostics::Deploy";
            "space s D" = "diagnostics::DeployCurrentFile";
            "space s k" = "zed::OpenKeymap";

            # diagnostics, trouble's spellings
            "space x x" = "diagnostics::Deploy";
            "space x X" = "diagnostics::DeployCurrentFile";

            # code. `space c d` is nvim's line diagnostics float; zed's hover
            # shows the diagnostic under the cursor along with the docs.
            "space c r" = "editor::Rename";
            "space c a" = "editor::ToggleCodeActions";
            "space c d" = "editor::Hover";
            "space c f" = "editor::Format";
            "space c s" = "outline_panel::ToggleFocus";

            # git
            "space g g" = [
              "task::Spawn"
              {
                task_name = "lazygit";
                reveal_target = "center";
              }
            ];
            "space g b" = "branches::OpenRecent";
            "space g s" = "git_panel::ToggleFocus";
            "space g D" = "git::Diff";
            "space g h s" = "git::ToggleStaged";
            "space g h r" = "git::Restore";
            "space g h p" = "editor::ToggleSelectedDiffHunks";
            "space g h b" = "editor::BlameHover";
            "space g h B" = "git::Blame";

            # windows
            "space w d" = "pane::CloseActiveItem";
            "space w m" = "workspace::ToggleZoom";

            # terminal and quit
            "space t t" = "terminal_panel::Toggle";
            "space q q" = "zed::Quit";

            # toggles. Centered layout is the nearest zed has to zen mode.
            "space u h" = "editor::ToggleInlayHints";
            "space u w" = "editor::ToggleSoftWrap";
            "space u l" = "editor::ToggleLineNumbers";
            "space u L" = "editor::ToggleRelativeLineNumbers";
            "space u d" = "editor::ToggleDiagnostics";
            "space u z" = "workspace::ToggleCenteredLayout";
            "space u Z" = "workspace::ToggleZoom";
            "space u C" = "theme_selector::Toggle";
          };
        }

        # Incremental selection, nvim's `gnn`. Scoping to normal and visual
        # leaves `ctrl-space` completions in insert mode untouched.
        {
          context = "vim_mode == normal || vim_mode == visual";
          bindings = {
            "ctrl-space" = "vim::SelectLargerSyntaxNode";
          };
        }

        # Scoped to visual so backspace stays `vim::WrappingLeft` in normal.
        {
          context = "vim_mode == visual";
          bindings = {
            backspace = "vim::SelectSmallerSyntaxNode";
            "ctrl-n" = "editor::SelectNextSyntaxNode";
            "ctrl-p" = "editor::SelectPreviousSyntaxNode";

            # nvim's `<gv`/`>gv`: the editor actions keep the selection,
            # vim.json's `vim::Indent` drops back to normal mode
            ">" = "editor::Indent";
            "<" = "editor::Outdent";

            # the leader chords nvim also binds in visual mode, with the bare
            # `space` unbound as in normal mode
            "space" = null;
            "space c a" = "editor::ToggleCodeActions";
            "space c f" = "editor::FormatSelections";
            "space s w" = "pane::DeploySearch";
            "space g h s" = "git::ToggleStaged";
            "space g h r" = "git::Restore";
          };
        }

        # line moving, the nvim spellings of alt-up/alt-down
        {
          context = "Editor";
          bindings = {
            "alt-j" = "editor::MoveLineDown";
            "alt-k" = "editor::MoveLineUp";
          };
        }

        # macOS-style clipboard on Linux; super reaches zed because niri leaves
        # Mod+C/V/X/A/Z unbound.
        {
          context = "Editor";
          bindings = {
            "super-c" = "editor::Copy";
            "super-x" = "editor::Cut";
            "super-v" = "editor::Paste";
            "super-a" = "editor::SelectAll";
            "super-z" = "editor::Undo";
            "super-shift-z" = "editor::Redo";
            "super-y" = "editor::Redo";
          };
        }

        # The terminal panel keeps ctrl-c as SIGINT.
        {
          context = "Terminal";
          bindings = {
            "super-c" = "terminal::Copy";
            "super-v" = "terminal::Paste";
          };
        }

        # Save and tab switching, both platform spellings pinned so one keymap
        # behaves the same everywhere. `9` is the last tab, matching upstream.
        {
          context = "Workspace";
          bindings = {
            "ctrl-s" = "workspace::Save";
            "cmd-s" = "workspace::Save";

            "alt-1" = [
              "pane::ActivateItem"
              0
            ];
            "alt-2" = [
              "pane::ActivateItem"
              1
            ];
            "alt-3" = [
              "pane::ActivateItem"
              2
            ];
            "alt-4" = [
              "pane::ActivateItem"
              3
            ];
            "alt-5" = [
              "pane::ActivateItem"
              4
            ];
            "alt-6" = [
              "pane::ActivateItem"
              5
            ];
            "alt-7" = [
              "pane::ActivateItem"
              6
            ];
            "alt-8" = [
              "pane::ActivateItem"
              7
            ];
            "alt-9" = "pane::ActivateLastItem";

            "cmd-1" = [
              "pane::ActivateItem"
              0
            ];
            "cmd-2" = [
              "pane::ActivateItem"
              1
            ];
            "cmd-3" = [
              "pane::ActivateItem"
              2
            ];
            "cmd-4" = [
              "pane::ActivateItem"
              3
            ];
            "cmd-5" = [
              "pane::ActivateItem"
              4
            ];
            "cmd-6" = [
              "pane::ActivateItem"
              5
            ];
            "cmd-7" = [
              "pane::ActivateItem"
              6
            ];
            "cmd-8" = [
              "pane::ActivateItem"
              7
            ];
            "cmd-9" = "pane::ActivateLastItem";
          };
        }
      ];
    }

    {
      hjem.users.${username}.xdg.config.files = {
        "zed/settings.json" = {
          type = "copy";
          value = cfg.settings;
          generator = json.generate "settings.json";
        };

        # hjem's `value` only takes attribute sets; a keymap is a list
        "zed/keymap.json" = {
          type = "copy";
          source = json.generate "keymap.json" cfg.keymap;
        };

        "zed/tasks.json" = {
          type = "copy";
          source = json.generate "tasks.json" tasks;
        };
      };
    }
  ];
}
