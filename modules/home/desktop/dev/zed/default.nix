{ flake, pkgs, ... }:

let
  inherit (pkgs.stdenv.hostPlatform) system;
  neovim = flake.self.packages.${system}.neovim;

  bind = context: bindings: { inherit context bindings; };

  # LazyVim-style leader bindings. Normal and visual mode share them.
  leaderBindings = {
    # -- Find / search
    "space space" = "file_finder::Toggle";
    "space f f" = "file_finder::Toggle";
    "space f p" = "projects::OpenRecent";
    "space f t" = "terminal_panel::Toggle";
    "space /" = "pane::DeploySearch";
    "space s g" = "pane::DeploySearch";
    "space s s" = "outline::Toggle";
    "space s shift-s" = "project_symbols::Toggle";

    # -- Explorer
    "space e" = "project_panel::ToggleFocus";

    # -- Buffers (Zed tabs)
    "space b b" = "pane::AlternateFile";
    "space b d" = "pane::CloseActiveItem";
    "space b o" = "pane::CloseOtherItems";

    # -- Code
    "space c a" = "editor::ToggleCodeActions";
    "space c r" = "editor::Rename";
    "space c f" = "editor::Format";

    # -- Diagnostics
    "space x x" = "diagnostics::Deploy";

    # -- Git
    "space g g" = "git_panel::ToggleFocus";
    "space g b" = "git::Blame";

    # -- Windows (Zed panes)
    "space -" = "pane::SplitDown";
    "space |" = "pane::SplitRight";

    # -- UI toggles
    "space u w" = "editor::ToggleSoftWrap";
    "space u h" = "editor::ToggleInlayHints";
    "space u l" = "editor::ToggleLineNumbers";
    "space u z" = "workspace::ToggleZoom";

    # -- Debug
    "space d b" = "editor::ToggleBreakpoint";
    "space d c" = "debugger::Continue";
  };
in
{
  programs.zed-editor = {
    enable = true;

    # Zed downloads generic Linux language server binaries, which do not run on NixOS.
    # Zed uses a server from PATH first, so reuse the tools bundled for Neovim.
    # Home Manager appends these to PATH, so project dev shells keep precedence.
    extraPackages = neovim.passthru.developmentTools;

    # Zed installs these on startup (auto_install_extensions).
    extensions = [
      "nix"
      "lua"
      "astro"
      "java"
      "dockerfile"
      "docker-compose"
      "typst"
      "neocmake"
      "toml"
    ];

    themes.zenwritten = import ./zenwritten.nix {
      dark = flake.self.lib.zenwritten.darkLifted;
      inherit (flake.self.lib.zenwritten) light;
    };

    userSettings = {
      # -- Vim
      vim_mode = true;
      vim.use_smartcase_find = true;
      which_key = {
        enabled = true;
        delay_ms = 300;
      };
      relative_line_numbers = "enabled";
      vertical_scroll_margin = 4;

      # -- Editing (LazyVim defaults)
      format_on_save = "on";
      inlay_hints.enabled = true;

      # -- Appearance
      theme = {
        mode = "dark";
        dark = "Zenwritten Dark";
        light = "Zenwritten Light";
      };
      buffer_font_family = "Sarasa Mono K";
      buffer_font_size = 15;
      project_panel.dock = "left";

      # Nix manages the Zed version.
      auto_update = false;

      # -- Languages
      languages.Nix.language_servers = [
        "nixd"
        "!nil"
        "..."
      ];
      # nixd ignores initialization_options and reads only these settings.
      # Zed merges them with the project's lsp.nixd.settings.
      lsp.nixd.settings.formatting.command = [ "nixfmt" ];
    };

    userKeymaps = [
      (bind "VimControl && !menu" leaderBindings)

      (bind "Editor && vim_mode == normal && !menu" {
        # LazyVim buffer and window navigation
        "shift-h" = "pane::ActivatePreviousItem";
        "shift-l" = "pane::ActivateNextItem";
        "ctrl-h" = "workspace::ActivatePaneLeft";
        "ctrl-j" = "workspace::ActivatePaneDown";
        "ctrl-k" = "workspace::ActivatePaneUp";
        "ctrl-l" = "workspace::ActivatePaneRight";

        # mini.surround (gsa / gsd / gsr)
        "g s a" = [
          "vim::PushAddSurrounds"
          { }
        ];
        "g s d" = "vim::PushDeleteSurrounds";
        "g s r" = [
          "vim::PushChangeSurrounds"
          { }
        ];
      })

      # flash.nvim's `s` jump. Zed has no flash; this shows labels on visible words.
      (bind "vim_mode == normal || vim_mode == visual" {
        "s" = "vim::HelixJumpToWord";
      })
    ];
  };
}
