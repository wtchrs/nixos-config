{
  config,
  flake,
  lib,
  pkgs,
  ...
}:

let
  inherit (flake.self.lib.colors) terminal ui;

  jsonFormat = pkgs.formats.json { };
  tomlFormat = pkgs.formats.toml { };

  # Rex Rune adjusts interface colors that lack contrast, but not terminal colors.
  # `ground` and `terminal.background` must match to join the interface and the panes.
  # The sidebar color is unset, because a lighter one looks hazy in the translucent window.
  nordBlack = {
    name = "Nord Black";
    appearance = "dark";

    # Surfaces
    ground = terminal.background;
    popover = ui.background;
    surface_raised = ui.surface;
    border_subtle = ui.surface;
    border_strong = ui.faint;

    # Text and accents
    ink = ui.foregroundBright;
    inherit (ui) muted;
    accent = ui.accentBright;
    on_accent = ui.background;
    accent2 = terminal.magenta;
    terminal_selection = ui.surfaceAlt;

    # Status
    live = terminal.green;
    warning = terminal.yellow;
    danger = terminal.red;

    terminal = {
      inherit (terminal) background foreground cursor;

      ansi = [
        terminal.black
        terminal.red
        terminal.green
        terminal.yellow
        terminal.blue
        terminal.magenta
        terminal.cyan
        terminal.white

        terminal.brightBlack
        terminal.brightRed
        terminal.brightGreen
        terminal.brightYellow
        terminal.brightBlue
        terminal.brightMagenta
        terminal.brightCyan
        terminal.brightWhite
      ];
    };
  };

  # Only settings that differ from the defaults. Leave machine-specific lists,
  # such as `hosts`, to Rex Rune, because the merge replaces whole lists.
  settings = {
    chrome_theme = "custom:nord-black";
    terminal_theme = "follow_chrome";
    font_family = "Sarasa Mono K";
    vertical_tabs = true;

    interface = {
      app_icon = "spookie";
      toolbar = "on_hover";
      close_confirm = "if_program";

      background_opacity = 0.6;
      background_blur = 100;

      tab_numbers = true;
      tab_icon_count = 2;
      tab_icon_color = "always";
      tab_icon_tiles = true;
    };
  };
in
{
  # Rex-compatible client
  home.packages = [
    flake.inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  xdg.configFile."rex-rune/themes/nord-black.toml".source =
    tomlFormat.generate "rex-rune-nord-black.toml" nordBlack;

  # Rex Rune replaces workspace.json when it saves, so the file cannot be a symlink.
  # Each activation restores the settings above and keeps all others.
  # Rex Rune reads the file only at startup.
  home.activation.rexRuneSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${config.xdg.configHome}/rex-rune/workspace.json";
      staticSettings = jsonFormat.generate "rex-rune-settings.json" settings;
    }
  );
}
